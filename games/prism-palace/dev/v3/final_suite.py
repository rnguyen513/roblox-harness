"""Serial v3 validation through the existing unmodified playtest runner."""
import subprocess,sys
from pathlib import Path
checks=[('playtest.json','core-final',180),('physical.playtest.json','physical-final',180),('families.playtest.json','families-final',180),('interactions.playtest.json','security-final',180),('environment.playtest.json','environment-final',180),('ux.playtest.json','ux-final',180),('prestige.playtest.json','prestige-final',180),('multiplayer.json','multiplayer-final',180),('scale.playtest.json','scale-final',180)]
if len(sys.argv)>1:
    start=next(i for i,c in enumerate(checks) if c[1]==sys.argv[1]);checks=checks[start:]
for manifest,name,timeout in checks:
    out='artifacts/prism-v3/'+name;Path(out).mkdir(parents=True,exist_ok=True)
    cmd=['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/'+manifest,'--timeout',str(timeout),'--output',out]
    if name=='families-final':cmd=[sys.executable,'games/prism-palace/dev/run_families.py',out]
    proc=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    with (Path(out)/'runner.log').open('w') as log:
        for line in proc.stdout:
            print(name+': '+line,end='',flush=True);log.write(line);log.flush()
        if proc.wait():raise SystemExit(f'Failed: {manifest}')
print('V3_FINAL_SUITE_PASSED',flush=True)
