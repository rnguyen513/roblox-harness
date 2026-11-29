"""Verify actual Game load/shutdown/rejoin lifecycle against an isolated cloud store."""
import json
from pathlib import Path
import time
import uuid
from rpc import call, studio

root=Path(__file__).resolve().parents[3]
output=root/'artifacts/epic-boss-battle-v1/cloud-session-lifecycle.json'
sid=studio()
run='life_'+uuid.uuid4().hex[:12]
report={'run':run,'namespace':'EpicBossBattle_SessionQA_v1','checks':[],'passed':False}

def record(name,value=True):
    report['checks'].append({'name':name,'result':value})
    output.write_text(json.dumps(report,indent=2)+'\n')
    print(name,flush=True)

def rpc(tool,**args):
    return call(tool,dict(studio_id=sid,**args))

def lua(model,code):
    result=rpc('execute_luau',datamodel_type=model,code=code)
    value=result['content'][0]['text']
    try:return json.loads(value)
    except json.JSONDecodeError:return value

ready="""
local qa=game.ServerScriptService.EpicBossBattleServer:WaitForChild('StudioQA',15)
local deadline=os.clock()+20;local p
repeat p=game.Players:GetPlayers()[1];if p and p:GetAttribute('ProfileReady') then break end;task.wait(.2) until os.clock()>deadline
assert(p and p:GetAttribute('ProfileReady'),'profile did not load');
"""
key=None
try:
    rpc('start_stop_play',is_start=False)
    lua('Edit',f"workspace:SetAttribute('FoundryCloudQA','{run}');workspace:SetAttribute('FoundryCloudQAFrozen',true);return true")
    rpc('start_stop_play',is_start=True)
    first=lua('Server',ready+"""
assert(p:GetAttribute('SessionOnly')==false,'test must use real cloud profiles')
qa:Invoke('fixture',p,{credits=24681,ore=379,machines={command=true},materials={alloy=47,munitions=19,cells=7},upgrades={weapons=6,armor=4,production=3},processing={rifle=2.75,smelter=.35},productionEnabled={rifle=false,heavy=false,tank=false,drone=false,mech=false,rail=false},bestBoss=17,bossKills=13,damage=83001,tutorialSeen=true,settings={sound=false,reducedMotion=true}})
return game.HttpService:JSONEncode({profile=qa:Invoke('freezeProfile',p),userId=p.UserId})
""")
    key=f"session_{run}_{first['userId']}"
    report['key']=key;report['expected']=first['profile']
    record('Initial game session used real isolated cloud profile')
    rpc('start_stop_play',is_start=False)
    record('Normal Studio shutdown invoked Game BindToClose save')
    # With no server running, credits, ore and manufacturing must not advance.
    time.sleep(30)
    record('Thirty seconds offline')
    rpc('start_stop_play',is_start=True)
    second=lua('Server',ready+"""
assert(p:GetAttribute('SessionOnly')==false)
local d=qa:Invoke('freezeProfile',p)
return game.HttpService:JSONEncode({profile=d,built=#workspace.Battlefield.Factories.Factory1.Built:GetChildren(),plot=p:GetAttribute('Plot')})
""")
    report['restored']=second
    for field in ('credits','ore','materials','machines','upgrades','processing','productionEnabled','bestBoss','bossKills','damage','tutorialSeen','settings'):
        assert first['profile'][field]==second['profile'][field],f'{field} changed after shutdown/rejoin'
        record('Restored '+field+' exactly')
    assert second['built']==9 and second['plot']==1
    record('All nine physical machines reconstructed on rejoin')
    report['passed']=True
finally:
    rpc('start_stop_play',is_start=False)
    lua('Edit',"workspace:SetAttribute('FoundryCloudQA',nil);workspace:SetAttribute('FoundryCloudQAFrozen',nil);return true")
    if key:
        rpc('start_stop_play',is_start=True)
        cleaned=lua('Server',ready+f"assert(p:GetAttribute('SessionOnly')==true);game.DataStoreService:GetDataStore('EpicBossBattle_SessionQA_v1'):RemoveAsync('{key}');return true")
        report['cleaned']=cleaned is True
        rpc('start_stop_play',is_start=False)
    record('QA cloud key and Studio flags cleared; normal preview stays session-only' if key else 'QA flags cleared after aborted start')
print(json.dumps({'passed':report['passed'],'cleaned':report.get('cleaned'),'checks':len(report['checks'])}),flush=True)
