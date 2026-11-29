assert(game:GetService('RunService'):IsStudio())
local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local W=require(game.ReplicatedStorage.EpicBossBattle.World)
q:Invoke('fixture',p,{prestige=7,bestBoss=20,machines={prestige_7=true},tutorialSeen=true});q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600});q:Invoke('removeArmy',p)
q:Invoke('spawnWithRoll',p,{id='elite_7',roll=.5});local unit=workspace.Battlefield.Units:GetChildren()[1];local cf=W.PlotFrame(1)
task.wait(.4);assert(unit.Position.Y>38,'Upper-deck unit dropped through deck')
local visitedLift=false;local visitedBridge=false;local reached=false;local samples={};local start=os.clock()
repeat
 local pos=cf:PointToObjectSpace(unit.Position);table.insert(samples,{x=pos.X,y=pos.Y,z=pos.Z})
 if math.abs(pos.X)<1 and pos.Z>84 and pos.Y>6 and pos.Y<38 then visitedLift=true end
 if pos.X>10 and pos.Y>4 and pos.Y<6 and pos.Z>35 and pos.Z<60 then visitedBridge=true end
 if pos.Z<-64 then reached=true end
 task.wait(.1)
until reached or os.clock()-start>25
assert(visitedLift and visitedBridge and reached,'Elite did not follow lift, overpass and central deployment path')
q:Invoke('removeArmy',p);q:Invoke('fixture',p,{tutorialSeen=true})
return {passed=true,checks={'Unit stays on upper foundry deck','Descends deployment lift','Crosses raised overpass','Reaches arena through central deployment line'},samples=samples}
