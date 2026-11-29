import json
from pathlib import Path
r=Path('games/prism-palace')
claim="local p=game.Players.LocalPlayer;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(1);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');return true"
p=r/'prestige.playtest.json';d=json.loads(p.read_text())
for s in d['steps']:
 if s['name']=='Claim palace':s['lua']=claim
p.write_text(json.dumps(d,indent=2)+'\n')
p=r/'ux.playtest.json';d=json.loads(p.read_text());steps=d['steps'];new=[]
for s in steps:
 if s['name']=='Open collection through Build':break
 if s['name']=='Claim through welcome button':s=dict(name='Claim fixture plot from its physical entrance',model='Client',lua=claim)
 if s['name']=='Restore completed palace only for style and prestige coverage':s['lua']="local mastery={};for _,item in ipairs(require(game.ReplicatedStorage.Prism.Config).Items) do mastery[item.id]=1 end;mastery.slots=3;return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',game.Players:GetPlayers()[1],{cash=500,count=20,prestige=0,theme=1,mastery=mastery,rounds=25})"
 new.append(s)
def lua(name,code,model='Client',timeout=8):new.append(dict(name=name,lua=code,model=model,timeout=timeout))
def click(name,path):new.append(dict(name=name,tool='user_mouse_input',arguments=dict(datamodel_type='Client',actions=[dict(action='mouseButtonClick',mouse_button='left',instance_path='LocalPlayer.PlayerGui.PrismHUD.Canvas.'+path)])))
def key(name,k):new.append(dict(name=name,tool='user_keyboard_input',arguments=dict(datamodel_type='Client',actions=[dict(action='keyPress',key_code=k)])))
lua('Move away from office to test physical access',"local p=game.Players.LocalPlayer;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1:GetAttribute('Origin')+Vector3.new(12,4.5,22)));task.wait(.7);p:SetAttribute('QAPosition',p.Character.HumanoidRootPart.Position);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('prestige');return true")
lua('Prestige remote from the casino floor is rejected',"task.wait(.3);return game.Players.LocalPlayer:GetAttribute('Prestige')==0")
click('Open physical directory','Navigation.Catalog')
lua('Collection remains a useful preview',"return game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.MenuShade.BuildPanel.Visible")
click('Mark crown play location','MenuShade.BuildPanel.Purchase')
lua('Directory marks upstairs route without starting or teleporting',"local p=game.Players.LocalPlayer;return p:GetAttribute('ActivityId')==nil and (p.Character.HumanoidRootPart.Position-p:GetAttribute('QAPosition')).Magnitude<3 and p.PlayerGui.PrismHUD.Canvas.Guidance.Visible")
click('Mark owner office','Navigation.Home')
lua('Office navigation keeps player on the floor',"local p=game.Players.LocalPlayer;return (p.Character.HumanoidRootPart.Position-p:GetAttribute('QAPosition')).Magnitude<3")
lua('Move to physical owner desk fixture',"local p=game.Players.LocalPlayer;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1:GetAttribute('Origin')+Vector3.new(-75,4.5,15)));task.wait(.7);return true")
key('Open owner desk','E')
lua('Office panel is open',"return game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.MenuShade.OfficePanel.Visible")
click('Review the next era from the office','MenuShade.OfficePanel.Legacy')
lua('Gilded preview retains Amethyst style',"local panel=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.MenuShade.PrestigePanel;return panel.Visible and panel.Confirm.Active and panel.NextFinish.PreviewWorld:FindFirstChild('slots',true):GetAttribute('HouseStyle')==3")
click('Confirm new era','MenuShade.PrestigePanel.Confirm')
lua('Prestige retains style, permanent XP and 22 stars',"local p=game.Players.LocalPlayer;return p:GetAttribute('Theme')==3 and p:GetAttribute('Prestige')==1 and p:GetAttribute('BuiltCount')==0 and p:GetAttribute('MasteryStars')==22 and game.HttpService:JSONDecode(p:GetAttribute('MasteryXP')).slots==800")
lua('Physically revisit first installation in the new era',"local p=game.Players.LocalPlayer;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.Blueprints.slots.Anchor.Position+Vector3.new(0,1.5,2)));task.wait(.7);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('buy','slots');return true")
lua('New era construction has Gilded finish and retained mastery plaque',"local m=workspace.PrismWorld.Plots.Plot1.Built:FindFirstChild('slots');return m and m:GetAttribute('HouseStyle')==3 and m:GetAttribute('LuxuryTier')==2 and m:GetAttribute('MasteryStars')==3 and m.MasteryPlaque.Sign.Text.Text=='PLAY  /  ★★★'")
click('Reopen settings for visual inspection','Navigation.Settings')
p.write_text(json.dumps(dict(name='Prism Palace v3 house styling, physical directory and office-only prestige retention',steps=new),indent=2)+'\n')
