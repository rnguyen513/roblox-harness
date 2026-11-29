assert(game:GetService('RunService'):IsStudio())
local root=game.ServerScriptService.EpicBossBattleServer
local Commerce=require(root.Commerce);local P=require(root.ProfileStore)
local Shop=require(game.ReplicatedStorage.EpicBossBattle.Shop)
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local owner={UserId=8704762681};local other={UserId=123,creatorBenefits=true}
local g={sessions={},saved=0,refreshed=0,terminal=true,saveOk=true}
function g:Healthy(s) return not s.closing end
function g:Cooldown() return true end
function g:AtTerminal() return self.terminal end
function g:Notice() end
function g:State() end
function g:Save(p) self.saved+=1;self.snapshot=P.Pack(self.sessions[p].data,os.time());return self.saveOk end
function g:RefreshPaidFactory() self.refreshed+=1 end
local c=setmetatable({game=g},Commerce)
g.sessions[owner]={data=P.Normalize(nil)};g.sessions[other]={data=P.Normalize({credits=100,creatorBenefits=true})}
check('Verified creator account allowed',c:IsCreator(owner))
check('Different user and client creator flag denied',not c:IsCreator(other) and not c:GrantCreator(other,Shop.ByKey.credits_5) and g.sessions[other].data.credits==100)
c:RefreshPass(owner);check('Creator damage granted without marketplace',g.sessions[owner].data.doubleDamage and g.snapshot.doubleDamage)
check('Creator credit pack is free and durable',c:Prompt(owner,{kind='credits',key='credits_5'}) and g.sessions[owner].data.credits==500 and g.snapshot.credits==500)
check('Creator path never creates purchase intent or prompt',g.sessions[owner].purchasePrompt==nil and g.sessions[owner].data.paidIntent==nil and next(g.sessions[owner].data.receiptJournal)==nil)
for _,test in ipairs({{'machine','barracks'},{'engineering','weapons'},{'unit','rifle'},{'weapon','ion'},{'support','nuke'}}) do
 local d=P.Normalize({bestBoss=20,machines=test[1]~='machine' and {command=true} or nil});g.sessions[owner].data=d
 local q=assert(Shop.Quote(d,test[1],test[2]));check('Free creator upgrade '..test[1],c:Prompt(owner,q) and d.credits==0 and g.snapshot.credits==0)
 check('Stale creator upgrade rejected '..test[1],not c:Prompt(owner,q))
end
local d=P.Normalize(nil);g.sessions[owner].data=d
check('Boss locked upgrades remain locked',not c:Prompt(owner,{kind='weapon',id='ion',key='credits_5',level=0,prestige=0}))
local q=Shop.Quote(d,'engineering','weapons');g.terminal=false
check('Creator upgrades still need master terminal',not c:Prompt(owner,q) and d.upgrades.weapons==0)
g.terminal=true;g.saveOk=false
check('Save retry retains free grant without charge',c:Prompt(owner,q) and d.upgrades.weapons==1 and d.credits==0 and not g.sessions[owner].receiptBusy)
g.saveOk=true;g.sessions[owner].purchasePrompt={productId=1}
check('Pending real purchase blocks free order',not c:Prompt(owner,{kind='credits',key='credits_5'}))
g.sessions[owner].purchasePrompt=nil;g.sessions[owner].closing=true
check('Unhealthy session cannot receive free products',not c:Prompt(owner,{kind='credits',key='credits_5'}))
local player=game.Players:GetPlayers()[1];assert(player.UserId==owner.UserId and player:GetAttribute('SessionOnly'))
local qa=root.StudioQA
qa:Invoke('fixture',player,{tutorialSeen=true})
player.Character.HumanoidRootPart.Anchored=true;player.Character:PivotTo(workspace.Battlefield.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,4,0))
check('Actual creator server receives free pack',qa:Invoke('shopPrompt',player,{kind='credits',key='credits_5'}) and qa:Invoke('snapshot',player).credits==500)
task.wait(1.05)
local current=qa:Invoke('snapshot',player);local quote=Shop.Quote(current,'engineering','weapons')
check('Actual creator server grants upgrade without spending balance',qa:Invoke('shopPrompt',player,quote) and qa:Invoke('snapshot',player).upgrades.weapons==1 and qa:Invoke('snapshot',player).credits==500)
return {passed=true,count=#checks,checks=checks}
