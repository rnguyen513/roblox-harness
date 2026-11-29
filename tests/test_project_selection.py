"""Check project switching without changing the user's active selection."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'scripts/project.py'

class ProjectSelectionTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.harness = self.root / 'harness'
        (self.harness / 'scripts').mkdir(parents=True)
        shutil.copy(SCRIPT, self.harness / 'scripts/project.py')
        shutil.copytree(SCRIPT.parents[1] / 'roblox_harness', self.harness / 'roblox_harness')
        (self.harness / 'container').mkdir()
        (self.harness / 'compose.yaml').touch()
        self.game = self.root / 'external game $literal'
        (self.game / 'config').mkdir(parents=True)
        self.project = self.game / 'config/game.project.json'
        self.project.write_text('{"name":"AnotherGame","tree":{"$className":"DataModel"}}')
        self.place = self.game / 'Existing Game.rbxl'
        self.place.write_bytes(b'test placeholder; selection must never modify this')

    def run_selector(self, *args):
        return subprocess.run([sys.executable, str(self.harness / 'scripts/project.py'), *map(str, args)], capture_output=True, text=True, cwd=self.harness)

    def test_external_root_and_existing_place_are_preserved(self):
        before = self.place.read_bytes()
        (self.harness / '.env').write_text('ROBLOX_DESKTOP_PORT=6081\n')
        result = self.run_selector('rojo', self.project, '--root', self.game, '--place', self.place)
        self.assertEqual(result.returncode, 0, result.stderr)
        env = (self.harness / '.env').read_text()
        self.assertIn("ROBLOX_PROJECT_FILE='config/game.project.json'", env)
        self.assertIn("ROBLOX_PLACE_FILE='Existing Game.rbxl'", env)
        self.assertIn("external game $literal'", env)
        self.assertIn('ROBLOX_DESKTOP_PORT=6081', env)
        self.assertEqual(self.place.read_bytes(), before)

    def test_invalid_selection_does_not_replace_previous(self):
        self.run_selector('place', self.place)
        env = (self.harness / '.env').read_text()
        result = self.run_selector('rojo', self.game / 'missing.project.json')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual((self.harness / '.env').read_text(), env)
        result = self.run_selector('rojo', self.project, '--place', self.place)
        self.assertNotEqual(result.returncode, 0, 'Place outside implicit project root must fail')
        self.assertEqual((self.harness / '.env').read_text(), env)

    def test_malformed_project_does_not_change_selection(self):
        self.run_selector('place', self.place)
        before = (self.harness / '.env').read_text()
        for source in ('not json', '{}', '{"tree": []}'):
            self.project.write_text(source)
            result = self.run_selector('rojo', self.project)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual((self.harness / '.env').read_text(), before)

    def test_exported_settings_are_replaced_without_duplicates(self):
        (self.harness / '.env').write_text("export ROBLOX_MODE=place\n ROBLOX_PLACE_FILE=old.rbxl\nROBLOX_DESKTOP_PORT=6082\n")
        result = self.run_selector('home')
        self.assertEqual(result.returncode, 0, result.stderr)
        env = (self.harness / '.env').read_text()
        self.assertEqual(env.count('ROBLOX_MODE='), 1)
        self.assertEqual(env.count('ROBLOX_PLACE_FILE='), 1)
        self.assertIn('ROBLOX_DESKTOP_PORT=6082', env)

    def test_home_clears_previous_place(self):
        self.run_selector('place', self.place)
        result = self.run_selector('home')
        self.assertEqual(result.returncode, 0, result.stderr)
        env = (self.harness / '.env').read_text()
        self.assertIn("ROBLOX_MODE='home'", env)
        self.assertIn("ROBLOX_PLACE_FILE=''", env)
        self.assertNotIn('Existing Game', env)

if __name__ == '__main__':
    unittest.main()
