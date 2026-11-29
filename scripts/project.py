#!/usr/bin/env python3
"""Select a game for Docker Compose without editing the harness or image."""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
sub = parser.add_subparsers(dest='mode', required=True)
rojo = sub.add_parser('rojo', help='Build/serve a Rojo project; optionally sync into an existing place')
rojo.add_argument('project', type=Path, help='Path to a .project.json file')
rojo.add_argument('--root', type=Path, help='Mount a larger root if the project references sibling directories')
rojo.add_argument('--place', type=Path, help='Open this existing place instead of generating one')
place = sub.add_parser('place', help='Open a local .rbxl or .rbxlx without Rojo')
place.add_argument('place', type=Path)
sub.add_parser('home', help='Open Studio home to select a cloud experience or create a place')
args = parser.parse_args()

def existing(path, suffixes):
    path = path.expanduser().resolve()
    if not path.is_file() or not any(path.name.endswith(s) for s in suffixes):
        parser.error(f'Expected an existing {suffixes} file: {path}')
    return path

root = ROOT
project_name = 'default.project.json'
place_name = ''
if args.mode == 'rojo':
    project = existing(args.project, ('.project.json',))
    root = args.root.expanduser().resolve() if args.root else project.parent
    if not project.is_relative_to(root):
        parser.error('Project must be inside --root')
    project_name = project.relative_to(root).as_posix()
    if args.place:
        path = existing(args.place, ('.rbxl', '.rbxlx'))
        if not path.is_relative_to(root):
            parser.error('--place must be inside the mounted project root')
        place_name = path.relative_to(root).as_posix()
elif args.mode == 'place':
    path = existing(args.place, ('.rbxl', '.rbxlx'))
    root, place_name = path.parent, path.name

settings = {'ROBLOX_MODE': args.mode, 'ROBLOX_PROJECT_DIR': str(root),
            'ROBLOX_PROJECT_FILE': project_name, 'ROBLOX_PLACE_FILE': place_name}
env = ROOT / '.env'
lines = env.read_text().splitlines() if env.exists() else []
lines = [line for line in lines if line.split('=', 1)[0] not in settings]
for key, value in settings.items():
    if any(c in value for c in "\n\r'"):
        parser.error('Project paths containing newlines or single quotes are not supported')
    # Single quotes prevent Compose variable interpolation in user paths.
    lines.append(f"{key}='{value}'")
env.write_text('\n'.join(lines) + '\n')
print(json.dumps(settings, indent=2))
print('Selected. Run ./scripts/container-up.sh to apply (save open Studio edits first).')
