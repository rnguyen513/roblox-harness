#!/usr/bin/env python3
"""Install official Studio packages locally, following Vinegar/rbxbin's layout."""
import concurrent.futures
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
CACHE = ROOT / ".tools/downloads/studio"
CACHE.mkdir(parents=True, exist_ok=True)

def fetch(url):
    return subprocess.check_output(["curl", "-fsSL", "--retry", "2", "--max-time", "120", url])

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--version", help="Pinned Studio version; requires --build")
parser.add_argument("--build", help="Pinned version-... deployment ID; requires --version")
args = parser.parse_args()
if bool(args.version) != bool(args.build):
    parser.error("--version and --build must be supplied together")
version = ({"version": args.version, "clientVersionUpload": args.build, "bootstrapperVersion": ""}
           if args.build else json.loads(fetch("https://clientsettingscdn.roblox.com/v2/client-version/WindowsStudio64")))
guid = version["clientVersionUpload"]
base = "https://setup.rbxcdn.com/channel/common/" + guid + "-"
destination = ROOT / ".tools/studio" / guid
destination.mkdir(parents=True, exist_ok=True)
manifest = fetch(base + "rbxPkgManifest.txt").decode().splitlines()
assert manifest.pop(0) == "v0"
packages = [manifest[i:i+4] for i in range(0, len(manifest), 4)]
installer = fetch(base + "RobloxStudioInstaller.exe")
directories = None
for match in re.finditer(rb'\x00(\{"[^\x00]+\})\x00', installer):
    try:
        candidate = json.loads(match[1])
        if "RobloxStudio.zip" in candidate:
            directories = candidate
            break
    except (ValueError, UnicodeDecodeError):
        pass
assert directories, "Installer's package directory map was not found"

def install(package):
    name, checksum, compressed, size = package
    if name == "RobloxStudioInstaller.exe":
        return
    archive = CACHE / (checksum + ".zip")
    if not archive.exists() or hashlib.md5(archive.read_bytes()).hexdigest() != checksum:
        data = fetch(base + name)
        assert hashlib.md5(data).hexdigest() == checksum, name + " checksum mismatch"
        archive.write_bytes(data)
    target = (destination / directories[name].replace("\\", "/")).resolve()
    assert target.is_relative_to(destination.resolve())
    target.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(archive) as zipped:
        for entry in zipped.infolist():
            # Roblox archives include Windows-style root directory entries.
            relative = entry.filename.replace("\\", "/").lstrip("/")
            path = (target / relative).resolve()
            assert path.is_relative_to(target), "Unsafe archive path"
            if entry.is_dir() or not relative or relative.endswith("/"):
                path.mkdir(parents=True, exist_ok=True)
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                with zipped.open(entry) as source, path.open("wb") as output:
                    shutil.copyfileobj(source, output)
    print("Installed", name, flush=True)

print("Installing", version["version"], guid, flush=True)
with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
    list(pool.map(install, packages))
(destination / "AppSettings.xml").write_text(
    '<?xml version="1.0" encoding="UTF-8"?><Settings>'
    '<ContentFolder>content</ContentFolder><BaseUrl>http://www.roblox.com</BaseUrl></Settings>'
)
(ROOT / ".tools/studio-version.json").write_text(json.dumps(version, indent=2) + "\n")
link = ROOT / ".tools/studio/current"
if link.is_symlink():
    link.unlink()
link.symlink_to(guid, target_is_directory=True)
print("Studio installed:", destination, flush=True)
