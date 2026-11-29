#!/usr/bin/env python3
"""Create a deterministic source distribution using an explicit allowlist."""
import argparse
import gzip
import hashlib
from io import BytesIO
import json
from pathlib import Path
import sys
import tarfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from roblox_harness import __version__

FILES = ['README.md', 'LICENSE', 'THIRD_PARTY.md', 'CHANGELOG.md', 'pyproject.toml',
         'Dockerfile', 'compose.yaml', '.dockerignore', '.gitignore', '.env.example',
         'default.project.json', '.codex/config.toml']
DIRECTORIES = ['roblox_harness', 'container', 'src', 'examples', 'tests', 'docs', '.github']
SCRIPTS = ['container-up.sh', 'container-mcp.sh', 'project.py', 'playtest.py',
           'studio_rpc.py', 'smoke_test.py', 'screenshot.py', 'install_studio.py',
           'requirements.lock', 'package.py', 'check.sh', 'download_webview.py']


def build(output):
    paths = [ROOT / name for name in FILES]
    paths += [ROOT / 'scripts' / name for name in SCRIPTS]
    for directory in DIRECTORIES:
        paths += [p for p in (ROOT / directory).rglob('*') if p.is_file()
                  and '__pycache__' not in p.parts and p.suffix != '.pyc']
    output.mkdir(parents=True, exist_ok=True)
    name = f'roblox-harness-{__version__}'
    target = output / f'{name}.tar.gz'
    checksums = {}
    with target.open('wb') as stream, gzip.GzipFile(filename='', mode='wb', fileobj=stream, mtime=0) as compressed:
        with tarfile.open(fileobj=compressed, mode='w') as archive:
            for path in sorted(paths):
                if path.is_symlink():
                    raise ValueError(f'Release inputs must not be symlinks: {path}')
                relative = path.relative_to(ROOT).as_posix()
                data = path.read_bytes()
                checksums[relative] = hashlib.sha256(data).hexdigest()
                info = tarfile.TarInfo(f'{name}/{relative}')
                info.size = len(data)
                info.mode = 0o755 if path.suffix == '.sh' else 0o644
                archive.addfile(info, BytesIO(data))
            data = (json.dumps(checksums, indent=2, sort_keys=True) + '\n').encode()
            info = tarfile.TarInfo(f'{name}/MANIFEST.sha256.json')
            info.size = len(data)
            info.mode = 0o644
            archive.addfile(info, BytesIO(data))
    digest = hashlib.sha256(target.read_bytes()).hexdigest()
    target.with_suffix(target.suffix + '.sha256').write_text(f'{digest}  {target.name}\n')
    return target


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT / 'dist')
    print(build(parser.parse_args().output))
