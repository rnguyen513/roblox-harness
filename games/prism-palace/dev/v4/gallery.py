"""Capture real Studio v4 geometry and activity controls using harness RPC."""
import json,sys,time,shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
sid=studio();out=Path('artifacts/prism-v4/gallery');out.mkdir(parents=True,exist_ok=True)
def rpc(tool,args):return call(tool,{'studio_id':sid,**args})
def lua(model,code):return rpc('execute_luau',{'datamodel_type':model,'code':code})
def capture(name,position=None,target=None):
    args={'capture_id':'ScreenCapture_33'}
    if position:args.update(camera_position=position,look_at_position=target)
    result=rpc('screen_capture',args)
    for block in result.get('content',[]):
        if 'saved_path' in block:
            src=Path(block['saved_path'].replace('/workspace/',''));shutil.copyfile(src,out/(name+src.suffix))
    print('CAPTURE',name,flush=True)
rpc('start_stop_play',{'is_start':False});rpc('start_stop_play',{'is_start':True})
lua('Client',"local p=game.Players.LocalPlayer;while not p:GetAttribute('ProfileReady') or not p.Character do task.wait(.1) end;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(1);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');return true")
lua('Server',"local p=game.Players:GetPlayers()[1];while p:GetAttribute('PlotId')~=1 do task.wait(.1) end;return true")
lua('Client',"game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=false;workspace.CurrentCamera.FieldOfView=65;return true")
for era,name in enumerate(['signature','gilded','platinum','royal-prism']):
    lua('Server',f"return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',game.Players:GetPlayers()[1],{{cash=1000000,count=20,prestige={era},mastery={{slots=3}}}})")
    time.sleep(.6)
    capture('arcade-'+name,[-131,8,-86],[-138,4,-100])
for name,pos,target in [
 ('grand-atrium',[-98,9,-86],[-110,14,-135]),
 ('upper-gallery',[-102,26,-147],[-150,23,-158]),
 ('owner-office',[-175,10,-104],[-189,5,-91]),
 ('vault',[-185,9,-115],[-185,5,-134]),
 ('citrus-bar',[-47,8,-110],[-35,5,-129]),
 ('starlight-stage',[-46,8,-144],[-34,5,-162]),
 ('card-salon',[-92,9,-85],[-81,4,-105]),
 ('entrance',[-153,29,-13],[-110,18,-82]),
 ('floor-plan',[-269,183,-11],[-110,7,-125]),
 ('district',[173,116,18],[0,10,-80]),
 ('window-view',[-185,10,-145],[-208,10,-145]),
 ('arrival-color',[0,9,23],[-100,18,-100]),
 ('garden-lounge',[-86,8,42],[-135,6,17]),
 ('pavilion',[-119,6,36],[-147,5,17]),
 ('south-horizon',[5,35,205],[5,33,354]),
]:capture(name,pos,target)
lua('Client',"local p=game.Players.LocalPlayer;p.PlayerGui.PrismHUD.Enabled=true;workspace.CurrentCamera.CameraType=Enum.CameraType.Custom;return true")
if '--models-only' in sys.argv:
    (out/'models-console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
    rpc('start_stop_play',{'is_start':False})
    raise SystemExit(0)
for id in ['slots','velvet','blackjack','roulette','carpet','poker','craps','bar','baccarat','columns','stage']:
    lua('Server',"local p=game.Players:GetPlayers()[1];local anchor=workspace.PrismWorld.Plots.Plot1.Built."+id+".Interaction;p.Character:PivotTo(CFrame.new(anchor.Position+Vector3.new(0,2.5,0)));return true")
    time.sleep(.8)
    lua('Client',"game.ReplicatedStorage.Prism.Remotes.Action:FireServer('play','"+id+"');return true")
    time.sleep(1.1)
    result=lua('Client',"local p=game.Players.LocalPlayer;return p:GetAttribute('ActivityId')=='"+id+"' and p.PlayerGui.PrismHUD.Canvas.ActivityShade.Visible")
    assert result['content'][0]['text'].lower()=='true',(id,result)
    capture('activity-'+id)
    lua('Client',"game.ReplicatedStorage.Prism.Remotes.Action:FireServer('cancel');return true")
(out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
rpc('start_stop_play',{'is_start':False})
