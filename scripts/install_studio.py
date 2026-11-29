#!/usr/bin/env python3
"""Install official Studio packages into a versioned, validated local layout."""
import argparse
import concurrent.futures
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def fetch(url):
    return subprocess.check_output(['curl', '-fsSL', '--retry', '2', '--max-time', '120', url])


def parse_manifest(text):
    lines = text.splitlines()
    if not lines or lines[0] != 'v0' or (len(lines) - 1) % 4:
        raise ValueError('Malformed Studio package manifest')
    packages = [lines[i:i + 4] for i in range(1, len(lines), 4)]
    seen = set()
    for name, checksum, compressed, size in packages:
        if not re.fullmatch(r'[\w.-]+', name) or name in seen:
            raise ValueError(f'Invalid or duplicate package name: {name}')
        if not re.fullmatch(r'[0-9a-f]{32}', checksum):
            raise ValueError(f'Invalid package checksum: {name}')
        if not compressed.isdigit() or not size.isdigit():
            raise ValueError(f'Invalid package sizes: {name}')
        seen.add(name)
    if not packages:
        raise ValueError('Empty package manifest')
    return packages


def extract(archive, target):
    target = target.resolve()
    target.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(archive) as zipped:
        for entry in zipped.infolist():
            # Roblox archives include Windows-style root directory entries.
            relative = entry.filename.replace('\\', '/').lstrip('/')
            path = (target / relative).resolve()
            if not path.is_relative_to(target) or ':' in relative:
                raise ValueError(f'Unsafe archive path: {entry.filename}')
            if entry.is_dir() or not relative or relative.endswith('/'):
                path.mkdir(parents=True, exist_ok=True)
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                with zipped.open(entry) as source, path.open('wb') as output:
                    shutil.copyfileobj(source, output)


def install(version, root=ROOT):
    guid = version['clientVersionUpload']
    if not re.fullmatch(r'version-[0-9a-f]+', guid):
        raise ValueError('Invalid Studio deployment ID')
    cache = root / '.tools/downloads/studio'
    cache.mkdir(parents=True, exist_ok=True)
    parent = root / '.tools/studio'
    parent.mkdir(parents=True, exist_ok=True)
    destination = parent / guid
    if destination.exists():
        raise FileExistsError(f'{destination} already exists; use a clean install directory')
    base = 'https://setup.rbxcdn.com/channel/common/' + guid + '-'
    packages = parse_manifest(fetch(base + 'rbxPkgManifest.txt').decode())
    installer = fetch(base + 'RobloxStudioInstaller.exe')
    directories = None
    for match in re.finditer(rb'\x00(\{"[^\x00]+\})\x00', installer):
        try:
            candidate = json.loads(match[1])
            if isinstance(candidate, dict) and 'RobloxStudio.zip' in candidate:
                directories = candidate
                break
        except (ValueError, UnicodeDecodeError):
            pass
    if not directories:
        raise ValueError("Installer's package directory map was not found")
    print('Installing', version['version'], guid, flush=True)
    with tempfile.TemporaryDirectory(dir=parent, prefix='.install-') as directory:
        staging = Path(directory)

        def install_package(package):
            name, checksum, compressed, size = package
            if name == 'RobloxStudioInstaller.exe':
                return
            archive = cache / (checksum + '.zip')
            if not archive.exists() or hashlib.md5(archive.read_bytes()).hexdigest() != checksum:
                data = fetch(base + name)
                if len(data) != int(compressed) or hashlib.md5(data).hexdigest() != checksum:
                    raise ValueError(name + ' size or checksum mismatch')
                archive.write_bytes(data)
            target = (staging / directories[name].replace('\\', '/')).resolve()
            if not target.is_relative_to(staging):
                raise ValueError(f'Unsafe package directory: {name}')
            extract(archive, target)
            print('Installed', name, flush=True)

        with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
            list(pool.map(install_package, packages))
        for required in ('RobloxStudioBeta.exe', 'StudioMCP.exe'):
            if not (staging / required).is_file():
                raise ValueError(f'Studio deployment does not contain {required}')
        (staging / 'AppSettings.xml').write_text(
            '<?xml version="1.0" encoding="UTF-8"?><Settings>'
            '<ContentFolder>content</ContentFolder><BaseUrl>http://www.roblox.com</BaseUrl></Settings>'
        )
        staging.rename(destination)
    (root / '.tools/studio-version.json').write_text(json.dumps(version, indent=2) + '\n')
    link = parent / 'current'
    temporary = parent / '.current-new'
    temporary.unlink(missing_ok=True)
    temporary.symlink_to(guid, target_is_directory=True)
    temporary.replace(link)
    print('Studio installed:', destination, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--version', help='Pinned version; requires --build')
    parser.add_argument('--build', help='Pinned deployment ID; requires --version')
    args = parser.parse_args()
    if bool(args.version) != bool(args.build):
        parser.error('--version and --build must be supplied together')
    version = ({'version': args.version, 'clientVersionUpload': args.build, 'bootstrapperVersion': ''}
               if args.build else json.loads(fetch('https://clientsettingscdn.roblox.com/v2/client-version/WindowsStudio64')))
    install(version)


if __name__ == '__main__':
    main()
