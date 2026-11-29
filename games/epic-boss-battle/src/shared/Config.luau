-- Shared progression definitions; all purchases and combat resolve on the server.
local C = {}
C.Name = "Epic Boss Battle"
C.Version = "0.16.0-mobile"
C.MaxPlayers = 4
C.UnitLimit = 50
C.Gatling={damage=120,interval=.125,heatPerShot=2.5,coolPerSecond=18,overheatSeconds=6,range=280}
C.MaxValue = 1e12
C.StartCredits = 0
C.CreditsPerHit = 10
C.CriticalChance=.15
C.CriticalMultiplier=2
function C.HitCredits(wave) return math.min(C.MaxValue,math.floor(C.CreditsPerHit*1.1^math.clamp((wave or 1)-1,0,270)+.5)) end
C.ProfileStoreName = "EpicBossBattle_FusionReset_20261008"
C.CoreDropSeconds = 1.25
C.DayNightSeconds=720
function C.CacheCredits(wave) return math.min(C.MaxValue,math.floor(30*1.25^math.clamp((wave or 1)-1,0,120)+.5)) end
C.HintKeys={shockwave=true,barrage=true,pulse_outer=true,pulse_inner=true,lance=true}
C.ArenaRadius = 96
C.PlotRadius = 192
C.Intermission = 12
C.PlayerRifleRange = 92
C.Machines = {
 {id="intake",name="FUSION CORE SPAWNER",subtitle="One core per 10 boss-hit credits",cost=0,x=0,z=46},
 {id="barracks",name="INFANTRY ASSEMBLER",subtitle="Consumes fusion cores; deploys riflemen",cost=160,requires="intake",x=-24,z=20},
 {id="press",name="THERMAL ASSEMBLER",subtitle="Incendiary heavy gunners",cost=800,requires="barracks",boss=1,x=-24,z=-4},
 {id="vehicle",name="ARMORED FOUNDRY",subtitle="Explosive siege tanks",cost=2000,requires="press",boss=3,x=-24,z=-28},
 {id="reactor",name="DRONE ASSEMBLER",subtitle="Produces allied repair drones",cost=3500,requires="vehicle",boss=5,x=24,z=20},
 {id="mech",name="TITAN GANTRY",subtitle="Plasma assault walkers",cost=7000,requires="reactor",boss=8,x=24,z=-4},
 {id="artillery",name="RAILGUN WORKS",subtitle="Armor-piercing ion artillery",cost=15000,requires="mech",boss=12,x=24,z=-28},
 {id="command",name="COMMAND UPLINK",subtitle="Command coordination; +25% damage",cost=30000,requires="artillery",boss=15,x=54,z=-26},
}
C.PersonalWeapons={
 {id="rifle",name="Service Rifle",boss=0,damage=180,interval=.34,range=92,damageType="kinetic",upgradeBase=100},
 {id="rocket",name="Rocket Launcher",boss=2,damage=1050,interval=1.6,range=104,travel=.6,damageType="explosive",upgradeBase=250},
 {id="ion",name="Ion Rifle",boss=5,damage=750,interval=.7,range=115,damageType="ion",upgradeBase=450},
}
C.WeaponById={};for _,w in ipairs(C.PersonalWeapons) do C.WeaponById[w.id]=w end
function C.PersonalUpgradeCost(d,id) return math.min(C.MaxValue,math.floor(C.WeaponById[id].upgradeBase*1.35^math.min(d.weaponLevels[id] or 0,80))) end
function C.PersonalDamage(d,id) return C.WeaponById[id].damage*(1+.25*(d.weaponLevels[id] or 0))*C.DamageMultiplier(d) end
C.SupportAbilities={
 {id="turret",upgradeBase=125,name="TURRET BURST",machine="barracks",boss=0,cooldown=30,shots=12,interval=.16,charge=.15,travel=.22,damage=22,damageType="kinetic",x=-34,z=-59,muzzle=Vector3.new(0,8,-7)},
 {id="missiles",upgradeBase=350,name="MISSILE BARRAGE",machine="vehicle",boss=3,cooldown=50,shots=6,interval=.3,charge=.4,travel=1.05,damage=110,damageType="explosive",x=34,z=-59,muzzle=Vector3.new(0,9,-2)},
 {id="ion",upgradeBase=700,name="ION CANNON",machine="reactor",boss=5,cooldown=75,shots=1,interval=0,charge=1.6,travel=.15,damage=4200,damageType="ion",x=78,z=14,muzzle=Vector3.new(0,12,-8)},
 {id="air",upgradeBase=1000,name="AC-130 AIR SUPPORT",machine="mech",boss=8,cooldown=100,shots=20,interval=.24,charge=1.2,travel=.45,damage=420,damageType="explosive",x=-78,z=-20,muzzle=Vector3.new(0,9,0)},
 {id="nuke",upgradeBase=1800,name="B-2 NUCLEAR STRIKE",machine="artillery",boss=12,cooldown=150,shots=1,interval=0,charge=4,travel=1.8,damage=24000,damageType="explosive",x=78,z=-18,muzzle=Vector3.new(0,9,0)},
}
function C.AirSupportFrame(plot,elapsed)
 local a=(plot-1)*math.pi/2+elapsed*.32;local pos=Vector3.new(math.sin(a)*105,108,math.cos(a)*105)
 return CFrame.lookAt(pos,pos+Vector3.new(math.cos(a),0,-math.sin(a)))*CFrame.Angles(0,0,-.16)
