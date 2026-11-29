-- Atomic session leases; no offline production or credit. Injectable store for testing.
local C=require(game:GetService("ReplicatedStorage").EpicBossBattle.Config)
local Shop=require(game.ReplicatedStorage.EpicBossBattle.Shop)
local Progression=require(game.ReplicatedStorage.EpicBossBattle.Progression)
local P={};P.__index=P
P.LeaseSeconds=180
local function number(value,fallback,limit)
 if type(value)~="number" or value~=value or math.abs(value)==math.huge then return fallback end
 return math.clamp(math.floor(value),0,limit)
end
local function progress(value)
 if type(value)~="number" or value~=value or math.abs(value)==math.huge then return 0 end
 return math.clamp(value,0,600)
end
function P.Normalize(raw)
 raw=type(raw)=="table" and raw or {}
 local d={schema=3,doubleDamage=raw.doubleDamage==true,paidCreditReserve=number(raw.paidCreditReserve,0,9e15),receiptJournal={},prestige=number(raw.prestige,0,100000),credits=number(raw.credits,C.StartCredits,C.MaxValue),
 bestBoss=number(raw.bestBoss,0,100000),bossKills=number(raw.bossKills,0,C.MaxValue),damage=number(raw.damage,0,C.MaxValue),
 pendingCores=number(raw.pendingCores,0,C.MaxValue),coreCreditRemainder=number(raw.coreCreditRemainder,0,9),hintsSeen={},supportReadyAt={},supportLevels={},unitLevels={},weaponLevels={},weapon="rifle",machines={intake=true},upgrades={},materials={},processing={},jobs={},productionEnabled={},tutorialSeen=raw.tutorialSeen==true,settings={reducedMotion=type(raw.settings)=="table" and raw.settings.reducedMotion==true,sound=not (type(raw.settings)=="table" and raw.settings.sound==false)}}
 if type(raw.receiptJournal)=="table" then for id,receipt in pairs(raw.receiptJournal) do
  if type(id)=="string" and #id>0 and #id<=128 and type(receipt)=="table" then
   local productId=number(receipt.productId,0,9e15);if productId>0 then d.receiptJournal[id]={productId=productId} end
  end
 end end
 local intent=type(raw.paidIntent)=="table" and raw.paidIntent
 if intent and type(intent.id)=="string" and type(intent.kind)=="string" and type(intent.token)=="string" and #intent.token<=64 and Shop.ByKey[intent.key] then
  d.paidIntent={toMax=intent.toMax==true,targetLevel=type(intent.targetLevel)=="number" and number(intent.targetLevel,0,1e6) or nil,id=intent.id,kind=intent.kind,token=intent.token,key=intent.key,cost=number(intent.cost,0,9e18),level=number(intent.level,0,1e6),prestige=number(intent.prestige,0,100000),createdAt=number(intent.createdAt,0,4102444800)}
 end
 d.daily={};local daily=type(raw.daily)=="table" and raw.daily or {}
 for _,key in ipairs({"streak","bestStreak"}) do d.daily[key]=number(daily[key],0,C.MaxValue) end
 for _,key in ipairs({"lastLoginDay","lastClaimDay"}) do d.daily[key]=number(daily[key],0,10000000) end
 d.stats={};for _,key in ipairs({"unitsProduced","mutantsProduced","cachesCollected","machinesBought"}) do d.stats[key]=number(type(raw.stats)=="table" and raw.stats[key],0,C.MaxValue) end
 d.achievements={};for _,a in ipairs(Progression.Achievements) do
  local v=type(raw.achievements)=="table" and raw.achievements[a.id]
  if v=="earned" or v=="claimed" then d.achievements[a.id]=v end
 end
 for _,material in ipairs(C.Materials) do d.materials[material.id]=number(type(raw.materials)=="table" and raw.materials[material.id],0,C.MaxValue) end
 for _,recipe in ipairs(C.Recipes) do d.processing[recipe.id]=progress(type(raw.processing)=="table" and raw.processing[recipe.id]) end
 for _,unit in ipairs(C.Units) do
  d.unitLevels[unit.id]=number(type(raw.unitLevels)=="table" and raw.unitLevels[unit.id],0,C.MaxLevel(d))
  d.processing[unit.id]=progress(type(raw.processing)=="table" and raw.processing[unit.id])
  d.productionEnabled[unit.id]=not (type(raw.productionEnabled)=="table" and raw.productionEnabled[unit.id]==false)
 end
 for id,owned in pairs(type(raw.machines)=="table" and raw.machines or {}) do
  local m=C.ById[id];if m and owned==true and (m.prestige or 0)<=d.prestige then d.machines[id]=true end
 end
 local eliteIds={}
 for _,field in ipairs({"unitLevels","processing","jobs","productionEnabled"}) do for id in pairs(type(raw[field])=="table" and raw[field] or {}) do
  local u=C.UnitById[id];if u and u.prestige and u.prestige<=d.prestige then eliteIds[id]=true end
 end end
 for id in pairs(d.machines) do local m=C.ById[id];if m.unit then eliteIds[m.unit]=true end end
 for id in pairs(eliteIds) do
  d.unitLevels[id]=number(type(raw.unitLevels)=="table" and raw.unitLevels[id],0,C.MaxLevel(d))
  d.processing[id]=progress(type(raw.processing)=="table" and raw.processing[id])
  d.productionEnabled[id]=not(type(raw.productionEnabled)=="table" and raw.productionEnabled[id]==false)
 end
 if raw.schema==3 and type(raw.jobs)=="table" then
  for id in pairs(d.processing) do d.jobs[id]=raw.jobs[id]==true or nil end
 else for id in pairs(d.processing) do d.processing[id]=0 end end
 for kind in pairs(C.HintKeys) do d.hintsSeen[kind]=type(raw.hintsSeen)=="table" and raw.hintsSeen[kind]==true or nil end
 for _,ability in ipairs(C.SupportAbilities) do d.supportReadyAt[ability.id]=number(type(raw.supportReadyAt)=="table" and raw.supportReadyAt[ability.id],0,4102444800) end
 for _,ability in ipairs(C.SupportAbilities) do d.supportLevels[ability.id]=number(type(raw.supportLevels)=="table" and raw.supportLevels[ability.id],0,C.MaxLevel(d)) end
 for _,weapon in ipairs(C.PersonalWeapons) do d.weaponLevels[weapon.id]=number(type(raw.weaponLevels)=="table" and raw.weaponLevels[weapon.id],0,C.MaxLevel(d)) end
 if type(raw.weapon)=="string" and C.WeaponById[raw.weapon] and d.bestBoss>=C.WeaponById[raw.weapon].boss then d.weapon=raw.weapon end
 local function repair(id)
  local m=C.ById[id];if m and m.requires then d.machines[m.requires]=true;repair(m.requires) end
 end
 for id in pairs(d.machines) do repair(id) end
 if type(raw.stats)~="table" or raw.stats.machinesBought==nil then
  local owned=0;for id in pairs(d.machines) do if id~="intake" then owned+=1 end end
  d.stats.machinesBought=owned
 end
 for _,u in ipairs(C.Upgrades) do d.upgrades[u.id]=number(type(raw.upgrades)=="table" and raw.upgrades[u.id],0,C.MaxLevel(d,"engineering")) end
 return d
