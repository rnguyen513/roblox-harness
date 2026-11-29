#!/usr/bin/env python3
"""Serial verification using the unmodified harness runner."""
import subprocess
from pathlib import Path
checks=[('persistence.playtest.json','persistence-final-v2',120),('cloud-rejoin.playtest.json','cloud-rejoin-v2',120),('interactions.playtest.json','real-input-final',120),('physical.playtest.json','physical-final',120),('scale.playtest.json','scale-optimized',120),('multiplayer.json','multiplayer-styles',180)]
for manifest,name,timeout in checks:
    out='artifacts/prism-v2/'+name;Path(out).mkdir(parents=True,exist_ok=True)
    cmd=['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/'+manifest,'--timeout',str(timeout),'--output',out]
    proc=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    for line in proc.stdout:
        print(name+': '+line,end='',flush=True)
        if line.startswith('PASS Welcome-back screen displays'):
            subprocess.run(['docker','compose','exec','-T','studio','python','scripts/screenshot.py',out+'/offline-welcome.png'],check=True)
    if proc.wait():raise SystemExit(f'Failed: {manifest}')
print('FINAL_SUITE_PASSED',flush=True)