end
function C.BomberFrame(plot,elapsed,target)
 local a=(plot-1)*math.pi/2;local forward=Vector3.new(-math.sin(a),0,-math.cos(a))
 local pos=target-forward*(300-elapsed*75)+Vector3.new(0,170,0)
 return CFrame.lookAt(pos,pos+forward)
end
-- Auxiliary weapons share the gunship activation and cooldown, with independent cadence.
C.AirAuxiliary={
 {weapon="minigun",shots=60,interval=.075,offset=.1,travel=.12,multiplier=.1,damageType="kinetic",muzzle=Vector3.new(-7,-1.3,-5)},
 {weapon="rocket",shots=6,interval=.75,offset=.35,travel=.7,multiplier=1.5,damageType="explosive",muzzle=Vector3.new(-12,-1,-2)},
}
C.SupportById={};for _,a in ipairs(C.SupportAbilities) do C.SupportById[a.id]=a end
function C.SupportSalvo(id)
 local a=C.SupportById[id];local shots={}
 for i=0,a.shots-1 do table.insert(shots,{offset=i*a.interval,travel=a.travel,multiplier=1,damageType=a.damageType,weapon=id=="air" and "cannon" or id,muzzle=Vector3.new(-6,-1,2)}) end
 if id=="air" then for _,aux in ipairs(C.AirAuxiliary) do for i=0,aux.shots-1 do table.insert(shots,{offset=aux.offset+i*aux.interval,travel=aux.travel,multiplier=aux.multiplier,damageType=aux.damageType,weapon=aux.weapon,muzzle=aux.muzzle}) end end end
 table.sort(shots,function(x,y) return x.offset<y.offset end)
 return shots
end
function C.SupportUpgradeCost(d,id) return math.min(C.MaxValue,math.floor(C.SupportById[id].upgradeBase*1.35^math.min(d.supportLevels[id] or 0,80))) end
function C.SupportDamage(d,id) return C.SupportById[id].damage*(1+.25*(d.supportLevels[id] or 0))*C.DamageMultiplier(d) end
function C.InFactory(position)
 return position.Y>=-5 and position.Y<=50 and position.X>=-50 and position.X<=70 and position.Z>=-70 and position.Z<=57
