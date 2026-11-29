"""Run the existing harness, supplying native number keys reserved by Studio CoreGUI."""
import subprocess,sys
from pathlib import Path
out=sys.argv[1] if len(sys.argv)>1 else 'artifacts/prism-v3/families-final'
keys={'One':'1','Two':'2','Three':'3','Four':'4'}
proc=subprocess.Popen(['docker','compose','exec','-T','studio','python','scripts/playtest.py','/project/families.playtest.json','--timeout','180','--output',out],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
for line in proc.stdout:
    print(line,end='',flush=True)
    for name,key in keys.items():
        if line.strip()=='PASS Native card shortcut '+name:
            subprocess.run(['docker','compose','exec','-T','studio','xdotool','mousemove','700','330','click','1','key',key],check=True)
            print('NATIVE_KEY_SENT '+key,flush=True)
sys.exit(proc.wait())
