local C=require(script.Parent.Config)
local P={}
P.DailyRewards={250,400,650,1000,1500,2200,3500}
P.Achievements={
 {id="first_hit",name="First Contact",stat="damage",goal=1,reward=100,icon="rifle"},
 {id="first_factory",name="Industrialist",stat="machinesBought",goal=1,reward=200,icon="production"},
 {id="boss_1",name="Giant Slayer",stat="bossKills",goal=1,reward=300,icon="home"},
 {id="boss_10",name="Unstoppable",stat="bossKills",goal=10,reward=1500,icon="home"},
 {id="boss_50",name="Planetary Defender",stat="bossKills",goal=50,reward=6000,icon="home"},
 {id="army_100",name="War Factory",stat="unitsProduced",goal=100,reward=750,icon="production"},
 {id="army_1000",name="Endless Reinforcements",stat="unitsProduced",goal=1000,reward=4000,icon="production"},
 {id="damage_1m",name="Heavy Hitter",stat="damage",goal=1000000,reward=2500,icon="ion"},
 {id="caches_25",name="Scavenger",stat="cachesCollected",goal=25,reward=1000,icon="home"},
 {id="mutant",name="Anomaly Detected",stat="mutantsProduced",goal=1,reward=1500,icon="weapon_ion"},
 {id="streak_7",name="Seven-Day Commander",stat="bestStreak",goal=7,reward=2500,icon="home"},
 {id="prestige",name="Ascension",stat="prestige",goal=1,reward=5000,icon="ion"},
}
P.ById={};for _,a in ipairs(P.Achievements) do P.ById[a.id]=a end
function P.Value(d,key)
 if key=="bestStreak" then return d.daily.bestStreak end
 return d[key] or d.stats[key] or 0
end
function P.Earn(d)
 local earned={}
 for _,a in ipairs(P.Achievements) do if not d.achievements[a.id] and P.Value(d,a.stat)>=a.goal then d.achievements[a.id]="earned";table.insert(earned,a) end end
 return earned
end
function P.Login(d,now)
 local day=math.floor(now/86400);local daily=d.daily
 if day>daily.lastLoginDay then
  daily.streak=daily.lastLoginDay==day-1 and daily.streak+1 or 1
  daily.lastLoginDay=day;daily.bestStreak=math.max(daily.bestStreak,daily.streak)
 end
end
function P.Daily(d,now)
 local day=math.floor(now/86400);local slot=(math.max(1,d.daily.streak)-1)%7+1
 return {available=d.daily.lastLoginDay==day and d.daily.lastClaimDay<day,slot=slot,reward=P.DailyRewards[slot],nextAt=(day+1)*86400}
end
function P.ClaimDaily(d,now)
 P.Login(d,now);local state=P.Daily(d,now)
 if not state.available then return false end
 d.daily.lastClaimDay=math.floor(now/86400);d.credits=math.min(C.MaxValue,d.credits+state.reward);return true
end
function P.ClaimAchievement(d,id)
 local a=type(id)=="string" and P.ById[id]
 if not a or d.achievements[id]~="earned" then return false end
 d.achievements[id]="claimed";d.credits=math.min(C.MaxValue,d.credits+a.reward);return true
end
function P.Requirements(d)
 local done,total=0,0;local groups={}
 local function group(name,defs,levels,cap)
  local count=0
  for _,def in ipairs(defs) do if levels[def.id] and (not cap or levels[def.id]>=cap) then count+=1 end end
  groups[#groups+1]={name=name,done=count,total=#defs};done+=count;total+=#defs
 end
 group("Machines",C.MachinesFor(d),d.machines)
 group("Engineering",C.Upgrades,d.upgrades,C.MaxLevel(d,"engineering"))
 group("Unit training",C.UnitsFor(d),d.unitLevels,C.MaxLevel(d))
 group("Personal arsenal",C.PersonalWeapons,d.weaponLevels,C.MaxLevel(d))
 group("Support abilities",C.SupportAbilities,d.supportLevels,C.MaxLevel(d))
 return {ready=done==total and d.bestBoss>=15,done=done,total=total,groups=groups}
end
return P
