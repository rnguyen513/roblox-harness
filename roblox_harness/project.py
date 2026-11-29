"""Validate project selection and atomically persist Compose configuration."""
import argparse
import json
import os
from pathlib import Path
import tempfile

from .paths import workspace_root


def write_env(path, settings):
    for value in settings.values():
        if any(c in value for c in "\n\r'\\"):
            raise ValueError('Paths containing newlines, backslashes or single quotes are not supported')
    lines = path.read_text().splitlines() if path.exists() else []
    lines = [line for line in lines if line.split('=', 1)[0].strip().removeprefix('export ') not in settings]
    lines.extend(f"{key}='{value}'" for key, value in settings.items())
    fd, temporary = tempfile.mkstemp(dir=path.parent, prefix='.env-')
    try:
        with os.fdopen(fd, 'w') as stream:
            stream.write('\n'.join(lines) + '\n')
        os.replace(temporary, path)
    finally:
        Path(temporary).unlink(missing_ok=True)


def select(mode, project=None, root=None, place=None, workspace=None):
    workspace = Path(workspace) if workspace else workspace_root()

    def existing(path, suffixes):
        path = Path(path).expanduser().resolve()
        if not path.is_file() or not path.name.endswith(suffixes):
            raise ValueError(f'Expected an existing {suffixes} file: {path}')
        return path

    project_name, place_name = 'default.project.json', ''
    mount = workspace
    if mode == 'rojo':
        project = existing(project, ('.project.json',))
        data = json.loads(project.read_text())
        if not isinstance(data, dict) or not isinstance(data.get('tree'), dict):
            raise ValueError('Rojo project must contain a tree object')
        mount = Path(root).expanduser().resolve() if root else project.parent
        if not project.is_relative_to(mount):
            raise ValueError('Project must be inside --root')
        project_name = project.relative_to(mount).as_posix()
        if place:
            place = existing(place, ('.rbxl', '.rbxlx'))
            if not place.is_relative_to(mount):
                raise ValueError('--place must be inside the mounted project root')
            place_name = place.relative_to(mount).as_posix()
    elif mode == 'place':
        place = existing(place, ('.rbxl', '.rbxlx'))
        mount, place_name = place.parent, place.name
    elif mode != 'home':
        raise ValueError(f'Unknown mode: {mode}')
    settings = {'ROBLOX_MODE': mode, 'ROBLOX_PROJECT_DIR': str(mount),
                'ROBLOX_PROJECT_FILE': project_name, 'ROBLOX_PLACE_FILE': place_name}
    write_env(workspace / '.env', settings)
    return settings


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='mode', required=True)
    rojo = sub.add_parser('rojo', help='Build/serve a Rojo project')
    rojo.add_argument('project', type=Path)
    rojo.add_argument('--root', type=Path)
    rojo.add_argument('--place', type=Path)
    place = sub.add_parser('place', help='Open a local place without Rojo')
    place.add_argument('place', type=Path)
    sub.add_parser('home', help='Open Studio home')
    args = parser.parse_args()
    try:
        settings = select(**vars(args))
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(json.dumps(settings, indent=2))
    print('Selected. Run ./scripts/container-up.sh to apply (save Studio edits first).')
