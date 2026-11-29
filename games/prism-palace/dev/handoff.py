#!/usr/bin/env python3
import json
from pathlib import Path
from rpc import call,studio
sid=studio();out=Path('artifacts/prism-v2')
def rpc(t,a):
 r=call(t,{'studio_id':sid,**a});assert not r.get('isError'),r;return r
def lua(m,c):return rpc('execute_luau',{'datamodel_type':m,'code':c})
a=lua('Edit','local plots=workspace.PrismWorld.Plots:GetChildren();assert(#plots==4);for _,p in ipairs(plots) do assert(#p.Built:GetChildren()==0) end;for _,k in ipairs({"PrismCloudQA","PrismCloudQAKey","PrismCloudQAOffset","PrismQAReleaseDelay"}) do assert(workspace:GetAttribute(k)==nil) end;return game:GetService("HttpService"):JSONEncode({placeId=game.PlaceId,universeId=game.GameId,plots=#plots,maxPlayers=game.Players.MaxPlayers,version=workspace:GetAttribute("PrismVersion")})')
rpc('start_stop_play',{'is_start':True})
b=lua('Server','local p=game.Players:GetPlayers()[1];while not p or not p:GetAttribute("ProfileReady") do task.wait(.1);p=game.Players:GetPlayers()[1] end;assert(p:GetAttribute("Cash")==60);assert(p:GetAttribute("BuiltCount")==0);assert(p:GetAttribute("PlotId")==0);return game:GetService("HttpService"):JSONEncode({cash=p:GetAttribute("Cash"),built=p:GetAttribute("BuiltCount"),plot=p:GetAttribute("PlotId"),sessionOnly=p:GetAttribute("SessionOnly")})')
c=lua('Client','local g=game.Players.LocalPlayer.PlayerGui:WaitForChild("PrismHUD");assert(g.Enabled);assert(g.Canvas.Visible);assert(not g.Canvas.ActivityShade.Visible);return true')
rpc('screen_capture',{'capture_id':'ScreenCapture_20'})
logs=rpc('get_console_output',{})
(out/'handoff.json').write_text(json.dumps({'status':'passed','studio':sid,'edit':a,'server':b,'client':c,'console':logs},indent=2))
print('Fresh playable Studio session verified; left running.')
