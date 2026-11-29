import sys;from mobile_qa import *
k={'origin':(267,271),'scale':882/801};checks=[]
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Briefing.EnterFoundry',**k)
assert lua('return game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Chat)');checks.append('Chat restored after briefing')
fixture();lua("game.ReplicatedStorage.EpicBossBattle.Network.Action:FireServer('openCommand')");time.sleep(.4);tab('Units',**k);screen('notched-units')
assert lua('local s='+base+';local r=s.Cards.rifle;return s.Visible and s.AbsoluteSize.X==game.Players.LocalPlayer.PlayerGui.BattleHUD.AbsoluteSize.X and r.Level5.Visible and not r.Level6.Visible and r.MaxRobux.AbsolutePosition.X+r.MaxRobux.AbsoluteSize.X<s.AbsoluteSize.X and not game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Chat)')
click(base+'.Close',**k);assert lua('return game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Chat)');checks.append('Notched safe area and chat restore after command close')
# Mount using the Studio-only hook, then use the actual touch control.
assert lua("local p=game.Players:GetPlayers()[1];local f=workspace.Battlefield.Factories.Factory1;p.Character:PivotTo(f.GatlingTurret.Controls.CFrame+Vector3.new(0,2,0));return game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('gatlingMount',p)",'Server')
time.sleep(.5);assert lua('local l=game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout;return l.GatlingControl.Visible and not l.FireSupport.Visible and l.GatlingControl.Fire.AbsoluteSize.Y>=44')
screen('notched-gatling');path='game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.GatlingControl.Fire'
pos=lua('local b='+path+';local i=game:GetService("GuiService"):GetGuiInset();return {x=b.AbsolutePosition.X+b.AbsoluteSize.X/2+i.X,y=b.AbsolutePosition.Y+b.AbsoluteSize.Y/2+i.Y}')
oscmd('mousemove',round(267+pos['x']*k['scale']),round(271+pos['y']*k['scale']),'mousedown',1);time.sleep(1.2);heat=lua('return workspace.Battlefield.Factories.Factory1.GatlingTurret:GetAttribute("Heat")','Server');oscmd('mouseup',1);assert heat>0
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.GatlingControl.Leave',**k);assert lua('return game.Players.LocalPlayer:GetAttribute("ManningGatling")==nil');checks.append('Touch gatling fires and exits without support buttons underneath')
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.MobileGuide',**k);screen('notched-guide');assert lua('local l=game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout;return l.GuidePanel.Visible and not l.BossPanel.Visible and not l.Resources.Visible');click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.GuidePanel.Close',**k)
checks.append('Compact guide hides combat HUD while open')
(out/'notched-tests.json').write_text(json.dumps({'passed':True,'checks':checks},indent=2));print(checks)
