"""Phone simulator smoke test using OS clicks for inset-sensitive buttons.

Run with Studio at 1600x900, iPhone XR landscape, Physical Size. The desktop
coordinates describe this fixed test harness, not game layout behavior.
"""
import json
from pathlib import Path
import subprocess
import time
from rpc import call, studio

root = Path(__file__).resolve().parents[1]
out = root.parents[1] / 'artifacts/epic-boss-battle-v1/phone-ui-v04-desktop'
out.mkdir(parents=True, exist_ok=True)
sid = studio()
report = {'status': 'running', 'input': 'OS mouse clicks in touch simulator, native wheel scrolling', 'steps': []}

def rpc(tool, args):
    return call(tool, dict(args, studio_id=sid))

def lua(code, model):
    raw = rpc('execute_luau', {'datamodel_type': model, 'code': code})['content'][0]['text']
    try:
        return json.loads(raw)
    except ValueError:
        return raw

def save():
    (out / 'result.json').write_text(json.dumps(report, indent=2) + '\n')

try:
    rpc('start_stop_play', {'is_start': False})
    for step in json.loads((root / 'mobile-playtest.json').read_text())['steps']:
        entry = {'name': step['name'], 'status': 'running'}
        report['steps'].append(entry)
        save()
        if 'lua' in step:
            deadline = time.monotonic() + step.get('timeout', 0)
            while True:
                value = lua(step['lua'], step.get('model', 'Edit'))
                if value is True:
                    break
                if time.monotonic() >= deadline:
                    raise AssertionError(f"{step['name']}: {value}")
                time.sleep(.5)
        else:
            args = step.get('arguments', {})
            actions = args.get('actions', [])
            if actions and actions[0]['action'] in ('mouseButtonClick', 'mouseButtonDown') and actions[0].get('instance_path'):
                path = actions[0]['instance_path'].replace('LocalPlayer.', 'game.Players.LocalPlayer.')
                point = lua(f'local b={path};local p=b.AbsolutePosition+b.AbsoluteSize/2;return {{x=p.X,y=p.Y}}', 'Client')
                x, y = round(440 + point['x'] * .674), round(411 + point['y'] * .674)
                command=['docker', 'compose', 'exec', '-T', 'studio', 'env', 'DISPLAY=:99', 'xdotool']
                if actions[0]['action']=='mouseButtonDown':
                    subprocess.run(command+['mousemove',str(x),str(y),'mousedown','1'],check=True)
                    time.sleep(1.8)
                    subprocess.run(command+['mouseup','1'],check=True)
                else:
                    subprocess.run(command+['mousemove',str(x),str(y),'click','1'],check=True)
                time.sleep(.3)
                if path.endswith('.Close'):
                    assert lua(f'return not {path}.Parent.Visible', 'Client') is True, 'OS close click did not dismiss menu'
            else:
                rpc(step['tool'], args)
        entry['status'] = 'passed'
        print('PASS', step['name'], flush=True)
        save()
    rpc('screen_capture', {'capture_id': 'PhoneCompleted'})
    report['status'] = 'passed'
except Exception as error:
    report['status'] = 'failed'
    report['error'] = str(error)
    raise
finally:
    save()
    (out / 'console.json').write_text(json.dumps(rpc('get_console_output', {}), indent=2))
    rpc('start_stop_play', {'is_start': False})
