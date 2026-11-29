#!/usr/bin/env python3
"""Run the existing playtest runner and capture the real offline welcome screen."""
import subprocess,sys
from pathlib import Path
out=sys.argv[1] if len(sys.argv)>1 else 'artifacts/prism-v2/cloud-rejoin-final'
Path(out).mkdir(parents=True,exist_ok=True)
cmd=['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/cloud-rejoin.playtest.json','--output',out]
proc=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
for line in proc.stdout:
 print(line,end='',flush=True)
 if line.startswith('PASS Welcome-back screen displays'):
  subprocess.run(['docker','compose','exec','-T','studio','python','scripts/screenshot.py',out+'/offline-welcome.png'],check=True)
sys.exit(proc.wait())
