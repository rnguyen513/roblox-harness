-- Profile journal + permanent receipt archive. Acknowledgement follows durable delivery.
-- A crash between profile save and archive write leaves the journal available for retry.
local Profiles=require(script.Parent.ProfileStore)
local L={};L.__index=L
function L.new(history) return setmetatable({history=history,busy={}},L) end
function L:Process(receipt,profile,save,grant)
 local id=tostring(receipt.PurchaseId);local key=tostring(receipt.PlayerId).."_"..id
 if self.busy[key] then return false,"busy" end
 self.busy[key]=true
 local ok,result,detail=pcall(function()
  local archived=self.history:GetAsync(key)
  if archived then
   if archived.productId~=receipt.ProductId then return false,"receipt mismatch" end
   profile.receiptJournal[id]=nil;return true,"duplicate"
  end
  local message="restored"
  if not profile.receiptJournal[id] then
   local staged=Profiles.Normalize(profile)
   local granted,why=grant(staged)
   if not granted then return false,why end
   staged.receiptJournal[id]={productId=receipt.ProductId}
   table.clear(profile);for k,v in pairs(staged) do profile[k]=v end
   message=why or "granted"
  elseif profile.receiptJournal[id].productId~=receipt.ProductId then return false,"receipt mismatch" end
  if not save() then return false,"save pending" end
  local saved=self.history:UpdateAsync(key,function(old)
   return old or {productId=receipt.ProductId,playerId=receipt.PlayerId,grantedAt=os.time()}
  end)
  if not saved or saved.productId~=receipt.ProductId then return false,"archive pending" end
  -- This deletion can wait for autosave: the immutable archive is already durable.
  profile.receiptJournal[id]=nil
  return true,message
 end)
 self.busy[key]=nil
 if not ok then return false,"retry" end
 return result,detail
end
return L
