"""Exercise the actual runner with a simulated MCP transport, including cleanup."""
import argparse
from contextlib import asynccontextmanager
import json
from pathlib import Path
import tempfile
import unittest
from types import SimpleNamespace
from unittest.mock import patch

from mcp.types import CallToolResult, TextContent
from roblox_harness import playtest
from roblox_harness.manifest import validate_manifest


def result(value, error=False):
    return CallToolResult(content=[TextContent(type='text', text=json.dumps(value))], isError=error)


class FakeSession:
    def __init__(self, fail=False, studios=None):
        self.calls = []
        self.fail = fail
        self.studios = studios or [{'id': 'one', 'name': 'Example'}]

    async def __aenter__(self):
        return self

    async def __aexit__(self, *_):
        pass

    async def initialize(self):
        pass

    async def list_tools(self):
        return SimpleNamespace(tools=[SimpleNamespace(name="list_roblox_studios")])

    async def call_tool(self, tool, arguments):
        self.calls.append((tool, arguments))
        if tool == 'list_roblox_studios':
            return result({'studios': self.studios})
        if tool == 'execute_luau':
            return result(not self.fail)
        return result(True)


@asynccontextmanager
async def transport(*args, **kwargs):
    yield None, None


class ManifestTests(unittest.TestCase):
    def test_invalid_inputs(self):
        for value in ({}, [], {'steps': []}, {'steps': [{'lua': 'return true', 'tool': 'x'}]},
                      {'steps': [{'tool': 'x', 'arguments': []}]},
                      {'steps': [{'lua': 'x', 'timeout': float('nan')}]},
                      {'steps': [{'lua': 'x', 'model': 'bad'}]}):
            with self.subTest(value=value), self.assertRaises(ValueError):
                validate_manifest(value)

    def test_shipped_manifests(self):
        root = Path(__file__).resolve().parents[1]
        for name in ('playtest.json', 'multiplayer.json'):
            validate_manifest(json.loads((root / 'examples/remote-counter' / name).read_text()))


class RunnerTests(unittest.IsolatedAsyncioTestCase):
    async def run_manifest(self, session, manifest):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            path = root / 'test.json'
            path.write_text(json.dumps(manifest))
            args = argparse.Namespace(manifest=path, output=root / 'output', timeout=1, studio_id=None)
            error = None
            with patch.object(playtest, 'ROOT', root), patch.object(playtest, 'stdio_client', transport), \
                 patch.object(playtest, 'ClientSession', return_value=session):
                try:
                    await playtest.main(args)
                except Exception as caught:
                    error = caught
            report = json.loads((args.output / 'result.json').read_text())
            return error, report

    async def test_pass_and_cleanup(self):
        session = FakeSession()
        error, report = await self.run_manifest(session, {'steps': [
            {'tool': 'start_stop_play', 'arguments': {'is_start': True}},
            {'lua': 'return true', 'model': 'Server'},
        ]})
        self.assertIsNone(error)
        self.assertEqual(report['status'], 'passed')
        self.assertEqual(session.calls[-1], ('start_stop_play', {'is_start': False, 'studio_id': 'one'}))
        self.assertTrue(all(args['studio_id'] == 'one' for tool, args in session.calls if tool != 'list_roblox_studios'))

    async def test_failed_assertion_stops_and_reports(self):
        session = FakeSession(fail=True)
        error, report = await self.run_manifest(session, {'steps': [{'name': 'failure', 'lua': 'return false'}]})
        self.assertIsNotNone(error)
        self.assertEqual(report['status'], 'failed')
        self.assertEqual(report['steps'][0]['status'], 'failed')
        self.assertEqual(session.calls[-1][1]['is_start'], False)
        self.assertIn('get_console_output', [tool for tool, _ in session.calls])

    async def test_invalid_manifest_never_touches_studio(self):
        session = FakeSession()
        error, report = await self.run_manifest(session, {'steps': [{'tool': 'x', 'lua': 'x'}]})
        self.assertIsInstance(error, ValueError)
        self.assertEqual(report['status'], 'failed')
        self.assertEqual(session.calls, [])

    async def test_ambiguous_studio_never_starts_play(self):
        session = FakeSession(studios=[{'id': 'a', 'name': 'A'}, {'id': 'b', 'name': 'B'}])
        error, report = await self.run_manifest(session, {'steps': [{'lua': 'return true'}]})
        self.assertIsNotNone(error)
        self.assertEqual(report['status'], 'failed')
        self.assertEqual([tool for tool, _ in session.calls], ['list_roblox_studios'])


class SmokeFailureTests(unittest.IsolatedAsyncioTestCase):
    async def test_failure_replaces_stale_pass_report(self):
        from unittest.mock import AsyncMock
        from roblox_harness import smoke_test
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'artifacts').mkdir()
            report = root / 'artifacts/smoke-result.json'
            report.write_text('{"status": "passed"}')
            with patch.object(smoke_test, 'ROOT', root), \
                 patch.object(smoke_test, 'run_smoke', AsyncMock(side_effect=RuntimeError('offline'))):
                with self.assertRaises(RuntimeError):
                    await smoke_test.main(argparse.Namespace())
            self.assertEqual(json.loads(report.read_text())['status'], 'failed')


