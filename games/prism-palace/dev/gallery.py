#!/usr/bin/env python3
"""Capture actual Studio models with the existing harness RPC, never a rendered mockup."""
import json, shutil, time
from pathlib import Path
from rpc import call, studio
sid=studio();out=Path('artifacts/prism-v2/gallery');out.mkdir(parents=True,exist_ok=True)
def rpc(tool,args):return call(tool,{'studio_id':sid,**args})
def lua(model,code):return rpc('execute_luau',{'datamodel_type':model,'code':code})
def capture(name,position,target):
    result=rpc('screen_capture',{'capture_id':'ScreenCapture_20','camera_position':position,'look_at_position':target})
    for block in result.get('content',[]):
        if 'saved_path' in block:
            src=Path(block['saved_path'].replace('/workspace/', ''))
            shutil.copyfile(src,out/(name+src.suffix))
    print('CAPTURE',name,flush=True)
rpc('start_stop_play',{'is_start':False});rpc('start_stop_play',{'is_start':True})
lua('Server','local p=game.Players:GetPlayers()[1];while not p or not p:GetAttribute("ProfileReady") do task.wait(.1);p=game.Players:GetPlayers()[1] end;return true')
lua('Client','game.ReplicatedStorage.Prism.Remotes.Action:FireServer("claim");return true')
lua('Server','local p=game.Players:GetPlayers()[1];while p:GetAttribute("PlotId")==0 do task.wait(.1) end;return true')
lua('Client','game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=false;workspace.CurrentCamera.FieldOfView=50;return true')
for era,name in enumerate(['signature','gilded','platinum','royal-prism']):
    lua('Server',f'local p=game.Players:GetPlayers()[1];return game.ServerScriptService.PrismServer.StudioQA:Invoke("restore",p,{{cash=500,count=20,prestige={era},mastery={{slots=3}}}})')
    time.sleep(.8)
    capture('slots-'+name,[-82,10,-14],[-89,4,-31])
lua('Client','workspace.CurrentCamera.FieldOfView=70;return true')
capture('completed-palace',[-2,75,16],[-65,8,-73])
capture('blackjack-detail',[-28,11,-15],[-43,4,-31])
capture('peacock-fountain',[9,9,-38],[0,6,-55])
capture('penthouse-interior',[-65,24.6,-117],[-65,23,-130])
lua('Client','game.Players.LocalPlayer.PlayerGui.PrismHUD.Enabled=true;return true')
(out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
rpc('start_stop_play',{'is_start':False})
# The UI gallery is separate from the world shots so the real controls remain visible.
rpc('start_stop_play',{'is_start':True})
lua('Server','local p=game.Players:GetPlayers()[1];while not p or not p:GetAttribute("ProfileReady") do task.wait(.1);p=game.Players:GetPlayers()[1] end;return true')
lua('Client','game.ReplicatedStorage.Prism.Remotes.Action:FireServer("claim");return true')
lua('Server','local p=game.Players:GetPlayers()[1];while p:GetAttribute("PlotId")==0 do task.wait(.1) end;return game.ServerScriptService.PrismServer.StudioQA:Invoke("restore",p,{cash=500,count=20,prestige=1})')
def ui_capture(name):
    result=rpc('screen_capture',{'capture_id':'ScreenCapture_21'})
    for block in result.get('content',[]):
        if 'saved_path' in block:
            src=Path(block['saved_path'].replace('/workspace/', ''));shutil.copyfile(src,out/(name+src.suffix))
    print('CAPTURE',name,flush=True)
for attraction in ['stage','fountain','marquee','garden','bar','carpet']:
    lua('Client','game.ReplicatedStorage.Prism.Remotes.Action:FireServer("visitPlay","'+attraction+'");return true')
    time.sleep(1)
    ui_capture('activity-'+attraction)
    lua('Client','game.ReplicatedStorage.Prism.Remotes.Action:FireServer("cancel");return true')
rpc('user_mouse_input',{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':'LocalPlayer.PlayerGui.PrismHUD.Canvas.Navigation.Catalog'}]})
ui_capture('collection-late')
lua('Client','game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.MenuShade.BuildPanel.Items.CanvasPosition=Vector2.zero;return true')
ui_capture('collection-early')
lua('Client','game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.MenuShade.BuildPanel.Items.CanvasPosition=Vector2.new(0,700);return true')
ui_capture('collection-middle')
(out/'console.json').write_text(json.dumps(rpc('get_console_output',{}),indent=2))
rpc('start_stop_play',{'is_start':False})
