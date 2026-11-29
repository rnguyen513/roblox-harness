import sys;from mobile_qa import *
k={'origin':(156,162),'scale':1};checks=[]
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Briefing.EnterFoundry',**k)
assert lua('return not game:GetService("UserInputService").TouchEnabled')
fixture();lua("game.ReplicatedStorage.EpicBossBattle.Network.Action:FireServer('openCommand')");time.sleep(.4)
previews=lua('local c='+base+'.Cards;local built,total=0,0;for _,r in ipairs(c:GetChildren()) do local v=r:FindFirstChild("Preview");if v then total+=1;if v.CurrentCamera then built+=1 end end end;return {built=built,total=total}');assert 0<previews['built']<previews['total'];checks.append('3D previews build only for visible rows')
tab('Units',**k);assert lua('local s='+base+';local r=s.Cards.rifle;return s.Visible and r.Level10.Visible and not r.Info.Visible and r.Level1.AbsoluteSize.X>=44 and r.MaxRobux.AbsolutePosition.X+r.MaxRobux.AbsoluteSize.X<=r.AbsolutePosition.X+r.AbsoluteSize.X')
click(base+'.Cards.rifle.Level3',**k);assert lua("return game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('snapshot',game.Players:GetPlayers()[1]).unitLevels.rifle",'Server')==3
click(base+'.LevelPages.Next',**k);assert lua('return '+base+'.Cards.rifle.Level1:GetAttribute("Level")==11');screen('desktop-units');checks.append('Desktop native credit purchase and ten-column paging')
click(base+'.Close',**k);assert lua('return game:GetService("StarterGui"):GetCoreGuiEnabled(Enum.CoreGuiType.Chat)');screen('desktop-hud');checks.append('Desktop close restores gameplay and chat')
(out/'desktop-tests.json').write_text(json.dumps({'passed':True,'checks':checks,'previewBudget':previews},indent=2));print(checks)
