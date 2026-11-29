local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local p=game.Players:GetPlayers()[1]
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local off={};for _,u in ipairs(C.Units) do off[u.id]=false end
q:Invoke('removeArmy',p);q:Invoke('fixture',p,{bestBoss=15,machines={command=true},credits=0,productionEnabled=off,tutorialSeen=true})
q:Invoke('configureBoss',p,{kind=1,health=1e9,delay=600});p.Character:PivotTo(workspace.Battlefield.Factories.Factory1.HomeSpawn.CFrame+Vector3.new(0,3,0));p.Character.HumanoidRootPart.Anchored=true
local plan=C.SupportSalvo('air');local counts={};for _,round in ipairs(plan) do counts[round.weapon]=(counts[round.weapon] or 0)+1 end
check('three gunship weapons have independent volleys',counts.cannon==20 and counts.minigun==60 and counts.rocket==6)
check('one support activation starts combined attack',q:Invoke('support',p,'air'))
check('combined attack shares cooldown',not q:Invoke('support',p,'air'))
task.wait(8)
local result=q:Invoke('inspect',p);local damage=1e9-result.boss.health
check('cannon, kinetic minigun and explosive rockets all damage boss',math.abs(damage-17241*(C.SupportDamage(q:Invoke('snapshot',p),'air')/420))<=1)
check('all 86 direct hits award credits once',q:Invoke('snapshot',p).credits==86*C.HitCredits(result.wave))
local full=require(game.ReplicatedStorage.EpicBossBattle.SupportWorld).Gunship(workspace)
check('gunship has heavy cannon and minigun model',full:FindFirstChild('HeavyCannon') and full:FindFirstChild('MinigunHousing'))
local barrels,pods=0,0;for _,o in ipairs(full:GetChildren()) do if o.Name=='MinigunBarrel' then barrels+=1 elseif o.Name=='RocketPod' then pods+=1 end end
check('six machine-gun barrels and twin auxiliary rocket pods',barrels==6 and pods==2);full:Destroy()
return {passed=true,count=#checks,checks=checks,damage=damage,counts=counts}
