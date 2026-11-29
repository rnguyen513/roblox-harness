local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local A=require(game.ReplicatedStorage.EpicBossBattle.Attacks)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local F=require(game.ServerScriptService.EpicBossBattleServer.Production)
local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
local player=game.Players:GetPlayers()[1]
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
local fresh=P.Normalize(nil)
check('zero starting credits, no ore or passive stock',fresh.credits==0 and fresh.ore==nil and fresh.materials.components==0 and next(fresh.machines)==nil)
F.Refine(fresh,60);check('unowned factory produces nothing',fresh.credits==0 and fresh.materials.components==0)
local d=P.Normalize({schema=2,machines={barracks=true},materials={components=4}})
local done,started=F.Advance(d,'rifle',{components=2},1,5)
check('input is consumed at job start',started and not done and d.materials.components==2 and d.jobs.rifle)
local restored=P.Normalize(P.Pack(d,100));F.Advance(restored,'rifle',{components=2},4,5)
check('paid job resumes without double spending',restored.materials.components==2 and not restored.jobs.rifle and restored.processing.rifle==0)
check('offline restore does not advance manufacturing',P.Normalize(P.Pack(d,99999)).processing.rifle==1)
local empty=P.Normalize(nil);done,started=F.Advance(empty,'rifle',{components=2},99,5)
check('empty machine cannot manufacture',not done and not started and empty.materials.components==0)
local old=P.Normalize({schema=1,ore=40,credits=321,machines={mech=true},bestBoss=3})
check('legacy ore migrates to internal blocks once',old.ore==nil and old.materials.components==40 and old.credits==321 and P.Normalize(P.Pack(old,100)).materials.components==40)
check('legacy advanced purchase remains owned but cannot produce early',old.machines.mech and not C.UnitUnlocked(old,C.UnitById.mech) and C.Formation(old).mech==nil)
for _,u in ipairs(C.Units) do local required=C.ById[u.machine].boss or 0
 if required>0 then check(u.id..' boss gate',not C.UnitUnlocked({bestBoss=required-1},u) and C.UnitUnlocked({bestBoss=required},u)) end
end
check('arena diameter increased to 192',workspace.Battlefield.Arena.BattleDeck.Size.Y==192)
check('boss health increased substantially',C.BossHealth(1,5)==4800 and C.BossHealth(5,50)>20000)
check('army damage is threatening',C.BossDamage(1)>=180)
for _,plot in ipairs(workspace.Battlefield.Factories:GetChildren()) do
 check(plot.Name..' single central deployment belt',plot.Conveyors:FindFirstChild('CentralDeploymentBelt')~=nil)
 check(plot.Name..' branches feed central belt',plot.Conveyors:FindFirstChild('Output_barracks')~=nil and plot.Conveyors:FindFirstChild('Input_vehicle')~=nil)
end
local plot=workspace.Battlefield.Factories['Factory'..player:GetAttribute('Plot')]
qa:Invoke('removeArmy',player);qa:Invoke('fixture',player,{schema=2,tutorialSeen=true})
qa:Invoke('configureBoss',player,{kind=1,health=100000,delay=120})
local character=player.Character;local h=character:FindFirstChildOfClass('Humanoid');local root=character.HumanoidRootPart
root.Anchored=true;character:PivotTo(CFrame.new(0,5,86));h:EquipTool(player.Backpack:FindFirstChild('Service Rifle') or character:FindFirstChild('Service Rifle'))
local snapshot=qa:Invoke('snapshot',player);local credits=snapshot.credits;task.wait(1)
check('no passive credit income',snapshot.credits==credits)
for i=1,10 do check('rifle hit '..i,qa:Invoke('fire',player));task.wait(.34) end
snapshot=qa:Invoke('snapshot',player);check('ten rifle hits earn exactly 100 credits',snapshot.credits==100)
character:PivotTo(CFrame.new(0,5,150));task.wait(.35);check('out of range earns no credits',not qa:Invoke('fire',player) and qa:Invoke('snapshot',player).credits==100)
character:PivotTo(plot.Pads.intake.CFrame+Vector3.new(0,4,0))
check('first machine purchased with rifle earnings',qa:Invoke('purchase',player,{id='intake',plot=player:GetAttribute('Plot')}) and qa:Invoke('snapshot',player).credits==0)
local node=workspace.Battlefield.SalvageFields.Deposit1;character:PivotTo(node.CreditCore.CFrame+Vector3.new(0,3,0))
check('credit cache grants credits directly',qa:Invoke('harvest',player,node.Name) and qa:Invoke('snapshot',player).credits==30 and qa:Invoke('snapshot',player).ore==nil)
qa:Invoke('fixture',player,{schema=2,credits=10000,machines={smelter=true},tutorialSeen=true,bestBoss=0})
character:PivotTo(plot.Pads.press.CFrame+Vector3.new(0,4,0));task.wait(.35)
check('server rejects locked purchase',not qa:Invoke('purchase',player,{id='press',plot=player:GetAttribute('Plot')}))
qa:Invoke('fixture',player,{schema=2,credits=10000,machines={smelter=true},tutorialSeen=true,bestBoss=1});task.wait(.35)
check('defeated boss unlocks purchase',qa:Invoke('purchase',player,{id='press',plot=player:GetAttribute('Plot')}))
snapshot=qa:Invoke('snapshot',player);local before=snapshot.credits
local kinetic=qa:Invoke('typedDamage',player,{amount=100,kind='kinetic'})
local explosive=qa:Invoke('typedDamage',player,{amount=100,kind='explosive'})
check('damage types interact with armor',explosive>kinetic)
check('high damage still pays ten per hit',qa:Invoke('snapshot',player).credits==before+20)
local tick=qa:Invoke('typedDamage',player,{amount=10,kind='thermal',tick=true})
check('burn ticks damage without inventing extra hit rewards',tick>0 and qa:Invoke('snapshot',player).credits==before+20)
-- Factories safe, warning geometry respected, jumping avoids ground slam.
character:PivotTo(CFrame.new(0,5,C.PlotRadius-45));h.Health=h.MaxHealth
qa:Invoke('attack',player);qa:Invoke('resolveAttack',player)
check('factory approach remains safe',h.Health==h.MaxHealth)
character:PivotTo(CFrame.new(0,12,50));qa:Invoke('attack',player);qa:Invoke('resolveAttack',player)
check('airborne commander avoids seismic impact',h.Health==h.MaxHealth)
character:PivotTo(CFrame.new(0,4,50));qa:Invoke('attack',player);qa:Invoke('resolveAttack',player)
check('boss kills grounded player in one hit',h.Health==0)
return {passed=true,count=#checks,checks=checks,version=C.Version}