end
function P.Pack(d,now) local packed=P.Normalize(d);packed.lastSeen=now;return packed end
function P.new(store,session,clock,waiter)
 return setmetatable({store=store,session=session,clock=clock or os.time,waiter=waiter or task.wait,busy={},held={},serial=0},P)
end
function P:_update(key,callback)
 local lastError
 for attempt=1,4 do
  local ok,value=pcall(function() return self.store:UpdateAsync(key,callback) end)
  if ok then return true,value end
  lastError=value
  if attempt<4 then self.waiter(2^(attempt-1)+math.random()*.25) end
 end
 return false,tostring(lastError)
end
function P:Load(key)
 local now=self.clock()
 local ok,value=self:_update(key,function(raw)
  local lock=type(raw)=="table" and type(raw.lock)=="table" and raw.lock
  if lock and lock.owner~=self.session and (lock.expires or 0)>now then return nil end
  -- An ambiguous successful acquisition retried by this session retains the original profile.
  if lock and lock.owner==self.session then return raw end
  local d=P.Normalize(raw)
  d.lock={owner=self.session,expires=now+P.LeaseSeconds}
  return d
 end)
 if not ok then return nil,"unavailable",value end
 if type(value)~="table" or not value.lock or value.lock.owner~=self.session then return nil,"locked" end
 local d=P.Normalize(value)
 self.held[key]=now+P.LeaseSeconds
 return d
end
function P:Save(key,d,release)
 while self.busy[key] do self.waiter(.05) end
 if not self.held[key] then return false,"released" end
 self.busy[key]=true
 local now=self.clock();local snapshot=P.Pack(d,now)
 self.serial+=1;local writeId=self.session..":"..self.serial;snapshot.lastWrite=writeId
 local ok,value=self:_update(key,function(raw)
  if type(raw)=="table" and raw.lastWrite==writeId then return raw end
  if type(raw)~="table" or not raw.lock or raw.lock.owner~=self.session then return nil end
  -- Never replace a lease that this process has already lost.
  if raw.lock.expires<=now then return nil end
  snapshot.lock=not release and {owner=self.session,expires=now+P.LeaseSeconds} or nil
  return snapshot
 end)
 self.busy[key]=nil
 if not ok then return false,"unavailable" end
 if not value then self.held[key]=nil;return false,"lost" end
 if release then self.held[key]=nil else self.held[key]=now+P.LeaseSeconds end
 return true
end
function P:Healthy(key) return self.held[key] and self.held[key]-self.clock()>15 end
return P
