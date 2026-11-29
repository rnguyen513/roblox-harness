"""Run the visual patch and relevant regression suites through the existing harness."""
import subprocess
from pathlib import Path
for name in ['physical','ux','environment','scale']:
 out=Path('artifacts/prism-v3.1')/(name+'-final');out.mkdir(parents=True,exist_ok=True)
 proc=subprocess.Popen(['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/'+name+'.playtest.json','--timeout','180','--output',str(out)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
 with (out/'runner.log').open('w') as f:
  for line in proc.stdout:
   print(name+': '+line,end='',flush=True);f.write(line);f.flush()
 if proc.wait():raise SystemExit(name+' failed')
