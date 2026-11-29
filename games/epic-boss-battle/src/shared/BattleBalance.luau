-- Tuning model, not a fight timer: upgrades, dodging, army survival and support use still matter.
local C=require(script.Parent.Config)
local B={TargetSeconds=110,PlayerUptime=.65,ArmyLifetime=25,ArmyUptime=.65}
function B.Reference(wave)
 local best=math.max(0,wave-1);local level=math.min(10,math.floor(best/3))
 local d={bestBoss=best,machines={intake=true},upgrades={weapons=math.min(12,level),armor=math.min(12,level),production=math.min(12,level)},weaponLevels={},unitLevels={},supportLevels={},productionEnabled={}}
 for _,m in ipairs(C.Machines) do if wave>1 and (m.boss or 0)<=best then d.machines[m.id]=true end end
 for _,w in ipairs(C.PersonalWeapons) do d.weaponLevels[w.id]=level end
 for _,u in ipairs(C.Units) do d.unitLevels[u.id]=math.min(8,math.floor(best/6));d.productionEnabled[u.id]=true end
 for _,a in ipairs(C.SupportAbilities) do d.supportLevels[a.id]=math.min(8,math.floor(best/6)) end
 return d
end
function B.Estimate(d,wave)
 local armor=C.Resistances[C.Bosses[(wave-1)%#C.Bosses+1].attack]
 local crit=1+C.CriticalChance*(C.CriticalMultiplier-1)
 local personal=0;local army=0;local support=0
 for _,w in ipairs(C.PersonalWeapons) do if d.bestBoss>=w.boss then
  personal=math.max(personal,C.PersonalDamage(d,w.id)/w.interval*armor[w.damageType]*crit*B.PlayerUptime)
 end end
 for _,u in ipairs(C.Units) do if d.machines[u.machine] and C.UnitUnlocked(d,u) and d.productionEnabled[u.id]~=false and u.damage>0 then
  -- An estimated combat population from build cadence and survival, never a deployment limit.
  local population=B.ArmyLifetime/C.BuildTime(d,u)
  army+=population*C.UnitDamage(d,u)/u.interval*armor[u.damageType]*crit*B.ArmyUptime
  if u.damageType=="thermal" then army+=C.UnitDamage(d,u)*.2*armor.thermal end
 end end
 for _,a in ipairs(C.SupportAbilities) do if d.machines[a.machine] and d.bestBoss>=a.boss then
  local casts=1+math.floor((B.TargetSeconds-a.charge-a.travel-a.shots*a.interval)/a.cooldown)
  for _,round in ipairs(C.SupportSalvo(a.id)) do support+=C.SupportDamage(d,a.id)*round.multiplier*casts/B.TargetSeconds*armor[round.damageType]*crit end
 end end
 return {personal=personal,army=army,support=support,total=personal+army+support}
end
local cached={}
function B.Health(wave,power,players)
 wave=math.clamp(math.floor(wave),1,100000);players=math.clamp(players,1,C.MaxPlayers)
 local reference=cached[wave]
 if not reference then
  local d=B.Reference(wave);reference={power=C.Power(d),dps=B.Estimate(d,wave).total}
  -- Only the active/recent wave needs caching, not an unbounded history.
  cached={[wave]=reference}
 end
 local gear=math.max(.1,power/players)/math.max(1,reference.power)
 local health=reference.dps*C.BattleDamageMultiplier(wave)*B.TargetSeconds*gear^.62*players^.93
 return math.clamp(math.floor(health),1,C.MaxValue)
end
return B
