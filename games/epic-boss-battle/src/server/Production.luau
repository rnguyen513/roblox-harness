-- Inputs are consumed when a job starts; its paid progress survives reconnects.
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local F={}
function F.Stock(d,id) return d.materials[id] or 0 end
function F.Available(d,recipe)
 for id,amount in pairs(recipe) do if F.Stock(d,id)<amount then return false,id end end
 return true
end
function F.CanSpend(d,recipe,reserved)
 for id,amount in pairs(recipe) do if F.Stock(d,id)-amount<((reserved or {})[id] or 0) then return false end end
 return true
end
function F.Take(d,recipe)
 for id,amount in pairs(recipe) do d.materials[id]-=amount end
end
function F.UnitRecipe(def) return table.clone(def.materials) end
function F.Advance(d,id,recipe,dt,duration)
 local started=false
 if not d.jobs[id] then
  if not F.Available(d,recipe) then return false,false end
  F.Take(d,recipe);d.jobs[id]=true;d.processing[id]=0;started=true
 end
 d.processing[id]=math.min(duration,(d.processing[id] or 0)+dt)
 if d.processing[id]>=duration then d.processing[id]=0;d.jobs[id]=nil;return true,started end
 return false,started
end
-- Pending drops are durable. Runtime flight timers restart on rejoin without duplicating cores.
function F.DeliverCores(d,flights,dt,now)
 local dropped=0;local delivered=0
 for i=#flights,1,-1 do if now>=flights[i] then
  table.remove(flights,i);d.pendingCores-=1;d.materials.cores=math.min(C.MaxValue,d.materials.cores+1);delivered+=1
 end end
 flights.clock=(flights.clock or 0)+dt
 while flights.clock>=.045 and d.pendingCores>#flights and #flights<64 do
  flights.clock-=.045;table.insert(flights,now+C.CoreDropSeconds);dropped+=1
 end
 flights.clock=math.min(flights.clock,.045)
 return dropped,delivered
end
function F.Status(d,armyCount,counts)
 local result={};counts=counts or {}
 for _,r in ipairs(C.Recipes) do if d.machines[r.id] then
  local available,missing=F.Available(d,r.takes);local full=false
  for id,amount in pairs(r.gives) do if d.materials[id]+amount>C.BufferLimits[id]*(1+.15*d.upgrades.production) then full=true end end
  result[r.id]={progress=math.clamp((d.processing[r.id] or 0)/(r.seconds/(1+.08*d.upgrades.production)),0,1),status=d.bestBoss<(C.ById[r.id].boss or 0) and "BOSS LOCKED" or full and "BUFFER FULL" or (d.jobs[r.id] or available) and "PROCESSING" or "NEEDS "..string.upper(missing or "FUSION CORES")}
 end end
 for _,u in ipairs(C.UnitsFor(d)) do if d.machines[u.machine] then
  local available,missing=F.Available(d,F.UnitRecipe(u));local count=counts[u.id] or 0
  local status=not C.UnitUnlocked(d,u) and "LOCKED" or d.productionEnabled[u.id]==false and "ASSEMBLY PAUSED" or armyCount>=C.UnitLimit and "ARMY FULL" or not (d.jobs[u.id] or available) and "NEEDS "..string.upper(missing or "FUSION CORES") or "ASSEMBLING"
  result[u.id]={progress=math.clamp((d.processing[u.id] or 0)/C.BuildTime(d,u),0,1),status=status,count=count}
 end end
 return result
end
return F
