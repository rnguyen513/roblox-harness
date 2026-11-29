local Marketplace=game:GetService("MarketplaceService")
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Shared=game.ReplicatedStorage.EpicBossBattle
local C=require(Shared.Config)
local Shop=require(Shared.Shop)
local Ledger=require(script.Parent.PurchaseLedger)
local Commerce={};Commerce.__index=Commerce
function Commerce.new(gameplay)
 local history
 if RunService:IsStudio() then
  local values={};history={GetAsync=function(_,key) return values[key] end,UpdateAsync=function(_,key,fn) values[key]=fn(values[key]);return values[key] end}
 else
  local store=game:GetService("DataStoreService"):GetDataStore("EpicBossBattle_PurchaseHistory_v1")
  local options=Instance.new("DataStoreGetOptions");options.UseCache=false
  history={GetAsync=function(_,key) return store:GetAsync(key,options) end,UpdateAsync=function(_,key,fn) return store:UpdateAsync(key,fn) end}
 end
 local self=setmetatable({game=gameplay,ledger=Ledger.new(history)},Commerce)
 Marketplace.ProcessReceipt=function(receipt) return self:Receipt(receipt) end
 Marketplace.PromptGamePassPurchaseFinished:Connect(function(p,id,purchased)
  if id~=Shop.Catalog.DamagePassId then return end
  if purchased then self:RefreshPass(p) end
  local s=gameplay.sessions[p];if s then s.purchasePrompt=nil;gameplay:State(p) end
 end)
 Marketplace.PromptProductPurchaseFinished:Connect(function(userId,id,purchased)
  local p=Players:GetPlayerByUserId(userId);local s=p and gameplay.sessions[p]
  if not s or not s.purchasePrompt or s.purchasePrompt.productId~=id then return end
  if not purchased then
   -- Cancellation never grants currency; only ProcessReceipt can do that.
   if s.data.paidIntent and s.data.paidIntent.token==s.purchasePrompt.token then s.data.paidIntent=nil end
   s.purchasePrompt=nil;gameplay:State(p)
  end
 end)
 return self
end
-- Verified owner of Epic Boss Battle. Never trust a client/profile creator flag.
function Commerce:IsCreator(p)
 return game.GameId==10769834171 and p.UserId==8704762681
end
function Commerce:GrantCreator(p,product,quote)
 local g=self.game;local s=g.sessions[p]
 if not self:IsCreator(p) or not s or not g:Healthy(s) or s.receiptBusy then return false end
 if quote then
  if not Shop.ApplyUpgrade(s.data,quote,true) then return false end
  g:RefreshPaidFactory(p,s)
 elseif product then
  if s.data.credits+product.credits>C.MaxValue or s.data.paidCreditReserve>0 then g:Notice(p,"Spend some credits before claiming more.");return false end
  Shop.Deposit(s.data,product.credits)
 else s.data.doubleDamage=true end
 s.receiptBusy=true
 local saved=g:Save(p,false)
 s.receiptBusy=nil
 if g.sessions[p]==s then
  g:State(p)
  g:Notice(p,saved and (quote and "CREATOR • FREE UPGRADE" or product and "CREATOR • +"..C.Format(product.credits).." CREDITS" or "CREATOR • PERMANENT 2× DAMAGE") or "Creator reward granted. Saving will retry.")
 end
 return true
end
function Commerce:RefreshPass(p)
 local g=self.game;local s=g.sessions[p]
 if not s then return end
 if self:IsCreator(p) then if not s.data.doubleDamage then self:GrantCreator(p) end;return end
 if Shop.Catalog.DamagePassId<=0 then return end
 local ok,owned=pcall(function() return Marketplace:UserOwnsGamePassAsync(p.UserId,Shop.Catalog.DamagePassId) end)
 if ok and g.sessions[p]==s and owned and g:Healthy(s) then s.data.doubleDamage=true;g:State(p);g:Save(p,false) end
