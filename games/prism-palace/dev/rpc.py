#!/usr/bin/env python3
"""Convenience wrapper around the existing harness RPC, with automatic Studio discovery."""
import json, subprocess, sys

def call(tool,args):
    p=subprocess.run(['docker','compose','exec','-T','studio','python','scripts/studio_rpc.py',tool,json.dumps(args),'--timeout','120'],capture_output=True,text=True)
    if p.returncode: raise RuntimeError(p.stdout+p.stderr)
    return json.loads(p.stdout)

def studio():
    r=call('list_roblox_studios',{})
    studios=json.loads(r['content'][0]['text'])['studios']
    return next((s['id'] for s in studios if 'Prism' in (s.get('name') or '')),studios[0]['id'])

if __name__=='__main__':
    if sys.argv[1]=='lua':
        code=open(sys.argv[3]).read() if len(sys.argv)>3 else sys.stdin.read()
        result=call('execute_luau',{'studio_id':studio(),'datamodel_type':sys.argv[2],'code':code})
    else:
        args=json.loads(sys.argv[2]) if len(sys.argv)>2 else {}
        args['studio_id']=studio();result=call(sys.argv[1],args)
    print(json.dumps(result,indent=2))
