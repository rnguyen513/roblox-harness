local C=require(script.Parent.Config)
local Catalog=require(script.Parent.ShopCatalog)
local S={Catalog=Catalog,ByKey={},ByProductId={}}
for _,p in ipairs(Catalog.Products) do S.ByKey[p.key]=p;if p.id>0 then S.ByProductId[p.id]=p end end
function S.Quote(d,kind,id,toMax)
 if type(kind)~="string" or type(id)~="string" then return nil end
 local def,level,cost,unlocked,max
 if kind=="machine" then
  def=C.ById[id];if not def or d.machines[id] then return nil end
  level=0;cost=def.cost;max=1;unlocked=C.MachineUnlocked(d,def) and (not def.requires or d.machines[def.requires])
 elseif kind=="engineering" then
  def=C.UpgradeById[id];if not def then return nil end
  level=d.upgrades[id];cost=C.UpgradeCost(d,id);max=C.MaxLevel(d,"engineering");unlocked=true
 elseif kind=="unit" then
  def=C.UnitById[id];if not def then return nil end
  level=d.unitLevels[id] or 0;cost=C.UnitUpgradeCost(d,id);max=C.MaxLevel(d);unlocked=d.machines[def.machine] and C.UnitUnlocked(d,def)
 elseif kind=="weapon" then
  def=C.WeaponById[id];if not def then return nil end
  level=d.weaponLevels[id];cost=C.PersonalUpgradeCost(d,id);max=C.MaxLevel(d);unlocked=d.bestBoss>=def.boss
 elseif kind=="support" then
  def=C.SupportById[id];if not def then return nil end
  level=d.supportLevels[id];cost=C.SupportUpgradeCost(d,id);max=C.MaxLevel(d);unlocked=d.machines[def.machine] and d.bestBoss>=def.boss
 else return nil end
 if not unlocked or level>=max or cost<=0 then return nil end
 local targetLevel=toMax and max or level+1
 if toMax and kind~="machine" then
  local fields={engineering="upgrades",unit="unitLevels",weapon="weaponLevels",support="supportLevels"}
  local costs={engineering=C.UpgradeCost,unit=C.UnitUpgradeCost,weapon=C.PersonalUpgradeCost,support=C.SupportUpgradeCost}
  local field=fields[kind];local staged=table.clone(d);staged[field]=table.clone(d[field]);cost=0
  for n=level,math.min(max-1,80) do staged[field][id]=n;cost+=costs[kind](staged,id) end
  if max>81 then staged[field][id]=80;cost+=math.max(0,max-math.max(level,81))*costs[kind](staged,id) end
 end
 local product=Catalog.Products[#Catalog.Products]
 for _,p in ipairs(Catalog.Products) do if p.credits>=cost then product=p;break end end
 return {toMax=toMax==true,targetLevel=targetLevel,kind=kind,id=id,name=def.name,level=level,prestige=d.prestige,cost=cost,key=product.key,productId=product.id,credits=product.credits,robux=product.robux,partial=product.credits<cost}
end
function S.ApplyUpgrade(d,intent,free)
 if type(intent)~="table" or d.prestige~=intent.prestige then return false end
 local quote=S.Quote(d,intent.kind,intent.id,intent.toMax)
 if not quote or (intent.targetLevel and quote.targetLevel~=intent.targetLevel) or quote.level~=intent.level or quote.cost~=intent.cost or (not free and d.credits<quote.cost) then return false end
 if not free then d.credits-=quote.cost end
 if intent.kind=="machine" then d.machines[intent.id]=true;d.stats.machinesBought+=1
 else local levels=({engineering=d.upgrades,unit=d.unitLevels,weapon=d.weaponLevels,support=d.supportLevels})[intent.kind];levels[intent.id]=quote.targetLevel end
 return true
end
function S.Deposit(d,amount)
 local added=math.min(amount,C.MaxValue-d.credits);d.credits+=added
 -- A delayed purchase may arrive after the wallet fills; keep every purchased credit.
 d.paidCreditReserve=(d.paidCreditReserve or 0)+(amount-added)
end
function S.WithdrawReserve(d)
 local amount=math.min(d.paidCreditReserve or 0,C.MaxValue-d.credits)
 d.credits+=amount;d.paidCreditReserve=(d.paidCreditReserve or 0)-amount
end
return S