end
function Commerce:Prompt(p,arg)
 local g=self.game;local s=g.sessions[p]
 if not s or not g:Healthy(s) or type(arg)~="table" or not g:Cooldown(s,"shop",1) then return false end
 if s.purchasePrompt or s.receiptBusy then g:Notice(p,"Finish the current purchase first.");return false end
 if arg.kind=="damagePass" then
  if self:IsCreator(p) then return not s.data.doubleDamage and self:GrantCreator(p) or false end
  self:RefreshPass(p)
  if g.sessions[p]~=s or not g:Healthy(s) then return false end
  if s.data.doubleDamage or Shop.Catalog.DamagePassId<=0 then return false end
  s.purchasePrompt={pass=true}
  local ok=pcall(function() Marketplace:PromptGamePassPurchase(p,Shop.Catalog.DamagePassId) end)
  if not ok then s.purchasePrompt=nil;g:Notice(p,"The Roblox store is temporarily unavailable.") end
  return ok
 end
 local quote,product
 if arg.kind=="credits" then product=type(arg.key)=="string" and Shop.ByKey[arg.key]
 else
  if not g:AtTerminal(p,s) then return false end
  quote=Shop.Quote(s.data,arg.kind,arg.id,arg.toMax==true)
  if not quote or quote.level~=arg.level or quote.prestige~=arg.prestige or quote.key~=arg.key then g:Notice(p,"This upgrade changed. Select it again to see its current price.");return false end
  product=Shop.ByKey[quote.key]
 end
 if product and self:IsCreator(p) then return self:GrantCreator(p,product,quote) end
 if not product or product.id<=0 then g:Notice(p,"This item is not available yet.");return false end
 if s.data.credits+product.credits>C.MaxValue or s.data.paidCreditReserve>0 then g:Notice(p,"Spend some credits before purchasing more.");return false end
 local token=Http:GenerateGUID(false)
 s.data.paidIntent=quote and {toMax=quote.toMax,targetLevel=quote.targetLevel,token=token,key=product.key,kind=quote.kind,id=quote.id,level=quote.level,prestige=quote.prestige,cost=quote.cost,createdAt=os.time()} or nil
 s.purchasePrompt={productId=product.id,token=token}
 -- Persist the intended upgrade before opening Roblox's purchase confirmation.
 if not g:Save(p,false) or g.sessions[p]~=s or not g:Healthy(s) then s.purchasePrompt=nil;return false end
 local ok=pcall(function() Marketplace:PromptProductPurchase(p,product.id) end)
 if not ok then s.purchasePrompt=nil;s.data.paidIntent=nil;g:Notice(p,"The Roblox store is temporarily unavailable.") end
 g:State(p);return ok
end
function Commerce:Receipt(receipt)
 local p=Players:GetPlayerByUserId(receipt.PlayerId)
 local g=self.game;local s=p and g.sessions[p];local product=Shop.ByProductId[receipt.ProductId]
 if not s or not product or not g:Healthy(s) or s.receiptBusy then return Enum.ProductPurchaseDecision.NotProcessedYet end
 s.receiptBusy=true
 local applied=false
 local ok,message=self.ledger:Process(receipt,s.data,function() return g.sessions[p]==s and g:Save(p,false) end,function(d)
  if g.sessions[p]~=s or not g:Healthy(s) then return false,"session ended" end
  Shop.Deposit(d,product.credits)
  local intent=d.paidIntent
  -- Receipts always deliver the named credit product. Stale upgrade orders leave credits intact.
  if intent and intent.key==product.key then
   local fresh=os.time()-intent.createdAt<=600
   if fresh then applied=Shop.ApplyUpgrade(d,intent) end
   d.paidIntent=nil
  end
  return true,applied and "upgrade" or "credits"
 end)
 s.receiptBusy=nil
 if g.sessions[p]==s then
  if s.purchasePrompt and s.purchasePrompt.productId==receipt.ProductId then s.purchasePrompt=nil end
  if applied then g:RefreshPaidFactory(p,s) end
  if ok then
   g:Notice(p,message=="upgrade" and "UPGRADE PURCHASED • remaining credits added to your balance" or message=="duplicate" and "Purchase already delivered." or "+"..C.Format(product.credits).." CREDITS")
   g:State(p)
  elseif p.Parent then g:Notice(p,"Your purchase is being saved. Roblox will retry delivery.") end
 end
 return ok and Enum.ProductPurchaseDecision.PurchaseGranted or Enum.ProductPurchaseDecision.NotProcessedYet
end
return Commerce
