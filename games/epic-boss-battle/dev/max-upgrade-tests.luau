assert(game:GetService('RunService'):IsStudio())
local shared=game.ReplicatedStorage.EpicBossBattle;local C=require(shared.Config);local S=require(shared.Shop)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local defs={{'engineering','weapons','upgrades',C.UpgradeCost},{'unit','rifle','unitLevels',C.UnitUpgradeCost},{'weapon','rocket','weaponLevels',C.PersonalUpgradeCost},{'support','nuke','supportLevels',C.SupportUpgradeCost},{'unit','elite_1','unitLevels',C.UnitUpgradeCost}}
for _,test in ipairs(defs) do
 local kind,id,field,cost=test[1],test[2],test[3],test[4]
 local d=P.Normalize({prestige=1,bestBoss=20,machines={command=true,prestige_1=true},credits=0});d[field][id]=2
 local q=assert(S.Quote(d,kind,id,true));local sum=0;local probe=P.Normalize(d)
 for level=2,C.MaxLevel(d,kind)-1 do probe[field][id]=level;sum+=cost(probe,id) end
 check('MAX exact summed cost '..id,q.cost==sum and q.targetLevel==C.MaxLevel(d,kind) and q.credits>=q.cost and q.toMax)
 S.Deposit(d,q.credits);check('MAX applies all remaining levels '..id,S.ApplyUpgrade(d,q) and d[field][id]==q.targetLevel and d.credits==q.credits-q.cost)
 check('MAX cannot replay or exceed cap '..id,not S.ApplyUpgrade(d,q) and not S.Quote(d,kind,id,true))
end
local d=P.Normalize({prestige=1,bestBoss=20,machines={prestige_1=true}})
local q=S.Quote(d,'unit','elite_1',true);check('Creator FREE MAX needs no credits',S.ApplyUpgrade(d,q,true) and d.credits==0 and d.unitLevels.elite_1==15)
check('Boss lock blocks MAX',not S.Quote(P.Normalize(nil),'weapon','ion',true))
local data=P.Normalize({bestBoss=20,machines={command=true}});local intent=S.Quote(data,'engineering','weapons',true);intent.token='max-test';intent.createdAt=os.time();data.paidIntent=intent
local restored=P.Normalize(P.Pack(data,os.time()));check('MAX intent survives save and rejoin',restored.paidIntent.toMax and restored.paidIntent.targetLevel==20 and restored.paidIntent.cost==intent.cost)
local p=game.Players:GetPlayers()[1];assert(p:GetAttribute('SessionOnly'));local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
p.Character.HumanoidRootPart.Anchored=true;p.Character:PivotTo(workspace.Battlefield.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,4,0))
qa:Invoke('fixture',p,data)
local receipt={PlayerId=p.UserId,ProductId=S.ByKey[intent.key].id,PurchaseId=game.HttpService:GenerateGUID(false)}
check('Receipt grants complete MAX order',qa:Invoke('receipt',p,receipt)=='PurchaseGranted' and qa:Invoke('snapshot',p).upgrades.weapons==20 and qa:Invoke('snapshot',p).credits==intent.credits-intent.cost)
check('MAX receipt duplicate does not double grant',qa:Invoke('receipt',p,receipt)=='PurchaseGranted' and qa:Invoke('snapshot',p).credits==intent.credits-intent.cost)
qa:Invoke('fixture',p,{prestige=1,bestBoss=20,machines={prestige_1=true},tutorialSeen=true})
local cq=S.Quote(qa:Invoke('snapshot',p),'unit','elite_1',true)
check('Actual creator FREE MAX reaches elite cap',qa:Invoke('shopPrompt',p,cq) and qa:Invoke('snapshot',p).unitLevels.elite_1==15 and qa:Invoke('snapshot',p).credits==0)
qa:Invoke('fixture',p,{tutorialSeen=true})
return {passed=true,count=#checks,checks=checks}
