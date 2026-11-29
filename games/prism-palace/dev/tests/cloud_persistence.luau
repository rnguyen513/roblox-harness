-- Uses only a disposable QA datastore. Never reads or mutates production player keys.
local Http=game:GetService("HttpService")
local P=require(game.ServerScriptService.PrismServer.ProfileStore)
local ds=game:GetService("DataStoreService"):GetDataStore("PrismPalace_QA_v2")
local key="verification_"..Http:GenerateGUID(false)
local checks={}
local function check(name,truth) assert(truth,name);table.insert(checks,name) end
local ok,result=pcall(function()
 local now=os.time()
 local first=P.new(ds,"qa-first-"..key,function() return now end)
 local d,reason=first:Load(key);assert(d,reason)
 d.cash=314;d.count=3;d.theme=3;d.prestige=1;d.mastery.slots=3;d.goals.firstgame=true;d.rounds=7
 check("cloud save with three owned attractions",first:Save(key,d,false))
 local collision=P.new(ds,"qa-competing-"..key,function() return now end)
 local denied,why=collision:Load(key)
 check("real UpdateAsync rejects simultaneous cloud ownership",denied==nil and why=="locked")
 check("cloud departure releases session lock",first:Save(key,d,true))
 local later=now+3600
 local second=P.new(ds,"qa-second-"..key,function() return later end)
 local restored,err,receipt=second:Load(key);assert(restored,err)
 -- 5+9+18 = 32; prestige 1 gives 40/sec; offline earns 10/sec.
 check("rejoin restores buildings, cash, prestige, mastery and goals",restored.count==3 and restored.theme==3 and restored.prestige==1 and restored.mastery.slots==3 and restored.goals.firstgame and restored.rounds==7)
 check("one hour away credits exactly 36000 at 25 percent",receipt.amount==36000 and restored.cash==36314 and receipt.seconds==3600)
 local again=second:Load(key)
 check("cloud duplicate reconnect does not duplicate offline credit",again.cash==36314)
 check("cloud final release succeeds",second:Save(key,restored,true))
 return {passed=#checks,checks=checks,offlineAmount=receipt.amount,restoredCash=restored.cash,placeId=game.PlaceId,universeId=game.GameId,namespace="PrismPalace_QA_v2",key=key}
end)
local deleted,deleteError=pcall(function() ds:RemoveAsync(key) end)
assert(ok,tostring(result))
assert(deleted,"QA record cleanup failed: "..tostring(deleteError))
result.testRecordRemoved=true
return result
