"""Use the shared container Studio bridge, always targeting Epic Boss Battle."""
import json, subprocess, sys

def call(tool,args):
    result=subprocess.run(['docker','compose','exec','-T','studio','python','scripts/studio_rpc.py',tool,json.dumps(args),'--timeout','180'],capture_output=True,text=True)
    if result.returncode: raise RuntimeError(result.stdout+result.stderr)
    data=json.loads(result.stdout)
    if data.get('isError'): raise RuntimeError(data)
    return data

def studio():
    data=call('list_roblox_studios',{})
    studios=json.loads(data['content'][0]['text'])['studios']
    matches=[s for s in studios if 'epicbossbattle' in (s.get('name') or '').lower().replace(' ','')]
    if len(matches)==1: return matches[0]['id']
    if len(studios)==1 and not studios[0].get('name'):
        sid=studios[0]['id']
        for model in ('Edit','Server'):
            try:
                probe=call('execute_luau',{'studio_id':sid,'datamodel_type':model,'code':"return game.ReplicatedStorage:FindFirstChild('EpicBossBattle')~=nil and (game.PlaceId==0 or game.PlaceId==82085297893780)"})
                if probe['content'][0]['text']=='true': return sid
            except RuntimeError:
                pass
    raise RuntimeError(f'Expected one Epic Boss Battle Studio: {studios}')

if __name__=='__main__':
    if sys.argv[1]=='lua':
        code=open(sys.argv[3]).read() if len(sys.argv)>3 else sys.stdin.read()
        result=call('execute_luau',{'studio_id':studio(),'datamodel_type':sys.argv[2],'code':code})
    else:
        args=json.loads(sys.argv[2]) if len(sys.argv)>2 else {}
        args['studio_id']=studio();result=call(sys.argv[1],args)
    print(json.dumps(result,indent=2))
