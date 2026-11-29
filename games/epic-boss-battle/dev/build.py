"""Build a complete place, including generated models and Studio-only chat settings."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile

parser=argparse.ArgumentParser()
parser.add_argument('--xml',action='store_true')
args=parser.parse_args()
output='EpicBossBattle.rbxlx' if args.xml else 'EpicBossBattle.rbxl'
root = Path(__file__).resolve().parents[1]
project = json.loads((root / 'default.project.json').read_text())
# ChatVersion can be serialized but cannot be assigned by a Rojo plugin at runtime.
project['tree']['TextChatService']['$properties']['ChatVersion'] = 'TextChatService'
project['tree']['ReplicatedStorage']['BattleAssets'] = {'$path': 'assets/BattleAssets.rbxm'}
(root / 'build').mkdir(exist_ok=True)
with tempfile.NamedTemporaryFile(mode='w', suffix='.project.json', prefix='build-', dir=root) as manifest:
    json.dump(project, manifest)
    manifest.flush()
    subprocess.run([
        'docker', 'compose', 'exec', '-T', 'studio', '.tools/bin/rojo', 'build',
        '/project/' + Path(manifest.name).name,
        '-o', '/project/build/'+output,
    ], cwd=root.parents[1], check=True)
print(root / 'build' / output)
