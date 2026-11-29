local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local q=game.ServerScriptService.EpicBossBattleServer.StudioQA
local p=game.Players:GetPlayers()[1];local plot=workspace.Battlefield.Factories['Factory'..p:GetAttribute('Plot')]
local checks={};local function check(name,v) assert(v,name);table.insert(checks,name) end
local function snap() return q:Invoke('snapshot',p) end
local off={};for _,u in ipairs(C.Units) do off[u.id]=false end
local function fixture(d) d.schema=3;d.productionEnabled=off;d.tutorialSeen=true;q:Invoke('fixture',p,d);q:Invoke('removeArmy',p) end
local c=p.Character;c.HumanoidRootPart.Anchored=true
local function terminal() c:PivotTo(plot.UpgradeTerminal.CFrame+Vector3.new(0,3,-5)) end
fixture({credits=10000});terminal()
check('old profiles default support levels to zero',snap().supportLevels.turret==0)
check('unbuilt support upgrade rejected',not q:Invoke('supportUpgrade',p,'turret'))
check('malformed upgrade rejected',not q:Invoke('supportUpgrade',p,{}))
fixture({credits=10000,machines={barracks=true}})
c:PivotTo(W.PlotFrame(2)*CFrame.new(-23,35,35))
check('other factory cannot upgrade own support',not q:Invoke('supportUpgrade',p,'turret'))
terminal();local oldDamage=C.SupportDamage(snap(),'turret')
check('turret upgrade purchases',q:Invoke('supportUpgrade',p,'turret'))
check('turret price and independent level',snap().credits==9750 and snap().supportLevels.turret==1 and snap().supportLevels.ion==0)
check('upgrade adds 25 percent base damage',math.abs(C.SupportDamage(snap(),'turret')/oldDamage-1.25)<.0001)
check('upgrade spam rejected',not q:Invoke('supportUpgrade',p,'turret'))
task.wait(.35);fixture({credits=0,machines={barracks=true}})
check('insufficient funds cannot upgrade',not q:Invoke('supportUpgrade',p,'turret'))
fixture({credits=10000,machines={reactor=true},bestBoss=0})
check('support boss gate enforced',not q:Invoke('supportUpgrade',p,'ion'))
fixture({credits=10000,machines={barracks=true},supportLevels={turret=10}})
check('max level enforced',not q:Invoke('supportUpgrade',p,'turret'))
fixture({credits=10000,machines={barracks=true},supportLevels={turret=4}})
q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=120})
local initial=q:Invoke('inspect',p);local rate=C.HitCredits(initial.wave)
check('upgraded turret fires from upper floor',q:Invoke('support',p,'turret'))
local deadline=os.clock()+10
repeat task.wait(.1) until snap().credits>=10000+12*rate or os.clock()>deadline
local after=q:Invoke('inspect',p)
check('upgraded burst applies doubled damage with armor',1000000-after.boss.health==math.floor(22*2*12*.8))
check('damage upgrades do not multiply hit rewards',snap().credits==10000+12*rate)
check('cooldown remains thirty seconds',snap().supportReadyAt.turret>workspace:GetServerTimeNow()+15)
local normalized=P.Normalize({supportLevels={turret=math.huge,missiles=-1,ion=99,air=0/0}})
check('malformed levels sanitized',normalized.supportLevels.turret==0 and normalized.supportLevels.missiles==0 and normalized.supportLevels.ion==10 and normalized.supportLevels.air==0)
check('hit credits compound ten percent',C.HitCredits(1)==10 and C.HitCredits(2)==11 and C.HitCredits(3)==12 and C.HitCredits(10)==24)
check('credit cache scaling remains separate',C.CacheCredits(2)==38 and C.CacheCredits(3)==47)
check('long run rewards bounded',C.HitCredits(100000)<=C.MaxValue)
fixture({credits=10000,bestBoss=5})
for _,def in ipairs(C.PersonalWeapons) do
 local pad=plot.ArsenalPads[def.id];c:PivotTo(pad.CFrame+Vector3.new(0,3,0));task.wait(.55)
 check(def.id..' pad equips matching model',q:Invoke('arsenalPad',p,{id=def.id,plot=plot:GetAttribute('Index')}) and c:FindFirstChild(def.name)~=nil)
 check(def.id..' upgrades at its display',q:Invoke('weaponUpgrade',p,def.id))
 check(def.id..' upgraded only once',snap().weaponLevels[def.id]==1)
 check(def.id..' display has visible parts',#plot.CommandCenter['Display_'..def.id]:GetChildren()>=15)
end
fixture({bestBoss=0});c:PivotTo(plot.ArsenalPads.rocket.CFrame+Vector3.new(0,3,0));task.wait(.55)
check('locked weapon pad cannot equip',not q:Invoke('arsenalPad',p,{id='rocket',plot=plot:GetAttribute('Index')}))
check('neighbor weapon pad rejected',not q:Invoke('arsenalPad',p,{id='rifle',plot=2}))
-- At a complete foundry, the unlocked personal weapon leads the army in sustained DPS.
for _,stage in ipairs({0,3,5,8,15}) do
 local machines={};for _,m in ipairs(C.Machines) do if (m.boss or 0)<=stage then machines[m.id]=true end end
 local d=P.Normalize({bestBoss=stage,machines=machines});local army=0
 for id,count in pairs(C.Formation(d)) do local unit=C.UnitById[id];army+=count*unit.damage/unit.interval*C.DamageMultiplier(d) end
 local best=0;for _,weapon in ipairs(C.PersonalWeapons) do if stage>=weapon.boss then best=math.max(best,C.PersonalDamage(d,weapon.id)/weapon.interval) end end
 check("player weapon leads full army at boss "..stage,best>army)
end
fixture({credits=0});q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=120})
c:PivotTo(CFrame.new(workspace.Battlefield.BossAnchor.Position+Vector3.new(0,10,40)));task.wait(.35)
check('stronger rifle equips',q:Invoke('weapon',p,'rifle'))
check('stronger rifle fires',q:Invoke('fire',p))
check('rifle applies 180 base damage through boss armor',q:Invoke('inspect',p).boss.health==1000000-144)
return {passed=true,count=#checks,checks=checks,version=C.Version}
