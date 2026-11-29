import json,sys,shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
sid=studio();out=Path('artifacts/prism-v8/gallery');out.mkdir(parents=True,exist_ok=True)
def rpc(t,args):
 r=call(t,{'studio_id':sid,**args});assert not r.get('isError'),r;return r
def lua(m,s):return rpc('execute_luau',{'datamodel_type':m,'code':s})
def click(path):return rpc('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':path}]})
def capture(name,**kwargs):
 for b in rpc('screen_capture',{'capture_id':'ScreenCapture_75',**kwargs}).get('content',[]):
  if 'saved_path' in b:shutil.copyfile(b['saved_path'].replace('/workspace/',''),out/(name+'.jpg'))
rpc('start_stop_play',{'is_start':True})
lua('Client',"repeat task.wait(.1) until game.Players.LocalPlayer:GetAttribute('TourStep')==1;task.wait(3);return true")
for i in range(1,5):
 if i>1:click('LocalPlayer.PlayerGui.PrismTutorial.Canvas.Story.Next');lua('Client','task.wait(2.2);return true')
 capture('tour-'+str(i));print('tour',i,flush=True)
click('LocalPlayer.PlayerGui.PrismTutorial.Canvas.Story.Next')
lua('Server',"local p=game.Players:GetPlayers()[1];p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));return true")
lua('Client',"local p=game.Players.LocalPlayer;repeat game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');task.wait(.7) until p:GetAttribute('PlotId')==1;return true")
lua('Server',"local D=require(game.ReplicatedStorage.Prism.Development);local s,d={},{};for _,v in ipairs(D.Structures) do s[v.id]=true end;for _,v in ipairs(D.Decorations) do d[v.id]=true end;return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',game.Players:GetPlayers()[1],{schema=4,count=20,hosted=12,tutorialSeen=true,prestige=3,structures=s,decorations=d})")
for id in ['blackjack','roulette','poker','craps','baccarat']:
 lua('Client',"local L=require(game.ReplicatedStorage.Prism.Layout);local item=require(game.ReplicatedStorage.Prism.Config).ById['"+id+"'];local plot=workspace.PrismWorld.Plots.Plot1;game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=false;workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.CFrame=CFrame.lookAt(L.World(plot,Vector3.new(item.x+10,L.FloorAt(item)+8,item.z+10)),L.World(plot,Vector3.new(item.x,L.FloorAt(item)+3,item.z-1)));task.wait(3);return true")
 r=lua('Client',"local L=require(game.ReplicatedStorage.Prism.Layout);local i=require(game.ReplicatedStorage.Prism.Config).ById['"+id+"'];local p=workspace.PrismWorld.Plots.Plot1;local a=L.World(p,Vector3.new(i.x+10,L.FloorAt(i)+8,i.z+10));local b=L.World(p,Vector3.new(i.x,L.FloorAt(i)+3,i.z-1));return game.HttpService:JSONEncode({a={a.X,a.Y,a.Z},b={b.X,b.Y,b.Z}})")
 v=json.loads(r['content'][0]['text']);capture('dealer-'+id,camera_position=v['a'],look_at_position=v['b']);print('dealer',id,flush=True)
(out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
rpc('start_stop_play',{'is_start':False})
