assert(game:GetService('RunService'):IsStudio())
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute('SessionOnly'))
local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
local S=require(game.ReplicatedStorage.EpicBossBattle.Shop)
local Http=game.HttpService
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
local function snapshot() return qa:Invoke('snapshot',p) end
local product=S.ByKey.credits_5;assert(product.id>0)
local function receipt(productId) return {PurchaseId=Http:GenerateGUID(false),PlayerId=p.UserId,ProductId=productId or product.id} end
qa:Invoke('removeArmy',p);qa:Invoke('fixture',p,{tutorialSeen=true})
p.Character.HumanoidRootPart.Anchored=true;p.Character:PivotTo(workspace.Battlefield.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,4,0))
local r=receipt()
check('Unknown product receipt stays pending',qa:Invoke('receipt',p,receipt(987654321))=='NotProcessedYet' and snapshot().credits==0)
check('Server credit receipt delivered',qa:Invoke('receipt',p,r)=='PurchaseGranted' and snapshot().credits==500)
check('Server duplicate receipt is idempotent',qa:Invoke('receipt',p,r)=='PurchaseGranted' and snapshot().credits==500)
local d=snapshot();local quote=S.Quote(d,'engineering','weapons');local cost=quote.cost
quote.token='qa';quote.createdAt=os.time();d.paidIntent=quote;qa:Invoke('fixture',p,d)
check('Server auto-upgrade spends correct credits',qa:Invoke('receipt',p,receipt(S.ByKey[quote.key].id))=='PurchaseGranted' and snapshot().upgrades.weapons==1 and snapshot().credits==500+quote.credits-cost)
d=snapshot();quote=S.Quote(d,'engineering','weapons');quote.token='qa-stale';quote.createdAt=os.time();d.paidIntent=quote;d.upgrades.weapons+=1
local before=d.credits;qa:Invoke('fixture',p,d)
check('Stale order delivers credits without unintended upgrade',qa:Invoke('receipt',p,receipt(S.ByKey[quote.key].id))=='PurchaseGranted' and snapshot().upgrades.weapons==2 and snapshot().credits==before+quote.credits)
d=snapshot();quote=S.Quote(d,'engineering','armor');quote.token='qa-expired';quote.createdAt=os.time()-601;d.paidIntent=quote
before=d.credits;qa:Invoke('fixture',p,d)
check('Expired order delivers full credits',qa:Invoke('receipt',p,receipt(S.ByKey[quote.key].id))=='PurchaseGranted' and snapshot().upgrades.armor==0 and snapshot().credits==before+quote.credits)
check('Forged upgrade price cannot prompt',not qa:Invoke('shopPrompt',p,{kind='engineering',id='weapons',key='credits_5',level=999,prestige=0}))
d=snapshot();d.receiptJournal.secret={productId=product.id};d.paidIntent={token='private'}
qa:Invoke('fixture',p,d)
local public=qa:Invoke('publicProfile',p)
check('Receipt journal and intent not replicated',public.receiptJournal==nil and public.paidIntent==nil)
qa:Invoke('fixture',p,{tutorialSeen=true})
return {passed=true,count=#checks,checks=checks}
