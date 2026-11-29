assert(game:GetService('RunService'):IsStudio())
local shared=game.ReplicatedStorage.EpicBossBattle;local C=require(shared.Config);local M=require(shared.Models)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore);local S=require(shared.Shop);local Progress=require(shared.Progression)
local Production=require(game.ServerScriptService.EpicBossBattleServer.Production)
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local regular=P.Normalize(nil);local first=P.Normalize({prestige=1});local seventh=P.Normalize({prestige=7})
check('First prestige adds one independent station and unit',#C.MachinesFor(first)==9 and #C.UnitsFor(first)==7)
check('Every prestige adds another independent station',#C.MachinesFor(seventh)==15 and #C.UnitsFor(seventh)==13)
check('Regular units retain their names',C.UnitName(first,C.UnitById.rifle)=='Rifleman' and C.Specialty(first,'rifle')==nil)
local m,u=C.PrestigeDefinition(1);check('Dedicated machine and new unit identities',m.id=='prestige_1' and u.id=='elite_1' and u.design=='arc_strider' and u.machine==m.id)
check('Prestige locks enforced for credit and Robux quotes',not C.UnitUnlocked(regular,u) and not S.Quote(regular,'machine',m.id) and S.Quote(first,'machine',m.id)~=nil)
check('Future prestige profile fields removed',not P.Normalize({prestige=0,machines={prestige_1=true},unitLevels={elite_1=7}}).machines.prestige_1)
local d=P.Normalize({prestige=7,bestBoss=20,credits=10000,machines={prestige_1=true,prestige_7=true},unitLevels={elite_1=4,elite_7=6},productionEnabled={elite_1=false},schema=3,jobs={elite_7=true},processing={elite_7=2}})
local restored=P.Normalize(P.Pack(d,os.time()))
check('Prestige production and training persist',restored.machines.prestige_7 and restored.unitLevels.elite_7==6 and restored.productionEnabled.elite_1==false and restored.jobs.elite_7 and restored.processing.elite_7==2)
local _,later=C.PrestigeDefinition(7);check('Higher Mark separate station is stronger',later.machine~=u.machine and C.UnitDamage(d,later)>C.UnitDamage(d,u))
local folder=Instance.new('Folder');folder.Parent=workspace
local names={}
for i=1,6 do
 local station,unit=C.PrestigeDefinition(i);local visual=M.Unit(folder,unit.id,Color3.new(1,1,1),6)
 check('Unique unit silhouette '..i,visual:GetAttribute('PrestigeDesign')==unit.design and not names[unit.design] and visual:FindFirstChild('Muzzle')~=nil);names[unit.design]=true
 local machine=M.Machine(folder,station,CFrame.new(i*30,100,0));check('Purpose-built machine '..i,machine:GetAttribute('PrestigeMachine')==i and machine:FindFirstChild('PrestigeWorkpiece') and machine:FindFirstChild('ProductionDisplay'))
end
local normal=M.Unit(folder,'elite_1',Color3.new(1,1,1),1);local mutant=M.Unit(folder,'elite_1',Color3.new(1,1,1),1,true)
local _,ns=normal:GetBoundingBox();local _,ms=mutant:GetBoundingBox();check('New unit mutations retain double scale and aura',math.abs(ms.Y/ns.Y-2)<.01 and mutant:FindFirstChild('MutationAura',true)~=nil)
folder:Destroy()
local build=P.Normalize({prestige=1,machines={prestige_1=true},materials={cores=20}})
local ready,started=Production.Advance(build,u.id,Production.UnitRecipe(u),.1,C.BuildTime(build,u));local after=build.materials.cores
check('Prestige assembler consumes its own recipe',started and not ready and after==18)
local completed=Production.Advance(build,u.id,Production.UnitRecipe(u),100,C.BuildTime(build,u));check('Completes same job without consuming twice',completed and build.materials.cores==after)
local full=P.Normalize({prestige=1,bestBoss=20,machines={command=true}})
for _,machine in ipairs(C.MachinesFor(full)) do full.machines[machine.id]=true end
for _,unit in ipairs(C.UnitsFor(full)) do full.unitLevels[unit.id]=C.MaxLevel(full) end
for id in pairs(full.upgrades) do full.upgrades[id]=C.MaxLevel(full,'engineering') end
for _,levels in ipairs({full.weaponLevels,full.supportLevels}) do for id in pairs(levels) do levels[id]=C.MaxLevel(full) end end
check('Next prestige includes current elite machines and training',Progress.Requirements(full).ready)
full.unitLevels.elite_1=0;check('Unmaxed elite training prevents next prestige',not Progress.Requirements(full).ready)
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute('SessionOnly'));local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
qa:Invoke('fixture',p,{prestige=7,bestBoss=20,credits=10000,machines={prestige_1=true,prestige_7=true},tutorialSeen=true})
local plot=workspace.Battlefield.Factories['Factory'..p:GetAttribute('Plot')]
check('Separate owned machines constructed on two decks',plot.Built.prestige_1 and plot.Built.prestige_7 and plot.PrestigeFoundry and plot.Built.prestige_7:GetPivot().Y>plot.Built.prestige_1:GetPivot().Y)
check('Shared central deployment and prestige overpass constructed',plot.Conveyors:FindFirstChild('CentralDeploymentBelt') and plot.PrestigeFoundry:FindFirstChild('EliteDepartureOverpass'))
qa:Invoke('removeArmy',p);qa:Invoke('spawnWithRoll',p,{id='elite_7',roll=.5})
local root=workspace.Battlefield.Units:GetChildren()[1];check('Independent elite deploys with correct stats',root:GetAttribute('Kind')=='elite_7' and root:GetAttribute('MaxHealth')==C.UnitHealth(qa:Invoke('snapshot',p),C.UnitById.elite_7))
qa:Invoke('removeArmy',p);qa:Invoke('fixture',p,{tutorialSeen=true})
return {passed=true,count=#checks,checks=checks}
