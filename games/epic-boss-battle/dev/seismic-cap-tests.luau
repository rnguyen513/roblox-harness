local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local P=require(game.ServerScriptService.EpicBossBattleServer.Production)
local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local p=game.Players:GetPlayers()[1];local world=workspace.Battlefield
assert(p:GetAttribute('SessionOnly'),'Tests require a session-only profile')
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local off={};for _,u in ipairs(C.Units) do off[u.id]=false end
local function fixture(d) d.schema=3;d.tutorialSeen=true;d.productionEnabled=d.productionEnabled or off;q:Invoke('fixture',p,d) end
local function snap() return q:Invoke('snapshot',p) end
if not q:Invoke('inspect',p).boss then q:Invoke('spawnBoss',p) end
q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600});q:Invoke('removeArmy',p)
p.Character:PivotTo(world.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,3,0));p.Character.HumanoidRootPart.Anchored=true
fixture({bestBoss=15,machines={command=true},materials={cores=5000},upgrades={armor=20},unitLevels={mech=10}})
for i=1,55 do q:Invoke('spawnUnit',p,'mech') end
check('server enforces exactly fifty living units',q:Invoke('inspect',p).army==50)
local enabled=table.clone(off);enabled.rifle=true;enabled.mech=true
fixture({bestBoss=15,machines={command=true},materials={cores=5000},productionEnabled=enabled,jobs={rifle=true,mech=true},processing={rifle=2,mech=3}})
local before=snap().materials.cores;task.wait(1)
check('full army consumes no additional resources',snap().materials.cores==before)
check('paid production progress freezes without losing jobs',snap().jobs.rifle and snap().jobs.mech and snap().processing.rifle==2 and snap().processing.mech==3)
check('both assemblers report army full',P.Status(snap(),50,{mech=50}).rifle.status=='ARMY FULL' and P.Status(snap(),50,{mech=50}).mech.status=='ARMY FULL')
fixture({bestBoss=15,machines={command=true},materials={cores=5000}})
local attack=q:Invoke('attack',p);check('regular slam selected',attack.kind=='shockwave')
q:Invoke('resolveAttack',p)
check('regular slam does not wipe units outside its attack area',q:Invoke('inspect',p).army==50)
q:Invoke('spawnBoss',p);task.wait(3.2)
check('spawn landing preserves fifty units outside arena',q:Invoke('inspect',p).army==50)
q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600})
check('slam leaves factory purchases intact',snap().machines.command and world.Factories.Factory1.Built:FindFirstChild('mech'))
q:Invoke('removeArmy',p)
fixture({bestBoss=15,machines={command=true},materials={cores=5000},productionEnabled=enabled,upgrades={production=20}});task.wait(3)
check('production replaces soldiers after wipe',q:Invoke('inspect',p).army>0 and q:Invoke('inspect',p).army<=50 and snap().materials.cores<5000)
-- Simultaneously finishing machines must not overshoot the last free slot.
q:Invoke('removeArmy',p);fixture({bestBoss=15,machines={command=true},materials={cores=5000}})
for i=1,49 do q:Invoke('spawnUnit',p,'rifle') end
local d=snap();d.productionEnabled=enabled;d.jobs.rifle=true;d.jobs.mech=true;d.processing.rifle=C.BuildTime(d,C.UnitById.rifle)-.01;d.processing.mech=C.BuildTime(d,C.UnitById.mech)-.01
fixture(d);task.wait(.5);check('two ready machines fill only one remaining slot',q:Invoke('inspect',p).army==50)
-- A new boss landing preserves the factory convoy.
fixture({bestBoss=15,machines={command=true},materials={cores=5000}});q:Invoke('spawnBoss',p);task.wait(3.2)
check('repeat spawn landing preserves convoy outside arena',q:Invoke('inspect',p).army==50)
q:Invoke('removeArmy',p)
q:Invoke('configureBoss',p,{kind=2,health=1e12,delay=600});fixture({bestBoss=15,machines={command=true},upgrades={armor=20},unitLevels={mech=10}});q:Invoke('spawnUnit',p,'mech')
local root=world.Units:GetChildren()[1];local hp=root:GetAttribute('Health')
p.Character:PivotTo(CFrame.new(1500,10,0))
local deadline=os.clock()+40;repeat task.wait(.2) until Vector3.new(root.Position.X,0,root.Position.Z).Magnitude<85 or os.clock()>deadline
check('soldier reaches arena for barrage test',Vector3.new(root.Position.X,0,root.Position.Z).Magnitude<85)
q:Invoke('attack',p);q:Invoke('resolveAttack',p)
check('ordinary attacks apply level-scaled soldier damage',root.Parent and hp-root:GetAttribute('Health')==C.BossDamage(q:Invoke('inspect',p).wave))
local slamDeadline=os.clock()+20;repeat task.wait(.1) until (root.Position-world.BossAnchor.Position).Magnitude<80 or os.clock()>slamDeadline
q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600})
q:Invoke('spawnUnit',p,'rifle');local safe
for _,unit in ipairs(world.Units:GetChildren()) do if unit~=root then safe=unit end end
local safeHP=safe:GetAttribute('Health');local beforeSlam=root:GetAttribute('Health')
local slam=q:Invoke('attack',p)
check('armored unit is inside the regular slam',require(game.ReplicatedStorage.EpicBossBattle.Attacks).Contains(slam.zones[1],root.Position))
q:Invoke('resolveAttack',p)
check('high HP soldier survives regular slam with scaled damage',root.Parent and beforeSlam-root:GetAttribute('Health')==C.BossDamage(q:Invoke('inspect',p).wave))
check('soldier outside regular slam keeps health',safe.Parent and safe:GetAttribute('Health')==safeHP)
q:Invoke('injureUnit',p,{kind='mech',fraction=.0001});q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600});q:Invoke('attack',p);q:Invoke('resolveAttack',p)
check('regular slam still kills soldiers whose HP is below damage',root.Parent==nil)
check('boss damage compounds fifteen percent beyond former cap',C.BossDamage(1)==360 and C.BossDamage(2)==414 and C.BossDamage(7)==833 and C.BossDamage(20)>2400 and C.BossDamage(100000)==C.MaxValue)
q:Invoke('removeArmy',p)
q:Invoke('spawnWithRoll',p,{id='mech',roll=0})
local mutant=world.Units:GetChildren()[1]
local landingDeadline=os.clock()+45
repeat task.wait(.2) until Vector3.new(mutant.Position.X,0,mutant.Position.Z).Magnitude<85 or os.clock()>landingDeadline
check('high HP mutant reaches arena',Vector3.new(mutant.Position.X,0,mutant.Position.Z).Magnitude<85 and mutant:GetAttribute('Mutated'))
q:Invoke('spawnWithRoll',p,{id='rifle',roll=.5})
local convoy;for _,unit in ipairs(world.Units:GetChildren()) do if unit~=mutant then convoy=unit end end
local convoyHP=convoy:GetAttribute('Health')
q:Invoke('spawnBoss',p);task.wait(3.2)
check('actual spawn impact kills arena mutant regardless of HP',mutant.Parent==nil)
check('same impact preserves outside convoy and health',convoy.Parent~=nil and convoy:GetAttribute('Health')==convoyHP and q:Invoke('inspect',p).army==1)
q:Invoke('removeArmy',p);p.Character:PivotTo(world.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,3,0))
return {passed=true,count=#checks,checks=checks}
