from pathlib import Path
import sys,json,subprocess,time
sys.path.insert(0,str(Path('games/epic-boss-battle/dev').resolve()))
from rpc import call,studio
sid=studio();out=Path('artifacts/epic-boss-battle-v016')
def lua(code,model='Client'):
 r=call('execute_luau',{'studio_id':sid,'datamodel_type':model,'code':code})['content'][0]['text']
 try:return json.loads(r)
 except:return r
def oscmd(*args):subprocess.run(['docker','compose','exec','-T','studio','env','DISPLAY=:99','xdotool',*map(str,args)],check=True)
def click(path,origin=(344,240),scale=714/1022):
 pos=lua('local b='+path+';local inset=game:GetService("GuiService"):GetGuiInset();return {x=b.AbsolutePosition.X+b.AbsoluteSize.X/2+inset.X,y=b.AbsolutePosition.Y+b.AbsoluteSize.Y/2+inset.Y}')
 oscmd('mousemove',round(origin[0]+pos['x']*scale),round(origin[1]+pos['y']*scale),'click',1);time.sleep(.5)
def screen(name):subprocess.run(['docker','compose','exec','-T','studio','python','scripts/screenshot.py',str(out/(name+'.png'))],check=True)
base='game.Players.LocalPlayer.PlayerGui.CommandHUD.MasterCommand'
def tab(name,**kwargs):
 lua('local n='+base+'.Tabs;local b=n["'+name+'"];local vertical=n.ScrollingDirection==Enum.ScrollingDirection.Y;n.CanvasPosition=vertical and Vector2.new(0,math.max(0,b.AbsolutePosition.Y-n.AbsolutePosition.Y+n.CanvasPosition.Y-5)) or Vector2.new(math.max(0,b.AbsolutePosition.X-n.AbsolutePosition.X+n.CanvasPosition.X-5),0)')
 click(base+'.Tabs["'+name+'"]',**kwargs)
def fixture():
 return lua("""local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local machines={};for _,m in ipairs(C.MachinesFor({prestige=6},true)) do machines[m.id]=true end
q:Invoke('fixture',p,{prestige=6,bestBoss=30,bossKills=40,credits=10000,unitLevels={rifle=2},doubleDamage=true,machines=machines,tutorialSeen=true})
q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600});p.Character.HumanoidRootPart.Anchored=true;p.Character:PivotTo(workspace.Battlefield.Factories.Factory1.UpgradeTerminal.CFrame+Vector3.new(0,3,5));return q:Invoke('inspect',p)
""",'Server')
if __name__=='__main__':
 click('game.Players.LocalPlayer.PlayerGui.BattleHUD.Briefing.EnterFoundry')
 print(fixture())
 lua("game.ReplicatedStorage.EpicBossBattle.Network.Action:FireServer('openCommand')");time.sleep(.5)
 tab('Units');screen('tablet-units')
 print(lua('local s='+base+';local r=s.Cards.rifle;return {visible=s.Visible,size=tostring(s.AbsoluteSize),row=tostring(r.AbsoluteSize),next=r.Level3.Active,button=tostring(r.MaxRobux.AbsoluteSize),previews=#s.Cards:GetDescendants()}'))
 click(base+'.Cards.rifle.Level3');print(lua("return game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('snapshot',game.Players:GetPlayers()[1]).unitLevels.rifle",'Server'))
 click(base+'.Close');screen('tablet-hud')
 print(lua('local g=game.Players.LocalPlayer.PlayerGui;local l=g.BattleHUD.Layout;return {jumpPos=tostring(g.TouchGui.TouchControlFrame.JumpButton.AbsolutePosition),jumpSize=tostring(g.TouchGui.TouchControlFrame.JumpButton.AbsoluteSize),firePos=tostring(l.TouchFire.AbsolutePosition),fireSize=tostring(l.TouchFire.AbsoluteSize),dock=tostring(l.Dock.AbsolutePosition)}'))
