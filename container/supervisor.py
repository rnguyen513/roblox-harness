"""Supervise the development desktop and shut down its Wine prefix cleanly."""
import os
from pathlib import Path
import signal
import shutil
import subprocess
import tempfile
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
    with open('/state/logs/' + name + '.log', 'ab', buffering=0) as log:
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
    subprocess.run(['wine', 'wineboot', '-u'], check=True, timeout=120)
    webview = Path('/state/wine/drive_c/Program Files (x86)/Microsoft/EdgeWebView/Application') / os.environ['WEBVIEW2_VERSION'] / 'msedgewebview2.exe'
    if not webview.is_file():
        print('Installing pinned WebView2 runtime for Studio sign-in', flush=True)
        subprocess.run(['wine', 'reg', 'add', r'HKCU\Software\Wine\AppDefaults\msedgewebview2.exe',
                        '/v', 'Version', '/t', 'REG_SZ', '/d', 'win7', '/f'], check=True, timeout=30)
        # Microsoft's self-extractor writes beside its executable. Keep the
        # image immutable and provide a private writable installation directory.
        with tempfile.TemporaryDirectory(dir='/state', prefix='.webview-install-') as directory:
            installer = Path(directory) / 'webview2.exe'
            shutil.copyfile('/opt/roblox/.tools/webview2.exe', installer)
            subprocess.run(['wine', str(installer), '--msedgewebview',
                            '--do-not-launch-msedge', '--system-level'], check=True, timeout=180)
        if not webview.is_file():
            raise RuntimeError('WebView2 installation did not produce the expected runtime')
    appdata = subprocess.check_output(['wine', 'cmd', '/c', 'echo %LOCALAPPDATA%'], text=True, timeout=30).strip()
    plugins = Path(subprocess.check_output(['winepath', '-u', appdata], text=True, timeout=30).strip()) / 'Roblox/Plugins'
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
            subprocess.run(['rojo', 'build', str(project), '--output', str(place)], check=True, timeout=120)
        start('rojo', ['rojo', 'serve', str(project), '--address', '127.0.0.1'], cwd=str(project.parent))
    command = ['wine', '/opt/roblox/.tools/studio/current/RobloxStudioBeta.exe']
    if place:
        windows_path = subprocess.check_output(['winepath', '-w', str(place)], text=True, timeout=30).strip()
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
