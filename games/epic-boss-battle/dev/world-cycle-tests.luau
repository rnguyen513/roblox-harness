local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local q=game.ServerScriptService.EpicBossBattleServer.StudioQA
local p=game.Players:GetPlayers()[1];local checks={}
local function check(name,v) assert(v,name);table.insert(checks,name) end
for wave,value in ipairs({30,38,47,59,73}) do check('cache level '..wave,C.CacheCredits(wave)==value) end
check('late cache payouts are finite and capped',C.CacheCredits(100000)==C.MaxValue)
q:Invoke('fixture',p,{schema=3,tutorialSeen=true});q:Invoke('removeArmy',p)
local node=workspace.Battlefield.SalvageFields.Deposit2
local root=p.Character.HumanoidRootPart;root.Anchored=true;p.Character:PivotTo(node.CreditCore.CFrame+Vector3.new(0,3,0))
local prior=q:Invoke('inspect',p).wave
q:Invoke('spawnBoss',p)
local wave=q:Invoke('inspect',p).wave
check('new boss updates live cache reward label',node:GetAttribute('CreditValue')==C.CacheCredits(wave) and node.CreditCore.ProximityPrompt.ActionText=='Collect +'..C.Format(C.CacheCredits(wave))..' CR')
check('cache can be collected during boss arrival',q:Invoke('harvest',p,node.Name))
local d=q:Invoke('snapshot',p)
check('cache collection uses current boss reward',d.credits==C.CacheCredits(wave))
check('scaled cache credits still create no cores',d.pendingCores==0 and d.materials.cores==0)
check('shared cycle epoch published',type(workspace.Battlefield:GetAttribute('CycleEpoch'))=='number' and C.DayNightSeconds==720)
return {passed=true,checks=checks,count=#checks}
