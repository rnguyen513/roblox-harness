"""Supervise the development desktop and shut down its Wine prefix cleanly."""
import os
from pathlib import Path
import signal
import subprocess
import time
import sys

children = []
stopping = False
failed = False

def project_file(variable, suffixes):
    value = os.environ.get(variable, '')
    path = (Path('/project') / value).resolve()
    if not value or not path.is_relative_to('/project') or not path.is_file():
        raise ValueError(f'{variable} must name an existing file inside /project: {value!r}')
    if not any(path.name.endswith(suffix) for suffix in suffixes):
        raise ValueError(f'{variable}: expected one of {suffixes}, got {path.name!r}')
    return path

def stop(*_):
    global stopping
    stopping = True

def start(name, command, cwd=None):
    log = open('/state/logs/' + name + '.log', 'ab', buffering=0)
    process = subprocess.Popen(command, stdout=log, stderr=log, cwd=cwd)
    children.append((name, process))
    print(name, 'started', process.pid, flush=True)
    return process

signal.signal(signal.SIGTERM, stop)
signal.signal(signal.SIGINT, stop)
try:
    mode = os.environ.get('ROBLOX_MODE', 'rojo')
    if mode not in ('rojo', 'place', 'home'):
        raise ValueError(f'Unknown ROBLOX_MODE: {mode!r}')
    project = project_file('ROBLOX_PROJECT_FILE', ('.project.json',)) if mode == 'rojo' else None
    place = project_file('ROBLOX_PLACE_FILE', ('.rbxl', '.rbxlx')) if mode == 'place' or os.environ.get('ROBLOX_PLACE_FILE') else None
    for name in ['Desktop', 'Documents', 'Downloads', 'Music', 'Pictures', 'Videos']:
        (Path.home() / name).mkdir(parents=True, exist_ok=True)
    start('xvfb', ['Xvfb', ':99', '-screen', '0', '1600x900x24', '-nolisten', 'tcp'])
    for _ in range(50):
        if subprocess.run(['xdpyinfo'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0:
            break
        time.sleep(0.1)
    else:
        raise RuntimeError('Virtual display did not start')
    start('openbox', ['openbox', '--sm-disable'])
    start('x11vnc', ['x11vnc', '-display', ':99', '-localhost', '-nopw', '-forever', '-shared', '-rfbport', '5901'])
    start('novnc', ['websockify', '--web', '/opt/roblox/.tools/novnc', '0.0.0.0:6080', '127.0.0.1:5901'])
    subprocess.run(['wine', 'wineboot', '-u'], check=True)
    plugins = Path('/state/wine/drive_c/users/ryan/AppData/Local/Roblox/Plugins')
    plugins.mkdir(parents=True, exist_ok=True)
    (plugins / 'Rojo.rbxm').write_bytes(Path('/opt/roblox/.tools/Rojo.rbxm').read_bytes())
    if project:
        if not place:
            # Generated files are disposable. Never build over a user's existing place.
            import json
            import re
            name = json.loads(project.read_text()).get('name', project.stem)
            name = re.sub(r'[^\w .-]', '_', name).strip('.') or 'Game'
            place = Path('/state/build') / (name + '.rbxlx')
            place.parent.mkdir(parents=True, exist_ok=True)
            subprocess.run(['rojo', 'build', str(project), '--output', str(place)], check=True)
        start('rojo', ['rojo', 'serve', str(project), '--address', '127.0.0.1'], cwd=str(project.parent))
    command = ['wine', '/opt/roblox/.tools/studio/current/RobloxStudioBeta.exe']
    if place:
        windows_path = subprocess.check_output(['winepath', '-w', str(place)], text=True).strip()
        command.append(windows_path)
    start('studio', command, cwd='/opt/roblox/.tools/studio/current')
    while not stopping:
        for name, child in children:
            if child.poll() is not None:
                print(name, 'exited', child.returncode, flush=True)
                stopping = True
                failed = name != 'studio' or child.returncode != 0
                break
        time.sleep(1)
finally:
    subprocess.run(['wineserver', '-k'], check=False)
    for name, child in reversed(children):
        if child.poll() is None:
            child.terminate()
    for name, child in reversed(children):
        try:
            child.wait(timeout=5)
        except subprocess.TimeoutExpired:
            child.kill()
if failed:
    sys.exit(1)
