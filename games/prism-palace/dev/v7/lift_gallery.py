import sys,json,shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
sid=studio()
def rpc(t,args):
 r=call(t,{'studio_id':sid,**args});assert not r.get('isError'),r;return r
def lua(m,s):return rpc('execute_luau',{'datamodel_type':m,'code':s})
rpc('start_stop_play',{'is_start':True})
lua('Server',"local p=game.Players:GetPlayers()[1];while not p or not p:GetAttribute('ProfileReady') do task.wait(.1);p=game.Players:GetPlayers()[1] end;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));return true")
lua('Client',"local r=game.ReplicatedStorage.Prism.Remotes.Action;repeat r:FireServer('claim');task.wait(.6) until game.Players.LocalPlayer:GetAttribute('PlotId')==1;return true")
lua('Server',"local D=require(game.ReplicatedStorage.Prism.Development);local s,d={},{};for _,v in ipairs(D.Structures) do s[v.id]=true end;for _,v in ipairs(D.Decorations) do d[v.id]=true end;return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',game.Players:GetPlayers()[1],{schema=4,count=20,hosted=12,cash=1000000,prestige=3,structures=s,decorations=d})")
lua('Client',"game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=false;task.wait(2);return true")
for b in rpc('screen_capture',{'capture_id':'ScreenCapture_62','camera_position':[-161,6,-110],'look_at_position':[-173,5,-110]}).get('content',[]):
 if 'saved_path' in b:shutil.copyfile(b['saved_path'].replace('/workspace/',''),'artifacts/prism-v7/gallery/lift-clear.jpg')
rpc('start_stop_play',{'is_start':False})
