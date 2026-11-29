import json
from pathlib import Path
root=Path(__file__).resolve().parents[1];steps=[]
def lua(name,code,model='Client',timeout=8):steps.append({'name':name,'model':model,'timeout':timeout,'lua':code})
def click(name,path):steps.append({'name':name,'tool':'user_mouse_input','arguments':{'datamodel_type':'Client','actions':[{'action':'mouseButtonClick','mouse_button':'left','instance_path':'LocalPlayer.PlayerGui.PrismHUD.Canvas.'+path}]}})
steps.append({'name':'Start remaining activity-family input checks','tool':'start_stop_play','arguments':{'is_start':True}})
lua('HUD ready','return game.Players.LocalPlayer:GetAttribute("ProfileReady")==true and game.Players.LocalPlayer.PlayerGui:FindFirstChild("PrismHUD")~=nil',timeout=20)
click('Claim a palace','Welcome.Claim')
lua('Plot claimed','return game.Players:GetPlayers()[1]:GetAttribute("PlotId")==1','Server')
lua('Build all attractions for interaction coverage','return game.ServerScriptService.PrismServer.StudioQA:Invoke("restore",game.Players:GetPlayers()[1],{cash=500,count=20})','Server')
lua('Listen for activity acknowledgements','game.ReplicatedStorage.Prism.Remotes.Activity.OnClientEvent:Connect(function(event,data) if event=="start" then _G.FamilyState=data;_G.FamilyState.index=1;_G.FamilyResult=nil elseif event=="step" then _G.FamilyState.index=data.index elseif event=="result" then _G.FamilyResult=data end end);return true')
lua('Observe actual illuminated garden buttons','''_G.SeenFlowers={};local previous=0;local connection
connection=game:GetService("RunService").RenderStepped:Connect(function()
 local p=game.Players.LocalPlayer;if p:GetAttribute("ActivityId")~="garden" then return end
 local stage=p.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage;local lit=0
 for i=1,4 do local b=stage:FindFirstChild("Choice"..i);if b and b.BackgroundColor3==Color3.fromRGB(244,242,232) then lit=i end end
 if lit~=previous then if lit>0 then table.insert(_G.SeenFlowers,lit) end;previous=lit end
 if #_G.SeenFlowers==5 then connection:Disconnect() end
end);game.ReplicatedStorage.Prism.Remotes.Action:FireServer("visitPlay","garden");return true''')
lua('Watch the full five-flower sequence','local panel=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel;return #_G.SeenFlowers==5 and panel.Status.Text:find("YOUR TURN",1,true)~=nil',timeout=15)
for i in range(1,6):
 lua(f'Choose remembered flower {i}',f'''local stage=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage
for _,b in ipairs(stage:GetChildren()) do if b.Name=="QAMemoryChoice" then b.Name=b:GetAttribute("QAOriginalName") end end
local b=stage:FindFirstChild("Choice".._G.SeenFlowers[{i}]);b:SetAttribute("QAOriginalName",b.Name);b.Name="QAMemoryChoice";return true''')
 click(f'Click flower {i}','ActivityShade.ActivityPanel.Table.Stage.QAMemoryChoice')
 if i<5:lua(f'Flower {i} acknowledged',f'return _G.FamilyState.index=={i+1}')
lua('Real remembered flower clicks earn perfect mastery','return _G.FamilyResult and _G.FamilyResult.id=="garden" and _G.FamilyResult.score==100 and _G.FamilyResult.stars==3')
click('Return from the garden game','ActivityShade.ActivityPanel.Return')
for id in ['craps','baccarat']:
 lua('Visit and play '+id,'task.wait(1.1);game.ReplicatedStorage.Prism.Remotes.Action:FireServer("visitPlay","'+id+'");return true')
 lua(id+' activity is visible','return _G.FamilyState and _G.FamilyState.id=="'+id+'" and game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.Visible')
 for i in range(1,4):
  calc='local answer=0;for _,die in ipairs({stage.Die1,stage.Die2}) do for _,v in ipairs(die:GetChildren()) do if v.Name=="Pip" then answer+=1 end end end' if id=='craps' else 'local answer=(9-(tonumber(stage.Card1.Corner.Text)+tonumber(stage.Card2.Corner.Text))%10)%10'
  lua(f'Read displayed {id} round {i}',f'if _G.FamilyState.index~={i} then return false end;local stage=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage;'+calc+';for _,b in ipairs(stage:GetChildren()) do if b:IsA("TextButton") and tonumber(b.Text)==answer then b.Name="QAChoice";return true end end;return false')
  click(f'Click displayed answer in {id} round {i}','ActivityShade.ActivityPanel.Table.Stage.QAChoice')
  if i<3:lua(f'{id} round {i} acknowledged',f'return _G.FamilyState.index=={i+1}')
 lua(id+' physical UI clicks earn perfect result','return _G.FamilyResult and _G.FamilyResult.id=="'+id+'" and _G.FamilyResult.stars==3 and _G.FamilyResult.score==100')
 click('Return from '+id,'ActivityShade.ActivityPanel.Return')
for id,node in [('stage','Piano'),('fountain','FountainBasin'),('marquee','MarqueeLights')]:
 lua('Visit themed '+id,'task.wait(1.1);game.ReplicatedStorage.Prism.Remotes.Action:FireServer("visitPlay","'+id+'");return true')
 lua(id+' has its own interactive visual','local s=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage;return _G.FamilyState.id=="'+id+'" and s:FindFirstChild("'+node+'")~=nil and s:FindFirstChild("Reel1")==nil')
 click('Leave '+id,'ActivityShade.ActivityPanel.Close')
lua('All three added input families retained their mastery','local p=game.Players:GetPlayers()[1];return p:GetAttribute("RoundsPlayed")==3 and p:GetAttribute("MasteryStars")==9','Server')
(root/'families.playtest.json').write_text(json.dumps({'name':'Prism Palace visible memory, dice and baccarat inputs plus themed stages','steps':steps},indent=2)+'\n')
