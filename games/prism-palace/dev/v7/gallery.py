import json,sys,time,shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
sid=studio();out=Path('artifacts/prism-v7/gallery');out.mkdir(parents=True,exist_ok=True)
def rpc(t,args):
 r=call(t,{'studio_id':sid,**args});assert not r.get('isError'),r;return r
def lua(model,code):return rpc('execute_luau',{'datamodel_type':model,'code':code})
def capture(name,position=None,target=None):
 args={'capture_id':'ScreenCapture_51'}
 if position:args.update(camera_position=position,look_at_position=target)
 r=rpc('screen_capture',args)
 for b in r.get('content',[]):
  if 'saved_path' in b:shutil.copyfile(b['saved_path'].replace('/workspace/',''),out/(name+Path(b['saved_path']).suffix))
 print(name,flush=True)
rpc('start_stop_play',{'is_start':True})
lua('Client',"local p=game.Players.LocalPlayer;while not p:GetAttribute('ProfileReady') or not p.Character do task.wait(.1) end;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(.8);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');return true")
lua('Server',"local p=game.Players:GetPlayers()[1];p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));return true")
lua('Client',"local p=game.Players.LocalPlayer;local deadline=os.clock()+12;repeat game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');task.wait(.7) until p:GetAttribute('PlotId')==1 or os.clock()>deadline;assert(p:GetAttribute('PlotId')==1);return true")
lua('Client',"game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=false;return true")
capture('empty-plot',[0,75,-20],[-110,0,-110])
for era in [3]:
 lua('Server',f"local D=require(game.ReplicatedStorage.Prism.Development);local s,d={{}},{{}};for _,v in ipairs(D.Structures) do s[v.id]=true end;for _,v in ipairs(D.Decorations) do d[v.id]=true end;return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',game.Players:GetPlayers()[1],{{schema=4,count=20,hosted=12,cash=1000000,prestige={era},structures=s,decorations=d}})")
 capture('palace-era-'+str(era+1),[15,58,-8],[-110,40,-110])
# Plot1 transform local x/y/z -> world(-110+z, y, -110-x).
def local(v):x,y,z=v;return [-110+z,y,-110-x]
for name,pos,target in [('atrium',(0,10,28),(0,13,-24)),('floor2',(-47,27,18),(-49,24,-25)),('floor3',(5,51,14),(17,49,-47)),('floor4',(5,72,15),(-16,69,-45)),('roof',(0,115,30),(0,85,-53)),('stairs3',(39,28,-29),(52,35,5)),('lift',(0,7,-53),(0,7,-64)),('arcade',(-18,8,23),(-30,4,8))]:capture(name,local(pos),local(target))
capture('district',[0,180,325],[0,30,-15]);capture('skyline',[0,85,260],[0,100,490])
lua('Client',"game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=true;workspace.CurrentCamera.CameraType=Enum.CameraType.Custom;return true")
rpc('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':'LocalPlayer.PlayerGui.PrismHUD.Canvas.Navigation.Construction'}]});capture('construction-directory')
rpc('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':'LocalPlayer.PlayerGui.PrismHUD.Canvas.MenuShade.DevelopmentPanel.Floor4'}]});capture('furnishing-directory')
(out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))


rpc('start_stop_play',{'is_start':False})
