from pathlib import Path
import sys,json,subprocess,time
sys.path.insert(0,str(Path('games/epic-boss-battle/dev').resolve()))
from rpc import call,studio
sid=studio();out=Path('artifacts/epic-boss-battle-v014')
def lua(code,model='Server'):
 raw=call('execute_luau',{'studio_id':sid,'datamodel_type':model,'code':code})['content'][0]['text']
 try:return json.loads(raw)
 except:return raw
def screen(name):subprocess.run(['docker','compose','exec','-T','studio','python','scripts/screenshot.py',str(out/(name+'.png'))],check=True)
for tier,name in [(3,'gold-foundry'),(6,'dark-matter-foundry')]:
 lua("local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local m={command=true};for i=1,"+str(tier)+" do m['prestige_'..i]=true end;q:Invoke('fixture',p,{prestige="+str(tier)+",bestBoss=20,machines=m,tutorialSeen=true});workspace.Battlefield:SetAttribute('CycleEpoch',workspace:GetServerTimeNow()-204);return true")
 lua("for _,g in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do if g:IsA('ScreenGui') then g.Enabled=false end end;local cf=require(game.ReplicatedStorage.EpicBossBattle.World).PlotFrame(1);game:GetService('RunService'):UnbindFromRenderStep('FoundryReview');game:GetService('RunService'):BindToRenderStep('FoundryReview',1000,function() workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.FieldOfView=80;workspace.CurrentCamera.CFrame=CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(0,68,56)),cf:PointToWorldSpace(Vector3.new(0,14,110))) end);return true",'Client')
 time.sleep(.6);screen(name)
# View real-model energy halos and electrical arcs at a human-scale camera angle.
lua("""local shared=game.ReplicatedStorage.EpicBossBattle;local M=require(shared.Models);local cf=require(shared.World).PlotFrame(1)
local folder=Instance.new('Folder');folder.Name='EnergyReview';folder.Parent=workspace
for i=1,6 do local m=M.Unit(folder,'elite_'..i,Color3.new(1,1,1),6);m:PivotTo(cf*CFrame.new((i-3.5)*26,9,92)) end
local run=game:GetService('RunService');run:UnbindFromRenderStep('FoundryReview');run:BindToRenderStep('FoundryReview',1000,function() workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable;workspace.CurrentCamera.FieldOfView=72;workspace.CurrentCamera.CFrame=CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(0,28,50)),cf:PointToWorldSpace(Vector3.new(0,15,104)));for _,m in ipairs(folder:GetChildren()) do require(shared.PrestigeEnergy).Pulse(m,os.clock(),false,true) end end);return true
""",'Client');time.sleep(.5);screen('prestige-unit-energy')
lua("workspace.EnergyReview:Destroy();game:GetService('RunService'):UnbindFromRenderStep('FoundryReview');return true",'Client')
# Verify particle budgets, reduced motion and fifty-unit cap in the live presentation.
lua("local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;q:Invoke('removeArmy',p);q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600});for i=1,55 do q:Invoke('spawnWithRoll',p,{id='elite_'..((i-1)%6+1),roll=.5}) end;assert(q:Invoke('inspect',p).army==50);return true")
r=lua("""local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local Energy=require(game.ReplicatedStorage.EpicBossBattle.PrestigeEnergy);task.wait(.5)
local count=0;local sample;for _,m in ipairs(workspace.LocalPresentation:GetChildren()) do if m:GetAttribute('PrestigeDesign') then count+=1;sample=m end end
assert(count==50,'All fifty specialty models should render');assert(sample)
Energy.Pulse(sample,0,true,true);assert(not sample.Muzzle.PrestigeAura.Enabled and not sample.Muzzle.ReactorTrail.Enabled)
Energy.Pulse(sample,0,false,false);assert(not sample.Muzzle.PrestigeAura.Enabled and not sample.Muzzle.PrestigeReactorLight.Enabled)
Energy.Pulse(sample,0,false,true);assert(sample.Muzzle.PrestigeAura.Enabled and sample.Muzzle.PrestigeReactorLight.Enabled)
local frames=0;local total=0;local worst=0;local connection=game:GetService('RunService').RenderStepped:Connect(function(dt) frames+=1;total+=dt;worst=math.max(worst,dt) end);task.wait(3);connection:Disconnect()
return {passed=true,checks={'Fifty specialty units render under existing cap','Reduced motion disables particles and trails','Distance culling disables distant emitters and lights','Nearby energy effects resume'},averageFps=frames/total,worstFrameSeconds=worst}
""",'Client');(out/'energy-runtime-tests.json').write_text(json.dumps(r,indent=2));print(r,flush=True)
lua("local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;q:Invoke('removeArmy',p);q:Invoke('fixture',p,{tutorialSeen=true});return true")
