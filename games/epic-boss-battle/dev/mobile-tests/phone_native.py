import sys;from mobile_qa import *
k={'origin':(307,274),'scale':803/666};checks=[]
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Briefing.EnterFoundry',**k)
fixture();lua("game.ReplicatedStorage.EpicBossBattle.Network.Action:FireServer('openCommand')");time.sleep(.5)
tab('Units',**k);screen('phone-units')
assert lua('local s='+base+';local r=s.Cards.rifle;return s.Visible and r.Level3.Active and not r.Level6.Visible and r.Level1.AbsoluteSize.X>=44 and r.MaxRobux.AbsoluteSize.Y>=44 and not game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Chat)')
# Scroll row just enough to expose the purchase strip in short landscape height.
lua('local c='+base+'.Cards;c.CanvasPosition=Vector2.new(0,10)')
click(base+'.Cards.rifle.Level3',**k)
assert lua("return game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('snapshot',game.Players:GetPlayers()[1]).unitLevels.rifle",'Server')==3
checks.append('Phone native touch next-level purchase, 44px level targets, five-column paging')
click(base+'.LevelPages.Next',**k);assert lua('return '+base+'.Cards.rifle.Level1:GetAttribute("Level")==6');click(base+'.LevelPages.Previous',**k)
click(base+'.Cards.rifle.MaxRobux',**k);assert lua("return game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('snapshot',game.Players:GetPlayers()[1]).unitLevels.rifle",'Server')==40
checks.append('Native FREE MAX reaches cap; next page starts at six')
for name in ['Machines','Engineering','Weapons','Support','Shop','Daily','Achievements','Prestige','Rankings']:
 tab(name,**k);assert lua('return #'+base+'.Cards:GetChildren()>1')
 if name in ['Weapons','Prestige']:screen('phone-'+name.lower())
checks.append('All ten command tabs reachable via scrolling side navigation')
click(base+'.Close',**k)
# Equip and move into range while preserving a session-only fixture.
lua("local p=game.Players:GetPlayers()[1];p.Character:PivotTo(CFrame.new(0,5,65));p.Character.HumanoidRootPart.Anchored=true;local t=p.Backpack:FindFirstChildOfClass('Tool');if t then p.Character.Humanoid:EquipTool(t) end",'Server')
time.sleep(.5)
print(lua('local g=game.Players.LocalPlayer.PlayerGui;local l=g.BattleHUD.Layout;return {fire=tostring(l.TouchFire.AbsolutePosition),fireSize=tostring(l.TouchFire.AbsoluteSize),jump=tostring(g.TouchGui.TouchControlFrame.JumpButton.AbsolutePosition),jumpSize=tostring(g.TouchGui.TouchControlFrame.JumpButton.AbsoluteSize),fireVisible=l.TouchFire.Visible}'))
screen('phone-combat')
(out/'phone-native-tests.json').write_text(json.dumps({'passed':True,'checks':checks},indent=2));print(checks)
