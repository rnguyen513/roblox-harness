assert(game:GetService('RunService'):IsStudio())
local p=game.Players:GetPlayers()[1];local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local W=require(game.ReplicatedStorage.EpicBossBattle.World)
q:Invoke('removeArmy',p);q:Invoke('fixture',p,{prestige=1,credits=10000,machines={intake=true},materials={cores=10},tutorialSeen=true})
local plot=workspace.Battlefield.Factories.Factory1;local pad=plot.Pads.prestige_1
p.Character.HumanoidRootPart.Anchored=true;p.Character:PivotTo(pad.CFrame+Vector3.new(0,4,0))
assert(q:Invoke('purchase',p,{id='prestige_1',plot=1}),'Physical pad purchase failed')
assert(q:Invoke('snapshot',p).credits==9500 and plot.Built:FindFirstChild('prestige_1'),'Purchase did not construct station')
q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600})
local start=os.clock();repeat task.wait(.2) until q:Invoke('inspect',p).army>0 or os.clock()-start>12
local d=q:Invoke('snapshot',p);assert(q:Invoke('inspect',p).army>0 and d.materials.cores<10,'Production did not consume cores and deploy elite')
assert(workspace.Battlefield.Units:GetChildren()[1]:GetAttribute('Kind')=='elite_1')
q:Invoke('removeArmy',p)
local machines={command=true};for i=1,6 do machines['prestige_'..i]=true end
q:Invoke('fixture',p,{prestige=6,bestBoss=20,machines=machines,tutorialSeen=true})
p.Character:PivotTo(plot.HomeSpawn.CFrame+Vector3.new(0,4,0))
local cf=W.PlotFrame(1);local paths={}
for _,target in ipairs({Vector3.new(79,11,66),Vector3.new(-60,11,68)}) do local path=game:GetService('PathfindingService'):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true});path:ComputeAsync(plot.HomeSpawn.Position+Vector3.new(0,3,0),cf:PointToWorldSpace(target));table.insert(paths,{target=tostring(target),status=path.Status.Name,waypoints=#path:GetWaypoints()}) end
return {passed=true,checks={'Physical purchase pad constructs independent machine','Live production consumes cores and deploys elite unit'},paths=paths}
