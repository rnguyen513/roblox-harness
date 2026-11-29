"""Check the desktop and services selected for the current project mode."""
import os
from pathlib import Path
import urllib.request

urls = ['http://127.0.0.1:6080/vnc.html']
if os.environ.get('ROBLOX_MODE', 'rojo') == 'rojo':
    urls.append('http://127.0.0.1:34872/')
for url in urls:
    with urllib.request.urlopen(url, timeout=3) as response:
        assert response.status == 200
for process in Path('/proc').iterdir():
    if not process.name.isdigit():
        continue
    try:
        if b'RobloxStudioBeta.exe' in (process / 'cmdline').read_bytes():
            break
    except (FileNotFoundError, PermissionError):
        continue
else:
    raise RuntimeError('Studio is not running')
