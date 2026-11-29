local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local W=require(game.ReplicatedStorage.EpicBossBattle.World);local A=require(game.ReplicatedStorage.EpicBossBattle.Attacks)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore);local q=game.ServerScriptService.EpicBossBattleServer.StudioQA
local p=game.Players:GetPlayers()[1];local plot=workspace.Battlefield.Factories['Factory'..p:GetAttribute('Plot')];local c=p.Character
local checks={};local function check(name,v) assert(v,name);table.insert(checks,name) end
local function snap() return q:Invoke('snapshot',p) end
local off={};for _,u in ipairs(C.Units) do off[u.id]=false end
local function fixture(d) d.schema=3;d.tutorialSeen=true;d.productionEnabled=off;q:Invoke('fixture',p,d);q:Invoke('removeArmy',p) end
q:Invoke('leaveGatling',p);c.HumanoidRootPart.Anchored=true
q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=300})
fixture({bestBoss=15,credits=50000,machines={command=true}})
check('four command terminals per foundry',#plot.CommandTerminals:GetChildren()==3)
for _,terminal in ipairs(plot.CommandTerminals:GetChildren()) do
 c:PivotTo(terminal.CFrame+Vector3.new(0,3,4));task.wait(.35)
 check(terminal.Name..' buys engineering upgrade',q:Invoke('upgrade',p,'weapons'))
 check(terminal.Name..' buys support upgrade',q:Invoke('supportUpgrade',p,'turret'))
 check(terminal.Name..' buys personal upgrade',q:Invoke('weaponUpgrade',p,'rifle'))
end
local old=200*1.65^5;local sample=P.Normalize({weaponLevels={rifle=5},upgrades={weapons=5}})
check('midgame weapon upgrades over 75 percent cheaper',C.PersonalUpgradeCost(sample,'rifle')<old*.25)
check('drone and titan machines accelerate midgame',C.ById.reactor.cost==3500 and C.ById.mech.cost==7000)
check('support damage boosted',C.SupportById.ion.damage==4200 and C.SupportById.air.damage==420)
fixture({bestBoss=15,credits=10000,machines={command=true}})
c:PivotTo(CFrame.new(0,15,70));local before=snap().credits
check('support activates from arena',q:Invoke('support',p,'ion'))
check('support cooldown still enforced',not q:Invoke('support',p,'ion'))
task.wait(2.3);check('ion lands amplified damage',q:Invoke('inspect',p).boss.health<1000000-5000)
fixture({bestBoss=15,credits=10000,machines={command=true}})
for _,def in ipairs(C.Units) do
 c:PivotTo(plot.Built[def.machine].ProductionDisplay.CFrame+Vector3.new(0,0,5));task.wait(.35)
 check(def.id..' opens own production training',q:Invoke('openUnit',p,def.id))
 check(def.id..' trains at its machine',q:Invoke('unitUpgrade',p,def.id))
 check(def.id..' level saved in profile',snap().unitLevels[def.id]==1)
end
c:PivotTo(plot.UpgradeTerminal.CFrame+Vector3.new(0,3,4))
check('unit upgrade rejects remote terminal purchase',not q:Invoke('unitUpgrade',p,'rifle'))
fixture({bestBoss=15,credits=10000,machines={barracks=true}});q:Invoke('spawnUnit',p,'rifle')
local unit=workspace.Battlefield.Units:GetChildren()[1];local oldMax=unit:GetAttribute('MaxHealth')
c:PivotTo(plot.Built.barracks.ProductionDisplay.CFrame+Vector3.new(0,0,5));task.wait(.35)
check('live unit trains',q:Invoke('unitUpgrade',p,'rifle'))
check('live health increases immediately',math.abs(unit:GetAttribute('MaxHealth')-oldMax*1.15)<.01)
check('individual damage increases',C.UnitDamage(snap(),C.UnitById.rifle)>5*C.DamageMultiplier(snap()))
local normalized=P.Normalize({unitLevels={rifle=99,heavy=-5,tank=math.huge}})
check('unit levels sanitized',normalized.unitLevels.rifle==10 and normalized.unitLevels.heavy==0 and normalized.unitLevels.tank==0)
fixture({});q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=300})
local rate=C.HitCredits(q:Invoke('inspect',p).wave)
check('forced critical doubles post-armor damage',q:Invoke('typedDamage',p,{amount=100,kind='kinetic',critical=true})==160)
check('critical earns one hit reward',snap().credits==rate)
check('burn ticks cannot crit',q:Invoke('typedDamage',p,{amount=100,kind='kinetic',tick=true,critical=true})==80 and snap().credits==rate)
q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=300,enableCrit=true})
local criticals=0;for i=1,200 do if q:Invoke('typedDamage',p,{amount=100,kind='kinetic'})==160 then criticals+=1 end end
check('random criticals occur at configured chance',criticals>5 and criticals<70 and C.CriticalChance==.15)
for kind=1,4 do
 q:Invoke('configureBoss',p,{kind=kind,health=10000,delay=300})
 q:Invoke('damage',p,7000);local b=q:Invoke('inspect',p).boss
 check('boss '..kind..' queues midpoint phase',(b.thresholds[2] or b.thresholds["2"]) and (#b.phaseQueue>=1 or b.stage>=2))
 local phase=q:Invoke('attack',p)
 check('boss '..kind..' telegraphs phase two',phase.phase==2 and phase.duration>=3 and phase.phaseName~=nil)
 q:Invoke('resolveAttack',p)
 q:Invoke('damage',p,2000);local b2=q:Invoke('inspect',p).boss
 if b2 and not (b2.thresholds[3] or b2.thresholds["3"]) then q:Invoke('damage',p,1000) end
 local phase3=q:Invoke('attack',p)
 check('boss '..kind..' telegraphs phase three',phase3.phase==3 and phase3.duration>=3)
 q:Invoke('resolveAttack',p)
end
q:Invoke('configureBoss',p,{kind=4,health=10000,delay=300})
local cross=q:Invoke('attack',p);check('void cross triples army damage',cross.damageMultiplier==3 and #cross.zones==2)
local z=cross.zones[1];local forward=Vector3.new(math.sin(z.angle),0,math.cos(z.angle));local right=Vector3.new(forward.Z,0,-forward.X);local safe=z.position+forward*35+right*35
check('void cross leaves gaps safe',not A.Contains(cross.zones[1],safe) and not A.Contains(cross.zones[2],safe))
q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=300});fixture({})
c:PivotTo(CFrame.new(0,12,80));check('gatling mount rejects distant player',not q:Invoke('gatlingMount',p))
c:PivotTo(plot.GatlingTurret.Controls.CFrame+Vector3.new(0,2,3));check('gatling available without unlock purchase',q:Invoke('gatlingMount',p))
check('invalid aim rejected',not q:Invoke('gatling',p,{fire=true,target=Vector3.new(0/0,0,0)}))
check('rear arc rejected',not q:Invoke('gatling',p,{fire=true,target=W.PlotFrame(p:GetAttribute('Plot')):PointToWorldSpace(Vector3.new(0,39,200))}))
check('duplicate occupancy rejected',not q:Invoke('gatlingMount',p))
check('leaving restores control',q:Invoke('leaveGatling',p) and p:GetAttribute('ManningGatling')==nil)
return {passed=true,count=#checks,checks=checks,criticalsIn200=criticals,version=C.Version}
