assert(game:GetService('RunService'):IsStudio())
local root=game.ServerScriptService.EpicBossBattleServer
local P=require(root.ProfileStore);local L=require(root.PurchaseLedger)
local store=game:GetService('DataStoreService'):GetDataStore('EpicBossBattle_QA_v1')
local token=game.HttpService:GenerateGUID(false);local profileKey='rp_'..token
local purchaseId='qa_'..token;local historyKey='123_'..purchaseId
local options=Instance.new('DataStoreGetOptions');options.UseCache=false
local history={GetAsync=function(_,key) return store:GetAsync(key,options) end,UpdateAsync=function(_,key,fn) return store:UpdateAsync(key,fn) end}
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
local ok,err=pcall(function()
 local profiles=P.new(store,'qa-receipt-'..token);local d=assert(profiles:Load(profileKey))
 local receipt={PlayerId=123,ProductId=3717534205,PurchaseId=purchaseId};local grants=0
 local function grant(staged) staged.credits+=500;grants+=1;return true end
 check('Cloud receipt acknowledged after delivery',L.new(history):Process(receipt,d,function() return profiles:Save(profileKey,d,false) end,grant))
 check('Cloud archive contains product',history:GetAsync(historyKey).productId==receipt.ProductId)
 check('Profile released after paid delivery',profiles:Save(profileKey,d,true))
 local nextSession=P.new(store,'qa-rejoin-'..token);local restored=assert(nextSession:Load(profileKey))
 check('Paid credits restored after rejoin',restored.credits==500)
 check('Archived receipt replay after rejoin is idempotent',L.new(history):Process(receipt,restored,function() return nextSession:Save(profileKey,restored,false) end,grant) and grants==1 and restored.credits==500)
 check('Rejoined profile released',nextSession:Save(profileKey,restored,true))
end)
local cleanedA=pcall(function() store:RemoveAsync(profileKey) end)
local cleanedB=pcall(function() store:RemoveAsync(historyKey) end)
assert(ok,tostring(err));assert(cleanedA and cleanedB,'QA cleanup failed')
return {passed=true,count=#checks,checks=checks,cleaned=true,namespace='EpicBossBattle_QA_v1'}
