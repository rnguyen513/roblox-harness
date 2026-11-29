#!/usr/bin/env python3
"""Confirm every Rojo-managed source in the open Edit model matches disk."""
import hashlib, json
from pathlib import Path
from rpc import call, studio
root=Path(__file__).resolve().parents[1]
paths={}
for path in (root/'src').rglob('*.luau'):
 rel=path.relative_to(root).as_posix()
 bits=path.relative_to(root/'src').parts
 prefix={'shared':'game.ReplicatedStorage.Prism','server':'game.ServerScriptService.PrismServer','client':'game.StarterPlayer.StarterPlayerScripts.PrismClient'}[bits[0]]
 name=bits[-1].split('.')[0]
 paths[rel]=prefix if name=='init' else prefix+'.'+name

code="local result={}\nlocal function digest(s) local a,b=0,0;for i=1,#s do local v=string.byte(s,i);a=(a*31+v)%2147483647;b=(b*131+v)%2147483629 end;return {bytes=#s,a=a,b=b} end\n"
code+='\n'.join('result['+json.dumps(k)+']=digest('+v+'.Source)' for k,v in paths.items())
code+='\nreturn game:GetService("HttpService"):JSONEncode(result)'
result=call('execute_luau',{'studio_id':studio(),'datamodel_type':'Edit','code':code})
data=json.loads(result['content'][0]['text'])
for name in paths:
    raw=(root/name).read_bytes(); a=b=0
    for byte in raw:
        a=(a*31+byte)%2147483647; b=(b*131+byte)%2147483629
    assert data[name]=={'bytes':len(raw),'a':a,'b':b},f'Studio source differs: {name}'
print(json.dumps({'status':'passed','files':len(paths),'method':'byte length and two independent rolling checksums compared with Studio','sha256':{name:hashlib.sha256((root/name).read_bytes()).hexdigest() for name in paths}},indent=2))
