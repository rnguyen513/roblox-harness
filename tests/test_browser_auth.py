"""Browser callback arguments must remain data, including shell metacharacters."""
import importlib.util
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('studio_auth', ROOT / 'container/studio_auth.py')
auth = importlib.util.module_from_spec(spec)
spec.loader.exec_module(auth)


class BrowserAuthTests(unittest.TestCase):
    def test_callback_is_one_unmodified_argument(self):
        uri = 'roblox-studio-auth:/?code=test%20code&state=$(echo not-a-command)'
        self.assertEqual(auth.command(uri), ['wine', auth.STUDIO, uri])

    def test_rejects_other_schemes_and_control_characters(self):
        for uri in ('https://roblox.com', 'file:///tmp/test', 'javascript:alert(1)', '',
                    'roblox-studio-auth:/?code=a\nb', 'roblox-studio-auth:/?code=a\x00b'):
            with self.subTest(uri=repr(uri)), self.assertRaises(ValueError):
                auth.command(uri)
