"""Capture final UI and a real completed challenge result in Studio."""
import json,sys,time,shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
sid=studio();out=Path('artifacts/prism-v4/gallery');out.mkdir(parents=True,exist_ok=True)
def rpc(t,a):
 r=call(t,{'studio_id':sid,**a});assert not r.get('isError'),r;return r
def lua(m,c):return rpc('execute_luau',{'datamodel_type':m,'code':c})
def click(path):return rpc('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':'LocalPlayer.PlayerGui.PrismHUD.Canvas.'+path}]})
def capture(name,pos=None,target=None):
 args={'capture_id':'ScreenCapture_33'}
 if pos:args.update(camera_position=pos,look_at_position=target)
 for b in rpc('screen_capture',args).get('content',[]):
  if 'saved_path' in b:
   src=Path(b['saved_path'].replace('/workspace/',''));shutil.copyfile(src,out/(name+src.suffix))
 print('CAPTURE',name,flush=True)
try:
 rpc('start_stop_play',{'is_start':True})
 lua('Client',"local p=game.Players.LocalPlayer;while not p:GetAttribute('ProfileReady') or not p.Character do task.wait(.1) end;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(1);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');return true")
 lua('Server',"local p=game.Players:GetPlayers()[1];while p:GetAttribute('PlotId')~=1 do task.wait(.1) end;return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',p,{count=8,cash=8900,prestige=1,mastery={slots=1},xp={slots=100}})")
 time.sleep(1)
 click('Navigation.Catalog');capture('modern-collection');click('MenuShade.BuildPanel.Close')
 click('Navigation.Goals');capture('modern-milestones');click('MenuShade.GoalsPanel.Close')
 lua('Server',"local p=game.Players:GetPlayers()[1];p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.Built.slots.Interaction.Position+Vector3.new(0,2.5,0)));return true")
 time.sleep(1);capture('physical-interaction',[-127,9,-84],[-138,4,-103])
 lua('Client',"""
 local p=game.Players.LocalPlayer;local R=game.ReplicatedStorage.Prism.Remotes;local G=require(game.ReplicatedStorage.Prism.Activities);local state;local result
 local con=R.Activity.OnClientEvent:Connect(function(event,data) if event=='start' then state=data;state.index=1 elseif event=='step' then state.index=data.index;state.startAt=data.startAt elseif event=='result' then result=data end end)
 R.Action:FireServer('play','slots');local limit=os.clock()+8;while not state and os.clock()<limit do task.wait(.1) end;assert(state)
 for i,r in ipairs(state.challenge.rounds) do
  limit=os.clock()+12;while (state.index~=i or workspace:GetServerTimeNow()<state.startAt+G.ReadyDelay(r)+.1) and os.clock()<limit do task.wait(.02) end;assert(state.index==i)
  local choice;local ports={{'N','E'},{'E','S'},{'S','W'},{'W','N'}}
  for j,v in ipairs(r.options) do if ports[v][1]==r.ports[1] and ports[v][2]==r.ports[2] then choice=j end end;assert(choice)
  R.Action:FireServer('answer',{token=state.token,index=i,choice=choice,at=workspace:GetServerTimeNow()});task.wait(.35)
 end
 limit=os.clock()+8;while not result and os.clock()<limit do task.wait(.1) end;con:Disconnect();assert(result and result.score==100);task.wait(.6);return true
 """)
 capture('modern-result');lua('Client',"game.ReplicatedStorage.Prism.Remotes.Action:FireServer('cancel');return true")
 click('Navigation.Home');capture('single-direct-guide',[-123,11,-80],[-169,5,-99])
 (out/'ui-console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
finally:rpc('start_stop_play',{'is_start':False})
