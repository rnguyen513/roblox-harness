import subprocess
from pathlib import Path
for manifest,name in [('economy-v7.playtest.json','economy'),('multiplayer.json','multiplayer')]:
 out=Path('artifacts/prism-v7')/name;out.mkdir(parents=True,exist_ok=True)
 with (out/'runner.log').open('w') as f:
  p=subprocess.run(['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/'+manifest,'--timeout','180','--output',str(out)],stdout=f,stderr=subprocess.STDOUT)
 if p.returncode:raise SystemExit(name+' failed')
 print(name+' passed',flush=True)
subprocess.run(['python3','games/prism-palace/dev/v7/gallery.py'],check=True)
