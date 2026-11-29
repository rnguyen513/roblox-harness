import subprocess,sys
from pathlib import Path
checks=[('hospitality-v7.playtest.json','hospitality'),('spatial-v7.playtest.json','spatial'),('lift-v7.playtest.json','lift'),('walking-v7.playtest.json','walking')]
if len(sys.argv)>1:checks=checks[next(i for i,x in enumerate(checks) if x[1]==sys.argv[1]):]
for manifest,name in checks:
 out=Path('artifacts/prism-v7')/name;out.mkdir(parents=True,exist_ok=True)
 proc=subprocess.Popen(['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/'+manifest,'--timeout','180','--output',str(out)],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
 with (out/'runner.log').open('w') as f:
  for line in proc.stdout:print(name+': '+line,end='',flush=True);f.write(line);f.flush()
 if proc.wait():raise SystemExit(name+' failed')
