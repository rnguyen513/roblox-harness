-- Atomic profile loading, exclusive session leases and offline credit.
-- The store and clock are injectable so the production path is tested without player data.
local C=require(game:GetService("ReplicatedStorage").Prism.Config)
local D=require(game.ReplicatedStorage.Prism.Development)
local P={};P.__index=P
P.LeaseSeconds=180
local function number(value,fallback,limit)
 if type(value)~="number" or value~=value or math.abs(value)==math.huge then return fallback end
 return math.clamp(math.floor(value),0,limit)
end
function P.Normalize(raw)
 raw=type(raw)=="table" and raw or {}
 local d={schema=4,tutorialSeen=raw.tutorialSeen==true,cash=number(raw.cash,C.StartCash,C.MaxCash),count=number(raw.count,0,#C.Items),prestige=number(raw.prestige,0,1000000),hosted=number(raw.hosted,0,1e12),lastSeen=number(raw.lastSeen,0,1e12),rounds=number(raw.rounds,0,1e12),mastery={},masteryXP={},goals={},structures={},decorations={},secrets={},theme=math.max(1,number(raw.theme,1,4))}
 for _,def in ipairs(D.Structures) do
  if type(raw.structures)=='table' and raw.structures[def.id]==true then d.structures[def.id]=true end
 end
 -- Existing palaces keep access to every attraction when the four-floor layout migrates.
 if type(raw.schema)=="number" and raw.schema<4 then for _,def in ipairs(D.Structures) do d.structures[def.id]=true end end
 for _,def in ipairs(D.Decorations) do if type(raw.decorations)=='table' and raw.decorations[def.id]==true then d.decorations[def.id]=true end end
 for i=1,5 do local id=tostring(i);if type(raw.secrets)=='table' and raw.secrets[id]==true then d.secrets[id]=true end end
 -- Repair missing dependencies without removing any legitimately saved unlock.
 local function dependencies(id)
  local def=D.ById[id];if def and def.requires then d.structures[def.requires]=true;dependencies(def.requires) end
 end
 for id in pairs(d.structures) do dependencies(id) end
 for i=1,d.count do local id=D.Required(C.Items[i]);d.structures[id]=true;dependencies(id) end
 for _,item in ipairs(C.Items) do
  local id=item.id;d.mastery[id]=number(type(raw.mastery)=="table" and raw.mastery[id],0,3)
  local preserved=C.MasteryThresholds[d.mastery[id]] or 0
  d.masteryXP[id]=math.max(preserved,number(type(raw.masteryXP)=="table" and raw.masteryXP[id],0,1e9))
 end
 if type(raw.goals)=="table" then for k,v in pairs(raw.goals) do if type(k)=="string" and v==true then d.goals[k]=true end end end
 return d
end
function P.Pack(d,now)
 local packed=P.Normalize(d);packed.lastSeen=now
 return packed
end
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
  local lock=type(raw)=="table" and raw.lock
  if lock and lock.owner~=self.session and (lock.expires or 0)>now then return nil end
  -- An ambiguous successful write retried by this session must not grant offline income twice.
  if lock and lock.owner==self.session then return raw end
  local d=P.Normalize(raw)
  local elapsed=d.lastSeen>0 and math.max(0,now-d.lastSeen) or 0
  local earned=math.min(C.MaxCash-d.cash,math.floor(C.Income(d.count,d.prestige)*C.OfflineMultiplier(d.prestige)*elapsed))
  d.cash+=earned;d.lastSeen=now
  d.offlineReceipt={amount=earned,seconds=elapsed,rate=C.Income(d.count,d.prestige)*C.OfflineMultiplier(d.prestige)}
  d.lock={owner=self.session,expires=now+P.LeaseSeconds}
  return d
 end)
 if not ok then return nil,"unavailable",value end
 if type(value)~="table" or not value.lock or value.lock.owner~=self.session then return nil,"locked" end
 local d=P.Normalize(value);local receipt=value.offlineReceipt or {amount=0,seconds=0,rate=0}
 self.held[key]=now+P.LeaseSeconds
 return d,nil,receipt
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
 self.held[key]=release and nil or now+P.LeaseSeconds
 return true
end
function P:Healthy(key) return self.held[key] and self.held[key]-self.clock()>15 end
return P
