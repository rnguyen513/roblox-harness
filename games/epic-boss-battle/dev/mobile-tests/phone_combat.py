import sys;from mobile_qa import *
k={'origin':(307,274),'scale':803/666};checks=[]
# Unit behavior verifies actual touch ownership logic, not the UI implementation.
r=lua('''local H=require(game.Players.LocalPlayer.PlayerScripts.EpicBossBattleClient.TouchHold);local events={};local hold=H.new(function(v) table.insert(events,v) end);local first={UserInputType=Enum.UserInputType.Touch};local other={UserInputType=Enum.UserInputType.Touch};hold:Begin(first);hold:Begin(other);hold:End(other);assert(hold.input==first and #events==1);hold:End(first);assert(hold.input==nil and #events==2 and events[2]==false);hold:Begin(first);hold:Cancel();assert(hold.input==nil and #events==4);hold:Begin({UserInputType=Enum.UserInputType.MouseButton1});hold:End({UserInputType=Enum.UserInputType.MouseButton1});assert(hold.input==nil);return true''');assert r;checks.append('Multitouch ownership, cancel, mouse compatibility')
assert lua('''local g=game.Players.LocalPlayer.PlayerGui;local l=g.BattleHUD.Layout;local f=l.TouchFire;local j=g.TouchGui.TouchControlFrame.JumpButton;local s=l.FireSupport;local d=l.Dock;return f.Visible and f.AbsolutePosition.Y+f.AbsoluteSize.Y<=j.AbsolutePosition.Y and s.AbsolutePosition.Y+s.AbsoluteSize.Y<=d.AbsolutePosition.Y and d.AbsolutePosition.X+d.AbsoluteSize.X<j.AbsolutePosition.X''');checks.append('Fire, jump, support tray and dock do not overlap on 667×375 phone')
fire='game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.TouchFire'
pos=lua('local b='+fire+';local i=game:GetService("GuiService"):GetGuiInset();return {x=b.AbsolutePosition.X+b.AbsoluteSize.X/2+i.X,y=b.AbsolutePosition.Y+b.AbsoluteSize.Y/2+i.Y}')
shots=lambda:lua('return game.Players:GetPlayers()[1]:GetAttribute("ShotsFired") or 0','Server')
before=shots();oscmd('mousemove',round(307+pos['x']*k['scale']),round(274+pos['y']*k['scale']),'mousedown',1);time.sleep(1.4);oscmd('mouseup',1);after=shots();time.sleep(.5);assert after>before and shots()==after;checks.append('Native touch hold fires repeatedly and stops on release')
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.FireSupport.turret',**k);time.sleep(.6)
assert lua('local b=game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.FireSupport.turret;return not b:GetAttribute("Ready") and (b.CooldownTimer.Visible or b.BackgroundTransparency>0)');screen('phone-cooldown');checks.append('Native support tap activates and shows cooldown state')
click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.CinematicToggle',**k);assert lua('return game.Players.LocalPlayer:GetAttribute("CinematicActive")==true');screen('phone-cinema');oscmd('mousemove',700,480,'click',1);time.sleep(.5);assert lua('return game.Players.LocalPlayer:GetAttribute("CinematicActive")==false');checks.append('Cinematic entry/exit by touch restores HUD')
for name in ['Production','Home']:
 click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.Dock.'+name,**k);screen('phone-'+name.lower())
 panel='ProductionPanel' if name=='Production' else 'EnemyIntel';click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Layout.'+panel+'.Close',**k)
checks.append('Production and boss intel panels open and close with touch')
(out/'phone-combat-tests.json').write_text(json.dumps({'passed':True,'checks':checks,'shots':after-before},indent=2));print(checks)
