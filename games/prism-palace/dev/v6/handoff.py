"""Verify the published edit model, then leave a fresh playable Studio preview."""
import json,sys,shutil
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from rpc import call,studio
sid=studio();out=Path('artifacts/prism-v6')
def rpc(tool,args):
 r=call(tool,{'studio_id':sid,**args});assert not r.get('isError'),r;return r
def lua(model,code):return rpc('execute_luau',{'datamodel_type':model,'code':code})
a=lua('Edit',"local plots=workspace.PrismWorld.Plots:GetChildren();assert(#plots==4);for _,p in ipairs(plots) do assert(#p.Built:GetChildren()==0) end;for _,k in ipairs({'PrismCloudQA','PrismCloudQAKey','PrismCloudQAOffset','PrismQAReleaseDelay'}) do assert(workspace:GetAttribute(k)==nil) end;assert(game.PlaceId==79311361438051);assert(workspace:GetAttribute('PrismVersion')=='prism-5.1');assert(#game.ReplicatedStorage.PrismAssets:GetChildren()==2);return game.HttpService:JSONEncode({placeId=game.PlaceId,universeId=game.GameId,placeVersion=game.PlaceVersion,plots=#plots,templates=2,version=workspace:GetAttribute('PrismVersion')})")
rpc('start_stop_play',{'is_start':True})
b=lua('Server',"local p=game.Players:GetPlayers()[1];while not p or not p:GetAttribute('ProfileReady') do task.wait(.1);p=game.Players:GetPlayers()[1] end;assert(p:GetAttribute('Cash')==250 and p:GetAttribute('BuiltCount')==0 and p:GetAttribute('PlotId')==0);assert(p:GetAttribute('SessionOnly'));assert(p:GetAttribute('Structures')=='[]' or p:GetAttribute('Structures')=='{}');return game.HttpService:JSONEncode({cash=p:GetAttribute('Cash'),built=p:GetAttribute('BuiltCount'),plot=p:GetAttribute('PlotId'),sessionOnly=p:GetAttribute('SessionOnly')})")
c=lua('Client',"local g=game.Players.LocalPlayer.PlayerGui:WaitForChild('PrismHUD');assert(g.Enabled and g.Canvas.Visible and g.Canvas.Welcome.Visible and not g.Canvas.ActivityShade.Visible);assert(g.Canvas.Navigation.Catalog.Label.Text=='Collection' and g.Canvas.Navigation.Construction.Label.Text=='Build & decor');assert(workspace.CurrentCamera.CameraType==Enum.CameraType.Custom);return true")
lua('Client',"assert(game.Lighting.LightingStyle==Enum.LightingStyle.Realistic);local plot=workspace.PrismWorld.Plots.Plot1;assert(not plot.OwnerSign.CanCollide and not plot.OwnerSign.CanQuery);task.wait(5);return true")
for block in rpc('screen_capture',{'capture_id':'ScreenCapture_33'}).get('content',[]):
 if 'saved_path' in block:shutil.copyfile(block['saved_path'].replace('/workspace/',''),out/'handoff.jpg')
logs=rpc('get_console_output',{})
(out/'handoff.json').write_text(json.dumps({'status':'passed','studio':sid,'edit':a,'server':b,'client':c,'console':logs},indent=2))
print('Fresh playable Studio session verified; left running.')
