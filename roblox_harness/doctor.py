"""Read-only host diagnostics for the supported Linux/NVIDIA environment."""
import argparse
import json
import os
import platform
import re
import shutil
import subprocess

from .paths import workspace_root


def checks():
    results = []

    def record(name, ok, detail):
        results.append({'check': name, 'passed': bool(ok), 'detail': detail})

    record('platform', platform.system() == 'Linux' and platform.machine() == 'x86_64',
           f'{platform.system()} {platform.machine()}; requires Linux x86_64')
    root = workspace_root()
    record('workspace', os.access(root, os.W_OK), str(root))
    for name, command in [
        ('docker', ['docker', 'info', '--format', '{{.ServerVersion}}']),
        ('compose', ['docker', 'compose', 'version', '--short']),
        ('gpu', ['nvidia-smi', '--query-gpu=name,driver_version', '--format=csv,noheader']),
        ('compose-config', ['docker', 'compose', 'config', '--quiet']),
    ]:
        if not shutil.which(command[0]):
            record(name, False, f'{command[0]} is not installed')
            continue
        try:
            result = subprocess.run(command, cwd=root, capture_output=True, text=True, timeout=30)
            ok = result.returncode == 0
            detail = (result.stdout + result.stderr).strip()
            if name == 'compose' and ok:
                version = re.search(r'(\d+)\.(\d+)', result.stdout)
                ok = bool(version and tuple(map(int, version.groups())) >= (2, 30))
                detail += '; requires Compose 2.30+'
            record(name, ok, detail)
        except (OSError, subprocess.TimeoutExpired) as error:
            record(name, False, str(error))
    for directory in ('.container-state', 'artifacts', 'build'):
        path = root / directory
        record(directory, not path.exists() or os.access(path, os.W_OK),
               'writable or will be created' if not path.exists() or os.access(path, os.W_OK)
               else f'{path} is not writable; check ownership')
    return results


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--json', action='store_true')
    args = parser.parse_args()
    results = checks()
    if args.json:
        print(json.dumps(results, indent=2))
    else:
        for result in results:
            print(f"{'PASS' if result['passed'] else 'FAIL'} {result['check']}: {result['detail']}")
    raise SystemExit(0 if all(r['passed'] for r in results) else 1)
