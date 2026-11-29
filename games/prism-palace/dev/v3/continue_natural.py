"""Continue the already-earned Studio session after the documented navigation repair."""
import json,sys,time,datetime
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
r=Path('games/prism-palace');out=Path('artifacts/prism-v3/natural-continued');out.mkdir(parents=True,exist_ok=True);sid=studio()
def rpc(tool,args):
 result=call(tool,{'studio_id':sid,**args})
 if result.get('isError'):raise RuntimeError(result)
 return result
code=(r/'dev/v3/natural.client.luau').read_text()
start=datetime.datetime.fromisoformat('2026-10-05T17:55:20.012+00:00').timestamp()
code=code.replace('local started=os.clock();local reports={};',f"local started=os.clock()-(workspace:GetServerTimeNow()-{start});local reports=Http:JSONDecode(p:GetAttribute('QANaturalReport'));local resumedCount=p:GetAttribute('BuiltCount');")
a=code.index('  -- Walk from the central arrival plaza');b=code.index('  plot=workspace.PrismWorld.Plots',a);code=code[:a]+code[b:]
code=code.replace('  for _,item in ipairs(C.Items) do','  for _,item in ipairs(C.Items) do\n   if item.index>resumedCount then',1)
code=code.replace("  while p:GetAttribute('RoundsPlayed')<25", "  end\n  while p:GetAttribute('RoundsPlayed')<25",1)
# The ongoing session has the original cached game module; this test reads its original solitaire values.
code=code.replace('G.CanStack(choice,r.top)', '(choice.rank==r.top.rank-1 and G.Red(choice.suit)~=G.Red(r.top.suit))')
(out/'continuation.luau').write_text(code)
rpc('execute_luau',dict(datamodel_type='Client',code=code))
last=13
while True:
 result=rpc('execute_luau',dict(datamodel_type='Client',code="local p=game.Players.LocalPlayer;return game.HttpService:JSONEncode({state=p:GetAttribute('QANatural'),count=p:GetAttribute('QANaturalCount'),report=p:GetAttribute('QANaturalReport'),seconds=p:GetAttribute('QANaturalSeconds'),cash=p:GetAttribute('Cash'),prestige=p:GetAttribute('Prestige'),rounds=p:GetAttribute('RoundsPlayed'),mastery=p:GetAttribute('MasteryStars')})"))
 data=json.loads(result['content'][0]['text']);(out/'progress.json').write_text(json.dumps(data,indent=2)+'\n')
 if data['count']>last:print('PASS Naturally earned attraction',data['count'],flush=True);last=data['count']
 if data['state']!='running':
  report=dict(status='passed' if data['state']=='passed' else 'failed',data=data,intervention='One walking detour and circulation-graph correction after an atrium column blocked the original route. Cash and buildings remained earned; no funding, restore fixture or avatar teleport was used. Time includes the repair pause and its normal online passive income.',first_segment='artifacts/prism-v3/natural-first/result.json')
  (out/'result.json').write_text(json.dumps(report,indent=2)+'\n')
  (out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2)+'\n')
  rpc('screen_capture',{'capture_id':'ScreenCapture_35'})
  if report['status']!='passed':raise SystemExit(data['state'])
  print('PASS Earned full collection and first prestige',json.dumps(data),flush=True)
  rpc('start_stop_play',{'is_start':False});break
 time.sleep(10)