class CleanupFailureTests(unittest.IsolatedAsyncioTestCase):
    run_manifest = RunnerTests.run_manifest

    async def test_console_failure_still_stops_play(self):
        session = FakeSession()
        original = session.call_tool

        async def call(tool, arguments):
            if tool == 'get_console_output':
                raise RuntimeError('console unavailable')
            return await original(tool, arguments)

        session.call_tool = call
        error, report = await self.run_manifest(session, {'steps': [{'lua': 'return true'}]})
        self.assertIsNotNone(error)
        self.assertEqual(report['status'], 'failed')
        self.assertEqual(session.calls[-1][1]['is_start'], False)

    async def test_tool_error_never_passes(self):
        session = FakeSession()
        original = session.call_tool

        async def call(tool, arguments):
            if tool == 'some_tool':
                return result('Studio error', error=True)
            return await original(tool, arguments)

        session.call_tool = call
        error, report = await self.run_manifest(session, {'steps': [{'tool': 'some_tool'}]})
        self.assertIsNotNone(error)
        self.assertEqual(report['steps'][0]['status'], 'failed')
        self.assertEqual(session.calls[-1][1]['is_start'], False)


class ReadinessTests(unittest.IsolatedAsyncioTestCase):
    async def test_no_tools_is_an_actionable_failure(self):
        from unittest.mock import AsyncMock
        from roblox_harness.mcp_client import wait_for_tools
        session = SimpleNamespace(list_tools=AsyncMock(return_value=SimpleNamespace(tools=[])))
        with self.assertRaisesRegex(RuntimeError, 'Sign in'):
            await wait_for_tools(session, timeout=0)


class PrimaryFailureTests(unittest.IsolatedAsyncioTestCase):
    run_manifest = RunnerTests.run_manifest

    async def test_cleanup_error_preserves_failed_assertion(self):
        session = FakeSession(fail=True)
        original = session.call_tool

        async def call(tool, arguments):
            if tool == 'get_console_output':
                raise RuntimeError('console unavailable')
            return await original(tool, arguments)

        session.call_tool = call
        error, report = await self.run_manifest(session, {'steps': [{'lua': 'return false'}]})
        self.assertIsInstance(error, AssertionError)
        self.assertIn('Lua must return true', report['error'])
        self.assertEqual(report['cleanup_errors'][0]['action'], 'console')
        self.assertEqual(session.calls[-1][1]['is_start'], False)


class ErrorReportTests(unittest.TestCase):
    def test_nested_transport_errors_keep_actionable_cause(self):
        from roblox_harness.mcp_client import error_text
        grouped = SimpleNamespace(exceptions=[SimpleNamespace(exceptions=[RuntimeError('Enable Studio MCP')])])
        self.assertEqual(error_text(grouped), 'RuntimeError: Enable Studio MCP')


class LocalPlaceDiscoveryTests(unittest.IsolatedAsyncioTestCase):
    run_manifest = RunnerTests.run_manifest

    async def test_local_file_without_cloud_name_is_ready(self):
        session = FakeSession(studios=[{'id': 'local', 'name': None, 'file': 'Example.rbxlx', 'mode': 'Edit'}])
        error, report = await self.run_manifest(session, {'studio_name': 'Example', 'steps': [{'lua': 'return true'}]})
        self.assertIsNone(error)
        self.assertEqual(report['studio']['id'], 'local')
        self.assertEqual(report['status'], 'passed')

    async def test_single_unsaved_place_is_discoverable(self):
        session = FakeSession(studios=[{'id': 'unsaved', 'name': None, 'file': None, 'mode': 'Edit'}])
        error, report = await self.run_manifest(session, {'steps': [{'lua': 'return true'}]})
        self.assertIsNone(error)
        self.assertEqual(report['studio']['id'], 'unsaved')


class SmokeStartupCleanupTests(unittest.IsolatedAsyncioTestCase):
    async def test_start_timeout_still_attempts_stop(self):
        from roblox_harness import smoke_test
        session = FakeSession(studios=[{'id': 'demo', 'name': None, 'file': 'StudioSmokeTest.rbxlx'}])
        original = session.call_tool

        async def call(tool, arguments):
            if tool == 'start_stop_play' and arguments.get('is_start'):
                session.calls.append((tool, arguments))
                raise RuntimeError('Start request timed out after Studio entered Play')
            return await original(tool, arguments)

        session.call_tool = call
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / 'src/shared').mkdir(parents=True)
            config = root / 'src/shared/Config.luau'
            config.write_text('return { Revision = "smoke-v3" }')
            with patch.object(smoke_test, 'ROOT', root), patch.object(smoke_test, 'stdio_client', transport), \
                 patch.object(smoke_test, 'ClientSession', return_value=session):
                with self.assertRaises(RuntimeError):
                    await smoke_test.main(argparse.Namespace())
            self.assertEqual(session.calls[-1], ('start_stop_play', {'studio_id': 'demo', 'is_start': False}))
            self.assertEqual(json.loads((root / 'artifacts/smoke-result.json').read_text())['status'], 'failed')
