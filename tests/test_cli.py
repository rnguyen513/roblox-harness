from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]


class CliTests(unittest.TestCase):
    def test_entry_points_expose_help_without_runtime(self):
        for command in ('doctor', 'project', 'rpc', 'playtest', 'smoke'):
            with self.subTest(command=command):
                result = subprocess.run([sys.executable, '-m', 'roblox_harness', command, '--help'],
                                        cwd=ROOT, text=True, capture_output=True)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertIn('usage:', result.stdout)
        for script in ('project', 'studio_rpc', 'playtest', 'smoke_test'):
            with self.subTest(script=script):
                result = subprocess.run([sys.executable, str(ROOT / 'scripts' / (script + '.py')), '--help'],
                                        cwd='/tmp', text=True, capture_output=True)
                self.assertEqual(result.returncode, 0, result.stderr)
