assert(game:GetService('RunService'):IsStudio())
local Shared=game.ReplicatedStorage.EpicBossBattle
local C=require(Shared.Config);local Shop=require(Shared.Shop)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local L=require(game.ServerScriptService.EpicBossBattleServer.PurchaseLedger)
local checks={};local function check(name,ok) assert(ok,name);table.insert(checks,name) end
local p=P.Normalize(nil)
local q=Shop.Quote(p,'engineering','weapons')
check('Minimum five Robux and 100 credits per Robux',q.robux>=5 and q.credits==q.robux*100 and q.credits>=q.cost)
check('Boss gates cannot be bought around',not Shop.Quote(p,'weapon','ion') and not Shop.Quote(p,'support','nuke'))
check('Unowned production blocks training',not Shop.Quote(p,'unit','rifle'))
check('Unknown and free products rejected',not Shop.Quote(p,'hack','weapons') and not Shop.Quote(p,'machine','intake'))
local d=P.Normalize({credits=1e10,bestBoss=20,machines={command=true},prestige=2})
for _,test in ipairs({{'engineering','weapons'},{'unit','rifle'},{'weapon','rifle'},{'support','turret'}}) do
 local quote=assert(Shop.Quote(d,test[1],test[2]));local before=d.credits
 check('Paid upgrade applies '..test[1],Shop.ApplyUpgrade(d,quote) and d.credits==before-quote.cost)
 check('Stale level rejected '..test[1],not Shop.ApplyUpgrade(d,quote))
end
local machine=P.Normalize({credits=10000});local mq=assert(Shop.Quote(machine,'machine','barracks'))
check('Paid machine built once',Shop.ApplyUpgrade(machine,mq) and machine.machines.barracks and machine.stats.machinesBought==1 and not Shop.ApplyUpgrade(machine,mq))
local quote=Shop.Quote(d,'engineering','weapons');d.prestige+=1
check('Prior prestige order cannot apply',not Shop.ApplyUpgrade(d,quote))
d.upgrades.weapons=C.MaxLevel(d,'engineering');check('Max upgrade cannot be purchased',not Shop.Quote(d,'engineering','weapons'))
local plain=P.Normalize({bestBoss=20,machines={command=true}});local boosted=P.Normalize(plain);boosted.doubleDamage=true
check('Pass doubles personal weapon damage',C.PersonalDamage(boosted,'rifle')==2*C.PersonalDamage(plain,'rifle'))
check('Pass doubles soldier damage',C.UnitDamage(boosted,C.UnitById.rifle)==2*C.UnitDamage(plain,C.UnitById.rifle))
check('Pass doubles support damage',C.SupportDamage(boosted,'nuke')==2*C.SupportDamage(plain,'nuke'))
check('Paid damage does not inflate boss health',C.Power(boosted)==C.Power(plain))
local full=P.Normalize({credits=C.MaxValue-20});Shop.Deposit(full,500)
check('Delayed purchase overflow retained',full.credits==C.MaxValue and full.paidCreditReserve==480)
full.credits-=100;Shop.WithdrawReserve(full);check('Reserve replenishes spent credits',full.credits==C.MaxValue and full.paidCreditReserve==380)
local history={values={},failRead=false,failWrite=false}
function history:GetAsync(key) if self.failRead then error('read unavailable') end;return self.values[key] end
function history:UpdateAsync(key,fn) if self.failWrite then error('archive unavailable') end;self.values[key]=fn(self.values[key]);return self.values[key] end
local ledger=L.new(history);local data=P.Normalize(nil);local saved;local saveOk=true;local grants=0
local function save() if not saveOk then return false end;saved=P.Pack(data,os.time());return true end
local function grant(profile) grants+=1;Shop.Deposit(profile,500);return true,'credits' end
local function receipt(id) return {PlayerId=123,ProductId=456,PurchaseId=id} end
check('Receipt grants and persists before acknowledgement',ledger:Process(receipt('a'),data,save,grant) and data.credits==500 and saved.receiptJournal.a and history.values['123_a'])
check('Duplicate receipt never doubles currency',ledger:Process(receipt('a'),data,save,grant) and data.credits==500 and grants==1)
saveOk=false
check('Save failure defers acknowledgement',not ledger:Process(receipt('b'),data,save,grant) and data.credits==1000 and data.receiptJournal.b)
check('Retry during save failure does not regrant',not ledger:Process(receipt('b'),data,save,grant) and data.credits==1000 and grants==2)
saveOk=true;check('Save recovery completes prior receipt',ledger:Process(receipt('b'),data,save,grant) and grants==2)
history.failWrite=true
check('Archive failure leaves durable profile journal',not ledger:Process(receipt('c'),data,save,grant) and saved.receiptJournal.c and data.credits==1500)
data=P.Normalize(saved);ledger=L.new(history);history.failWrite=false
check('Server restart resumes journal without second grant',ledger:Process(receipt('c'),data,save,grant) and data.credits==1500 and grants==3)
history.failRead=true
check('History outage cannot grant or acknowledge',not ledger:Process(receipt('d'),data,save,grant) and data.credits==1500)
history.failRead=false
check('Throwing grant rolls back staged changes',not ledger:Process(receipt('e'),data,save,function(staged) staged.credits=123;error('aborted') end) and data.credits==1500 and not data.receiptJournal.e)
check('Rejected grant leaves balance unchanged',not ledger:Process(receipt('f'),data,save,function(staged) staged.credits=123;return false end) and data.credits==1500)
local mismatch=receipt('a');mismatch.ProductId=999
check('Mismatched receipt is not acknowledged',not ledger:Process(mismatch,data,save,grant))
local concurrent=false
check('Concurrent callback for same receipt is guarded',ledger:Process(receipt('g'),data,save,function(staged) concurrent=not ledger:Process(receipt('g'),data,save,grant);return grant(staged) end) and concurrent and data.credits==2000)
local archived=P.Normalize(saved);check('Replay after archive handles stale journal',ledger:Process(receipt('g'),archived,function() error('duplicate should not save') end,function() error('duplicate should not grant') end))
local persisted=P.Normalize({doubleDamage=true,receiptJournal={abc={productId=456}},paidCreditReserve=75,paidIntent={id='weapons',kind='engineering',token='test',key=q.key,cost=q.cost,level=q.level,prestige=0,createdAt=os.time()}})
local restored=P.Normalize(P.Pack(persisted,os.time()))
check('Paid fields survive profile normalization',restored.doubleDamage and restored.receiptJournal.abc.productId==456 and restored.paidCreditReserve==75 and restored.paidIntent.key==q.key)
return {passed=true,count=#checks,checks=checks}
