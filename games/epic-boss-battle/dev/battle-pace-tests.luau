local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local B=require(game.ReplicatedStorage.EpicBossBattle.BattleBalance)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local function simulate(d,wave,players,seed)
 local boss=C.Bosses[(wave-1)%4+1];local armor=C.Resistances[boss.attack];local scale=C.BattleDamageMultiplier(wave);local events={};local weapon;local best=0
 for _,w in ipairs(C.PersonalWeapons) do if d.bestBoss>=w.boss then local dps=C.PersonalDamage(d,w.id)/w.interval*armor[w.damageType];if dps>best then best=dps;weapon=w end end end
 local function shot(t,damage,kind,tick) if t>=0 and t<=220 then table.insert(events,{t=t,damage=damage*armor[kind]*scale,tick=tick}) end end
 for player=1,players do
  for t=0,220,weapon.interval do if (t+(player-1)*.81)%10<6.5 then shot(t,C.PersonalDamage(d,weapon.id),weapon.damageType) end end
  for index,u in ipairs(C.Units) do if d.machines[u.machine] and C.UnitUnlocked(d,u) and u.damage>0 then
   local build=C.BuildTime(d,u)
   for birth=-25+(index*.71)%build,220,build do
    for t=birth,birth+25,u.interval do if (t+index*1.37)%10<6.5 then shot(t,C.UnitDamage(d,u),u.damageType) end end
   end
   if u.damageType=='thermal' then for t=1,220 do shot(t,C.UnitDamage(d,u)*.2,'thermal',true) end end
  end end
  for _,a in ipairs(C.SupportAbilities) do if d.machines[a.machine] and d.bestBoss>=a.boss then
   for cast=0,220,a.cooldown do for _,round in ipairs(C.SupportSalvo(a.id)) do shot(cast+a.charge+round.travel+round.offset,C.SupportDamage(d,a.id)*round.multiplier,round.damageType) end end
  end end
 end
 table.sort(events,function(a,b) return a.t<b.t end)
 local rng=Random.new(seed);local health=C.BossHealth(wave,C.Power(d)*players,players)
 for _,e in ipairs(events) do health-=e.damage*(not e.tick and rng:NextNumber()<C.CriticalChance and C.CriticalMultiplier or 1);if health<=0 then return math.floor(e.t*10+.5)/10 end end
 return 220
end
local results={};local minTime=math.huge;local maxTime=0
for _,wave in ipairs({1,2,3,4,5,6,7,8,9,12,13,16,20,30,50,100}) do
 local d=B.Reference(wave)
 for _,players in ipairs({1,2,4}) do
  local total=0;for seed=1,4 do total+=simulate(d,wave,players,seed*113+wave) end;local mean=total/4
  table.insert(results,{wave=wave,players=players,seconds=mean,damageScale=C.BattleDamageMultiplier(wave),health=C.BossHealth(wave,C.Power(d)*players,players)})
  minTime=math.min(minTime,mean);maxTime=math.max(maxTime,mean)
  check('wave '..wave..' / '..players..' commanders average 90–120 seconds',mean>=90 and mean<=120)
 end
end
local d=B.Reference(7);local stronger=P.Normalize(d);stronger.upgrades.weapons+=2;stronger.weaponLevels.ion+=2
check('upgrades shorten fights despite power adjustment',simulate(stronger,7,1,113)<simulate(d,7,1,113))
check('damage scales to 3.7x at boss seven',math.abs(C.BattleDamageMultiplier(7)-3.7)<.0001)
check('extreme health remains finite and bounded',C.BossHealth(100000,1e15,4)<=C.MaxValue)
check('damage grows monotonically',C.BattleDamageMultiplier(100)>C.BattleDamageMultiplier(20) and C.BattleDamageMultiplier(20)>C.BattleDamageMultiplier(7))
return {passed=true,count=#checks,checks=checks,results=results,minMeanSeconds=minTime,maxMeanSeconds=maxTime,assumptions='65% firing uptime; expected milestone gear; 25-second unit combat life; support used on cooldown. No forced kill timer.'}