end
C.ById = {}; for _,m in ipairs(C.Machines) do C.ById[m.id]=m end
C.Units = {
 {id="rifle",name="Rifleman",machine="barracks",damage=5,health=65,interval=1.1,speed=15,range=34,materials={cores=1},damageType="kinetic",build=5,scale=1},
 {id="heavy",name="Heavy gunner",machine="press",damage=13,health=145,interval=1.4,speed=12,range=43,materials={cores=2},damageType="thermal",build=8,scale=1.25},
 {id="tank",name="Siege tank",machine="vehicle",damage=44,health=430,interval=2.2,speed=10,range=55,materials={cores=4},damageType="explosive",build=12,scale=1.8},
 {id="drone",name="Repair drone",machine="reactor",damage=0,heal=22,power=12,health=125,interval=2.4,speed=18,range=58,materials={cores=3},build=14,scale=1},
 {id="mech",name="Assault walker",machine="mech",damage=80,health=720,interval=1.6,speed=12,range=48,materials={cores=6},damageType="plasma",build=16,scale=2.3},
 {id="rail",name="Rail crawler",machine="artillery",damage=240,health=360,interval=3.2,speed=9,range=70,materials={cores=8},damageType="ion",build=20,scale=2},
}
C.Materials={{id="cores",name="FUSION CORES",color=Color3.fromRGB(105,245,255)}}
C.BufferLimits={cores=C.MaxValue}
C.Salvage={credits={name="CREDIT CACHE",action="Collect credits",charges=3,seconds=35,rewards={credits=30},color=Color3.fromRGB(255,214,76)}}
C.Recipes={}
C.UnitById={};for _,u in ipairs(C.Units) do C.UnitById[u.id]=u end
C.Upgrades={
 {id="weapons",name="WEAPON CALIBRATION",description="+20% army & rifle damage per level",base=90},
 {id="armor",name="COMPOSITE ARMOR",description="+25% unit health per level",base=70},
 {id="production",name="ASSEMBLY AUTOMATION",description="Faster assembly per level",base=110},
}
C.UpgradeById={};for _,u in ipairs(C.Upgrades) do C.UpgradeById[u.id]=u end
C.Bosses={
 {name="IRON WARDEN",subtitle="SIEGE-CLASS AUTOMATON",color=Color3.fromRGB(255,102,53),attack="shockwave"},
 {name="OBSIDIAN REAVER",subtitle="ARMORED ASSAULT COLOSSUS",color=Color3.fromRGB(220,76,90),attack="barrage",model="ReaverBody"},
 {name="STORM SOVEREIGN",subtitle="ION-POWERED WAR ENGINE",color=Color3.fromRGB(87,191,255),attack="pulse",model="StormSovereign"},
 {name="VOID EXECUTOR",subtitle="EXTRADIMENSIONAL DESTROYER",color=Color3.fromRGB(177,113,255),attack="lance",model="VoidExecutor"},
}
C.BossIntel={
 shockwave={weapon="SEISMIC IMPACT",threat="A lethal shockwave sweeps the arena; every third attack targets you with missiles.",counter="Jump over seismic slams. Run out of missile circles. Every boss attack kills commanders in one hit.",support="Infantry absorb the impact at close range. Armor upgrades and repair drones keep the front line alive."},
 barrage={weapon="SIEGE BARRAGE",threat="Targeted missile circles appear around soldiers and commanders. The enraged Reaver marks an extra impact zone.",counter="Move out of the marked circles before impact. Jumping does not avoid missiles.",support="Multiple foundries spread the army across different approaches. Keep replacement lines running."},
 pulse={weapon="ION DISCHARGE",threat="The Sovereign alternates an outer danger ring with a blast through the center of the arena.",counter="Read the current floor pattern: move inward for the ring, then outward for the central blast. Jumping is ineffective.",support="A mixed formation places different unit types at different ranges, keeping part of your army firing."},
 lance={weapon="VOID LANCES",threat="Two rotating attack lanes cut across the battlefield. Their width increases when the Executor is enraged.",counter="Step sideways beyond the illuminated strips. The space between the lanes remains safe.",support="Long-range rail crawlers deliver heavy volleys while repair drones sustain nearby armored units."},
}
function C.UpgradeCost(d,id)
 local u=C.UpgradeById[id];local level=d.upgrades[id] or 0
 return math.min(C.MaxValue,math.floor(u.base*1.35^math.min(level,80)))
