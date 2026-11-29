local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local p=game.Players:GetPlayers()[1]
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
q:Invoke('fixture',p,{schema=3,credits=0,machines={barracks=true},materials={cores=40},upgrades={production=10},tutorialSeen=true});q:Invoke('removeArmy',p)
q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=300})
local a=workspace.Battlefield.BossAnchor;local start=a.Position;local first
local deadline=os.clock()+35
repeat task.wait(.5);for _,root in ipairs(workspace.Battlefield.Units:GetChildren()) do if root:GetAttribute('Owner')==p.UserId and (root.Position-a.Position).Magnitude<42 then first=root;break end end until first or os.clock()>deadline
assert(first,'army did not reach patrolling boss')
local position=first.Position;local damage=q:Invoke('snapshot',p).damage;task.wait(5)
local moved=(first.Position-position).Magnitude;local d=q:Invoke('snapshot',p)
assert(moved>2,'army did not reposition with moving boss');assert(d.damage>damage,'army stopped damaging mobile boss')
return {passed=true,unitMoved=moved,bossMoved=(a.Position-start).Magnitude,damageDealt=d.damage-damage,credits=d.credits,hitCredits=C.HitCredits(q:Invoke('inspect',p).wave)}
