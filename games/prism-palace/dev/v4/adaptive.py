"""Resize the real Studio client, inspect bounds and click the modern menus.
Desktop window coverage only; not a claim of mobile/touch validation.
"""
import json,subprocess,sys,time
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
out=Path('artifacts/prism-v4/adaptive-final');out.mkdir(parents=True,exist_ok=True)
sid=studio();checks=[]
def rpc(name,args):
 r=call(name,{'studio_id':sid,**args});assert not r.get('isError'),r;return r
def lua(code):return rpc('execute_luau',{'datamodel_type':'Client','code':code})
def click(path):
 return rpc('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':'LocalPlayer.PlayerGui.PrismHUD.Canvas.'+path}]})
def native(*args):
 return subprocess.check_output(['docker','compose','exec','-T','studio','xdotool',*map(str,args)],text=True).strip()
wid=native('search','--name','Prism.*Palace.*Roblox Studio$').splitlines()[-1]
def bounds(label,paths):
 code="local c=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas;local v=workspace.CurrentCamera.ViewportSize;local result={viewport={v.X,v.Y},scale=c.UIScale.Scale,objects={}};"
 for path in paths:
  code+=f"do local o=c.{path};assert(o.Visible,'hidden {path}');local inset=game.GuiService:GetGuiInset();local p,s=o.AbsolutePosition+inset,o.AbsoluteSize;assert(p.X>=-1 and p.Y>=-1 and p.X+s.X<=v.X+1 and p.Y+s.Y<=v.Y+1,'Out of bounds: {path} '..tostring(p)..' '..tostring(s)..' / '..tostring(v));result.objects['{path}']={{x=p.X,y=p.Y,w=s.X,h=s.Y}} end;"
 code+="return game.HttpService:JSONEncode(result)"
 result=json.loads(lua(code)['content'][0]['text']);checks.append({'name':label,'status':'passed',**result});print('PASS',label,result['viewport'],flush=True)
def screenshot(name):
 subprocess.run(['docker','compose','exec','-T','studio','python','scripts/screenshot.py',str(out/(name+'.png'))],check=True,stdout=subprocess.DEVNULL)
try:
 rpc('start_stop_play',{'is_start':False});rpc('start_stop_play',{'is_start':True})
 lua("local p=game.Players.LocalPlayer;while not p:GetAttribute('ProfileReady') or not p.PlayerGui:FindFirstChild('PrismHUD') do task.wait(.1) end;return true")
 for width,height,label in [(1280,890,'standard'),(1080,760,'compact'),(1500,890,'wide')]:
  native('windowsize',wid,width,height);native('windowmove',wid,40,30);time.sleep(1)
  bounds(label+' HUD',['Wallet','Objective','Navigation','BrandPill','Welcome'])
  click('Navigation.Catalog');bounds(label+' collection',['MenuShade.BuildPanel','MenuShade.BuildPanel.Search','MenuShade.BuildPanel.Preview','MenuShade.BuildPanel.Close']);screenshot(label+'-collection');click('MenuShade.BuildPanel.Close')
  click('Navigation.Goals');bounds(label+' milestones',['MenuShade.GoalsPanel','MenuShade.GoalsPanel.Close']);click('MenuShade.GoalsPanel.Close')
  click('Navigation.Settings');bounds(label+' settings',['MenuShade.SettingsPanel','MenuShade.SettingsPanel.Close']);click('MenuShade.SettingsPanel.Close')
 checks.append({'name':'Different native viewport sizes were actually exercised','status':'passed'})
 assert len({tuple(c['viewport']) for c in checks if 'viewport' in c})==3
 (out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
 (out/'result.json').write_text(json.dumps({'status':'passed','steps':checks,'scope':'Native desktop window resizing and real pointer menu interactions; no touch/controller claim'},indent=2))
finally:
 native('windowsize',wid,1280,890);native('windowmove',wid,156,30)
 rpc('start_stop_play',{'is_start':False})
