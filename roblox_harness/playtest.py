#!/usr/bin/env python3
"""Run game-specific assertions and MCP actions against any open Studio place.

Manifest: {"name": "...", "studio_name": "optional name", "steps": [...]}
Each step is either {"lua": "return condition", "model": "Server", "timeout": 15}
or {"tool": "character_navigation", "arguments": {...}}. Lua must return true.
The default model is Edit; include start_stop_play as a tool step when needed.
"""
import argparse
import asyncio
import base64
import json
import os
from pathlib import Path
import time

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

from .manifest import validate_manifest
from .mcp_client import launcher as mcp_launcher, wait_for_tools, error_text, studio_names
from .paths import workspace_root

ROOT = workspace_root()

def unpack(result):
    if result.is_error:
        raise RuntimeError(str(result))
    texts = [block.text for block in result.content if block.type == 'text']
    if len(texts) == 1:
        try:
            return json.loads(texts[0])
        except ValueError:
            return texts[0]
    return texts

async def main(args):
    (ROOT / "artifacts").mkdir(parents=True, exist_ok=True)
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    launcher = mcp_launcher(ROOT)
    report = {'name': args.manifest.stem, 'status': 'running', 'steps': []}
    def save():
        (output / 'result.json').write_text(json.dumps(report, indent=2) + '\n')
    save()
    try:
        manifest = validate_manifest(json.loads(args.manifest.read_text()))
        if args.timeout <= 0:
            raise ValueError('--timeout must be positive')
        report['name'] = manifest.get('name', args.manifest.stem)
        with (output / 'mcp-stderr.log').open('a') as log:
            async with stdio_client(StdioServerParameters(command=str(launcher), env=os.environ.copy()), errlog=log) as (read, write):
                async with ClientSession(read, write, read_timeout_seconds=args.timeout) as session:
                    await session.initialize()
                    await wait_for_tools(session)
                    deadline = time.monotonic() + 60
                    while True:
                        studios = unpack(await session.call_tool('list_roblox_studios', {}))['studios']
                        matches = [s for s in studios if s.get('id') and
                                   (not args.studio_id or s['id'] == args.studio_id) and
                                   (not manifest.get('studio_name') or manifest['studio_name'] in studio_names(s))]
                        if len(matches) > 1:
                            raise RuntimeError('Multiple Studios match; specify --studio-id')
                        if len(matches) == 1:
                            break
                        if time.monotonic() > deadline:
                            raise RuntimeError(f'No ready Studio matched: {studios}')
                        await asyncio.sleep(0.5)
                    studio = matches[0]
                    report['studio'] = studio

                    async def call(tool, arguments):
                        return await session.call_tool(tool, {**arguments, 'studio_id': studio['id']})

                    async def capture():
                        result = await call('screen_capture', {'capture_id': 'ScreenCapture_1'})
                        unpack(result)
                        for index, block in enumerate(result.content):
                            if block.type == 'image':
                                suffix = '.jpg' if block.mime_type == 'image/jpeg' else '.png'
                                file = output / f'viewport-{index}{suffix}'
                                file.write_bytes(base64.b64decode(block.data))
                                report.setdefault('screenshots', []).append(file.name)

                    # Keep the primary failure while independently attempting both cleanup actions.
                    primary_error = None
                    try:
                        unpack(await call('start_stop_play', {'is_start': False}))
                        for index, step in enumerate(manifest['steps']):
                            entry = {'name': step.get('name', f'step-{index + 1}'), 'status': 'running'}
                            report['steps'].append(entry)
                            save()
                            try:
                                if 'lua' in step:
                                    deadline = time.monotonic() + step.get('timeout', 0)
                                    while True:
                                        try:
                                            value = unpack(await call('execute_luau', {
                                                'datamodel_type': step.get('model', 'Edit'), 'code': step['lua']}))
                                            if value is True:
                                                break
                                            reason = repr(value)
                                        except RuntimeError as error:
                                            reason = str(error)
                                        if time.monotonic() >= deadline:
                                            raise AssertionError(f'Lua must return true: {reason}')
                                        await asyncio.sleep(0.5)
                                else:
                                    entry['result'] = unpack(await call(step['tool'], step.get('arguments', {})))
                                entry['status'] = 'passed'
                                print('PASS', entry['name'], flush=True)
                            except BaseException as error:
                                entry.update(status='failed', error=error_text(error))
                                raise
                            finally:
                                save()
                        await capture()
                    except BaseException as error:
                        primary_error = error
                        raise
                    finally:
                        cleanup_errors = []
                        try:
                            console = await call('get_console_output', {})
                            (output / 'console.json').write_text(json.dumps(console.model_dump(mode='json', by_alias=True), indent=2))
                            unpack(console)
                        except Exception as error:
                            cleanup_errors.append({'action': 'console', 'error': error_text(error)})
                        try:
                            unpack(await call('start_stop_play', {'is_start': False}))
                        except Exception as error:
                            cleanup_errors.append({'action': 'stop_play', 'error': error_text(error)})
                        if cleanup_errors:
                            report['cleanup_errors'] = cleanup_errors
                            if primary_error is None:
                                raise RuntimeError(f'Cleanup failed: {cleanup_errors}')
                    report['status'] = 'passed'
    except BaseException as error:
        report.update(status='failed', error=error_text(error))
        raise
    finally:
        save()

def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('manifest', type=Path)
    parser.add_argument('--studio-id')
    parser.add_argument('--timeout', type=int, default=120, help='Per-tool MCP timeout in seconds')
    parser.add_argument('--output', type=Path, default=ROOT / 'artifacts/playtest')
    asyncio.run(main(parser.parse_args()))
