import importlib.util
from pathlib import Path
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('installer', ROOT / 'scripts/install_studio.py')
installer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(installer)


class InstallerTests(unittest.TestCase):
    def test_manifest_rejects_truncation_and_duplicates(self):
        package = 'RobloxStudio.zip\n' + 'a' * 32 + '\n123\n456\n'
        self.assertEqual(len(installer.parse_manifest('v0\n' + package)), 1)
        for manifest in ('v1\n', 'v0\n', 'v0\nfoo', 'v0\n' + package * 2):
            with self.subTest(manifest=manifest), self.assertRaises(ValueError):
                installer.parse_manifest(manifest)

    def test_windows_archive_layout_and_traversal(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            archive = root / 'package.zip'
            with zipfile.ZipFile(archive, 'w') as stream:
                stream.writestr('\\content\\file.txt', 'ok')
            installer.extract(archive, root / 'output')
            self.assertEqual((root / 'output/content/file.txt').read_text(), 'ok')
            for name in ('../outside', '..\\outside', 'C:/outside'):
                with zipfile.ZipFile(archive, 'w') as stream:
                    stream.writestr(name, 'bad')
                with self.assertRaises(ValueError):
                    installer.extract(archive, root / 'output')
            self.assertFalse((root / 'outside').exists())
