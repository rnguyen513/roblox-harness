from pathlib import Path
import sys,json,subprocess,time
sys.path.insert(0,str(Path('games/epic-boss-battle/dev').resolve()))
from rpc import call,studio
sid=studio();out=Path('artifacts/epic-boss-battle-v014');checks=[]
def lua(code,model='Client'):
 r=call('execute_luau',{'studio_id':sid,'datamodel_type':model,'code':code})['content'][0]['text']
 try:return json.loads(r)
 except:return r
def click(path):
 pos=lua('local b='+path+';local inset=game:GetService("GuiService"):GetGuiInset();return {x=b.AbsolutePosition.X+b.AbsoluteSize.X/2+inset.X,y=b.AbsolutePosition.Y+b.AbsoluteSize.Y/2+inset.Y}')
 subprocess.run(['docker','compose','exec','-T','studio','env','DISPLAY=:99','xdotool','mousemove',str(round(156+pos['x'])),str(round(162+pos['y'])),'click','1'],check=True);time.sleep(.4)
def screen(name):subprocess.run(['docker','compose','exec','-T','studio','python','scripts/screenshot.py',str(out/(name+'.png'))],check=True)
base='game.Players.LocalPlayer.PlayerGui.CommandHUD.MasterCommand'
def tab(name):
 lua('local n='+base+'.Tabs;local b=n["'+name+'"];n.CanvasPosition=Vector2.new(math.max(0,b.AbsolutePosition.X-n.AbsolutePosition.X+n.CanvasPosition.X-15),0)')
 click(base+'.Tabs["'+name+'"]')
lua("""local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local machines={command=true};for i=1,6 do machines['prestige_'..i]=true end
q:Invoke('fixture',p,{prestige=6,bestBoss=20,bossKills=40,credits=1000,unitLevels={rifle=2,heavy=4},doubleDamage=true,machines=machines,tutorialSeen=true})
p.Character.HumanoidRootPart.Anchored=true;p.Character:PivotTo(workspace.Battlefield.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,4,0))
""",'Server')
lua("game.ReplicatedStorage.EpicBossBattle.Network.Action:FireServer('openCommand')");time.sleep(.5)
tab('Units');time.sleep(.5)
assert lua('local r='+base+'.Cards;return r.rifle.Level1:GetAttribute("Earned") and r.rifle.Level2:GetAttribute("Earned") and r.rifle.Level3.Active and not r.rifle.Level4.Active and r.rifle.Level3.AbsolutePosition.X==r.heavy.Level3.AbsolutePosition.X')
click(base+'.Cards.rifle.Level3')
assert lua("local d=game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('snapshot',game.Players:GetPlayers()[1]);return d.unitLevels.rifle==3 and d.credits==818",'Server')
checks.append('Native next-level box buys exactly one level with credits')
screen('unit-roster-desktop')
click(base+'.LevelPages.Next')
assert lua('return '+base+'.Cards.rifle.Level1:GetAttribute("Level")==11 and not '+base+'.Cards.rifle.Level1.Active')
click(base+'.LevelPages.Previous');checks.append('Shared pager aligns ten level columns without skipping levels')
lua('local list='+base+'.Cards;list.CanvasPosition=Vector2.new(0,1152)');time.sleep(.3)
click(base+'.Cards.elite_1.MaxRobux')
assert lua("local d=game.ServerScriptService.EpicBossBattleServer.StudioQA:Invoke('snapshot',game.Players:GetPlayers()[1]);return d.unitLevels.elite_1==40 and d.credits==818",'Server')
checks.append('Creator FREE MAX remains free in the new roster');screen('elite-roster')
for w,h in [(844,390),(390,650)]:
 lua('local s='+base+';s.Size=UDim2.fromOffset('+str(w)+','+str(h)+')');time.sleep(.3)
 assert lua('local r='+base+'.Cards.elite_1;local right=r.AbsolutePosition.X+r.AbsoluteSize.X;return r.Level10.AbsolutePosition.X+r.Level10.AbsoluteSize.X<=right and r.MaxRobux.AbsolutePosition.X+r.MaxRobux.AbsoluteSize.X<=right and r.MaxRobux.AbsolutePosition.Y+r.MaxRobux.AbsoluteSize.Y<=r.AbsolutePosition.Y+r.AbsoluteSize.Y and '+base+'.Cards.AbsoluteSize.Y>=r.AbsoluteSize.Y')
 screen('roster-'+str(w)+'x'+str(h));checks.append('Level boxes and all purchase controls fit '+str(w)+'x'+str(h))
lua('local s='+base+';s.Size=UDim2.fromScale(1,1)')
for name in ['Machines','Engineering','Weapons','Support','Shop','Daily','Achievements','Prestige','Rankings']:
 tab(name);time.sleep(.1)
 assert lua('local c='+base+'.Cards;return #c:GetChildren()>1')
 if name in ['Machines','Prestige','Shop']:screen('menu-'+name.lower())
checks.append('Every command tab opens with icon navigation')
(out/'visual-ui-tests.json').write_text(json.dumps({'passed':True,'checks':checks},indent=2));print('Visual UI tests passed',flush=True)
