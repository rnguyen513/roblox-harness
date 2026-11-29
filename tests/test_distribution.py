import hashlib
import importlib.util
import json
from pathlib import Path
import tarfile
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('release', ROOT / 'scripts/package.py')
release = importlib.util.module_from_spec(spec)
spec.loader.exec_module(release)


class DistributionTests(unittest.TestCase):
    def test_reproducible_archive_and_no_local_state(self):
        with tempfile.TemporaryDirectory() as directory:
            target = release.build(Path(directory))
            first = target.read_bytes()
            self.assertEqual(first, release.build(Path(directory)).read_bytes())
            with tarfile.open(target) as archive:
                names = archive.getnames()
                self.assertFalse(any('/games/' in n or '/.env' == n[-5:] or '/.container-state/' in n or '/artifacts/' in n for n in names))
                prefix = f'roblox-harness-{release.__version__}/'
                manifest = json.load(archive.extractfile(prefix + 'MANIFEST.sha256.json'))
                for path, digest in manifest.items():
                    self.assertEqual(hashlib.sha256(archive.extractfile(prefix + path).read()).hexdigest(), digest)
                self.assertEqual(archive.getmember(prefix + 'scripts/container-up.sh').mode, 0o755)
