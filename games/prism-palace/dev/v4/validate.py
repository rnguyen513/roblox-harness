"""Modernization regression suite through the existing containerized runner."""
import subprocess,sys
from pathlib import Path
checks=[('modern.playtest.json','modern-final'),('visual.playtest.json','visual-final'),('guide-camera.playtest.json','guide-camera-final'),('physical.playtest.json','physical-final'),('families.playtest.json','families-final'),('playtest.json','core-final'),('ux.playtest.json','ux-final'),('prestige.playtest.json','prestige-final'),('environment.playtest.json','environment-final'),('scale.playtest.json','scale-final'),('interactions.playtest.json','security-final'),('multiplayer.json','multiplayer-final')]
if len(sys.argv)>1:checks=checks[next(i for i,x in enumerate(checks) if x[1]==sys.argv[1]):]
for manifest,name in checks:
 out=Path('artifacts/prism-v4')/name;out.mkdir(parents=True,exist_ok=True)
 cmd=['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/'+manifest,'--timeout','180','--output',str(out)]
 if name=='families-final':cmd=[sys.executable,'games/prism-palace/dev/run_families.py',str(out)]
 proc=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
 with (out/'runner.log').open('w') as f:
  for line in proc.stdout:
   print(name+': '+line,end='',flush=True);f.write(line);f.flush()
 if proc.wait():raise SystemExit(name+' failed')
print('MODERNIZATION_REGRESSIONS_PASSED',flush=True)