end
C.PrestigeTiers={
 {name="BRONZE",color=Color3.fromRGB(205,133,72)}, {name="SILVER",color=Color3.fromRGB(199,215,229)},
 {name="GOLD",color=Color3.fromRGB(255,202,64)}, {name="PLATINUM",color=Color3.fromRGB(169,249,224)},
 {name="DIAMOND",color=Color3.fromRGB(105,216,255)}, {name="DARK MATTER",color=Color3.fromRGB(174,92,255)},
}
C.Specialties={
 {id="arc_strider",name="Arc Strider",forge="TESLA WEAVERY",damage=28,health=320,interval=.65,speed=18,range=38,cores=2,build=7,damageType="plasma"},
 {id="siege_roller",name="Siege Roller",forge="KINETIC SPHERE PRESS",damage=110,health=1400,interval=1.5,speed=14,range=30,cores=3,build=11,damageType="explosive"},
 {id="sun_lance",name="Sun Lance",forge="HELIOS OPTICS LAB",damage=130,health=1050,interval=.8,speed=16,range=54,cores=4,build=13,damageType="ion"},
 {id="tempest_carrier",name="Tempest Carrier",forge="MISSILE TRAIN WORKS",damage=250,health=2300,interval=1.4,speed=12,range=62,cores=5,build=16,damageType="explosive"},
 {id="gravity_warden",name="Gravity Warden",forge="SINGULARITY CRUCIBLE",damage=470,health=2900,interval=2.1,speed=10,range=58,cores=7,build=19,damageType="plasma"},
 {id="dreadnought",name="Dreadnought",forge="MOBILE FORTRESS DOCK",damage=760,health=5200,interval=2.2,speed=9,range=68,cores=10,build=24,damageType="thermal"},
}
function C.MaxLevel(d,category) return (category=="engineering" and 20 or 10)+5*(d.prestige or 0) end
function C.PrestigeMultiplier(d) return math.min(C.MaxValue,1.5^math.min(d.prestige or 0,100)) end
function C.PrestigeTier(p) return C.PrestigeTiers[(math.max(1,p)-1)%#C.PrestigeTiers+1] end
-- Each prestige adds a separate assembler and unit; six archetypes repeat as higher Marks.
local prestigeDefs={}
function C.PrestigeDefinition(level)
 if type(level)~="number" or level%1~=0 or level<1 or level>100000 then return nil end
 if prestigeDefs[level] then return table.unpack(prestigeDefs[level]) end
 local index=(level-1)%#C.Specialties+1;local mark=1+math.floor((level-1)/#C.Specialties)
 local spec=C.Specialties[index];local tint=C.PrestigeTiers[index].color
 local machineId="prestige_"..level;local unitId="elite_"..level
 local machine={id=machineId,name=spec.forge.." MK "..mark,subtitle="Dedicated elite production • Prestige "..level,cost=math.min(C.MaxValue,500*level*1.25^math.min(mark-1,40)),requires="intake",boss=0,prestige=level,unit=unitId,x=(index-3.5)*32,y=8+(mark-1)*32,z=108,color=tint}
 machine.cost=math.floor(machine.cost)
 local unit=table.clone(spec);unit.id=unitId;unit.design=spec.id;unit.name=spec.name.." Mk "..mark;unit.machine=machineId;unit.prestige=level;unit.mark=mark;unit.color=tint;unit.eliteMultiplier=1.5^math.min(mark-1,30);unit.upgradeBase=math.floor(160*level);unit.materials={cores=spec.cores};unit.scale=1
 prestigeDefs[level]={machine,unit};rawset(C.ById,machineId,machine);rawset(C.UnitById,unitId,unit)
 return machine,unit
end
local function levelFromId(id,prefix)
 if type(id)~="string" then return nil end
 local number=tonumber(string.match(id,"^"..prefix.."([1-9]%d*)$"))
 if number and number<=100000 and prefix..number==id then return number end
end
setmetatable(C.ById,{__index=function(_,id) local n=levelFromId(id,"prestige_");if n then return C.PrestigeDefinition(n) end end})
setmetatable(C.UnitById,{__index=function(_,id) local n=levelFromId(id,"elite_");if n then local _,u=C.PrestigeDefinition(n);return u end end})
function C.MachinesFor(d,preview)
 local result=table.clone(C.Machines)
 for i=1,(d.prestige or 0)+(preview and 1 or 0) do local m=C.PrestigeDefinition(i);if m then table.insert(result,m) end end
 return result
end
function C.UnitsFor(d,preview)
 local result=table.clone(C.Units)
 for i=1,(d.prestige or 0)+(preview and 1 or 0) do local _,u=C.PrestigeDefinition(i);if u then table.insert(result,u) end end
 return result
end
function C.MachineUnlocked(d,m) return (d.prestige or 0)>=(m.prestige or 0) and d.bestBoss>=(m.boss or 0) end
function C.Specialty(d,id)
 local u=C.UnitById[id];if u and u.prestige and (d.prestige or 0)>=u.prestige then return u,u.mark end
 return nil,0
end
function C.SpecialtyMultiplier(d,u) return u.eliteMultiplier or 1 end
function C.UnitName(d,u) return u.name end
function C.DamageMultiplier(d)
 return (d.doubleDamage and 2 or 1)*C.PrestigeMultiplier(d)*(1+.2*d.upgrades.weapons)*(d.machines.command and d.bestBoss>=15 and 1.25 or 1)*(1+.05*math.floor(d.bestBoss/5))
end
function C.BuildTime(d,u) return u.build/((1+.12*d.upgrades.production)*(d.machines.reactor and d.bestBoss>=5 and 1.35 or 1)) end
C.UnitUpgradeBases={rifle=100,heavy=180,tank=300,drone=250,mech=500,rail=700}
function C.UnitUpgradeCost(d,id) return math.min(C.MaxValue,math.floor((C.UnitById[id].upgradeBase or C.UnitUpgradeBases[id])*1.35^math.min((d.unitLevels or {})[id] or 0,80))) end
function C.UnitDamage(d,u) return u.damage*C.SpecialtyMultiplier(d,u)*C.DamageMultiplier(d)*(1+.2*((d.unitLevels or {})[u.id] or 0)) end
function C.UnitHealth(d,u) return u.health*C.SpecialtyMultiplier(d,u)*(1+.25*d.upgrades.armor)*(1+.15*((d.unitLevels or {})[u.id] or 0)) end
function C.UnitHeal(d,u) return (u.heal or 0)*C.SpecialtyMultiplier(d,u)*(1+.2*((d.unitLevels or {})[u.id] or 0)) end
function C.UnitUnlocked(d,u) return C.MachineUnlocked(d,C.ById[u.machine]) end
C.DamageTypes={
 kinetic={name="KINETIC",color=Color3.fromRGB(255,223,120)},
 thermal={name="THERMAL",color=Color3.fromRGB(255,103,35)},
 explosive={name="EXPLOSIVE",color=Color3.fromRGB(255,191,51)},
 plasma={name="PLASMA",color=Color3.fromRGB(233,75,255)},
 ion={name="ION",color=Color3.fromRGB(65,231,255)},
}
-- Different armor profiles make mixed armies useful. Thermal shots also ignite a short burn.
C.Resistances={
 shockwave={kinetic=.8,explosive=1.25,thermal=1,plasma=1.1,ion=1.35},
 barrage={kinetic=.9,explosive=.75,thermal=1.25,plasma=1.1,ion=1.3},
 pulse={kinetic=1.1,explosive=1,thermal=.8,plasma=.75,ion=1.5},
 lance={kinetic=.85,explosive=1.15,thermal=1.1,plasma=1.4,ion=.8},
}
-- Boss-level combat growth is separate from loadout power: it cannot inflate its own scaling.
function C.BossScale(wave)
 return .7+.3*math.clamp(((wave or 1)-1)/9,0,1)
end
function C.BattleDamageMultiplier(wave)
 local n=math.clamp((wave or 1)-1,0,100000)
 return 1+.3*n+.025*n*n
end
function C.Power(d)
 -- Permanent prestige damage is deliberately excluded from boss health scaling.
 d=table.clone(d);d.prestige=0;d.doubleDamage=false
 local personal=0
 for _,weapon in ipairs(C.PersonalWeapons) do if d.bestBoss>=weapon.boss then personal=math.max(personal,C.PersonalDamage(d,weapon.id)/weapon.interval*.1) end end
 local result=math.max(5,personal)
 for _,u in ipairs(C.Units) do
  if C.UnitUnlocked(d,u) and d.machines[u.machine] then
   result+=(u.power or u.damage)/u.interval*C.DamageMultiplier(d)*(1+.2*((d.unitLevels or {})[u.id] or 0))*math.min(4,30/C.BuildTime(d,u))*(1+.04*d.upgrades.armor)
  end
 end
 return math.floor(result)
end
function C.BossHealth(wave,power,players)
 return require(script.Parent.BattleBalance).Health(wave,power,players or 1)
end
function C.BossDamage(wave)
 return math.min(C.MaxValue,math.floor(360*1.15^math.clamp(wave-1,0,200)+.5))
end
function C.Format(n)
 if n>=1e9 then return string.format("%.1fB",n/1e9) elseif n>=1e6 then return string.format("%.1fM",n/1e6) elseif n>=1e4 then return string.format("%.1fK",n/1e3) end
 return tostring(math.floor(n))
end
return C
