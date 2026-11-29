assert(game:GetService('RunService'):IsStudio())
local shared=game.ReplicatedStorage.EpicBossBattle;local C=require(shared.Config);local W=require(shared.World);local M=require(shared.Models)
local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local p=game.Players:GetPlayers()[1];assert(p:GetAttribute('SessionOnly'))
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
for prestige=1,6 do
 q:Invoke('fixture',p,{prestige=prestige,bestBoss=20,machines={command=true},tutorialSeen=true})
 local plot=workspace.Battlefield.Factories.Factory1;local lights=plot.PrestigeLighting
 check('Foundry tier color '..prestige,lights.PrestigeEave.Color==C.PrestigeTier(prestige).color and lights.FoundryEdge.Color==C.PrestigeTier(prestige).color)
end
local machines={};for _,m in ipairs(C.MachinesFor({prestige=12})) do machines[m.id]=true end
q:Invoke('fixture',p,{prestige=12,bestBoss=20,machines=machines,tutorialSeen=true})
local plot=workspace.Battlefield.Factories.Factory1;local cf=W.PlotFrame(1)
local before=plot.PrestigeFoundry;W.RenderFactory(plot,require(game.ServerScriptService.EpicBossBattleServer.ProfileStore).Normalize({prestige=12,bestBoss=20,machines=machines}));check("Same ownership preserves separated geometry",plot.PrestigeFoundry==before)
local boxes={};for _,m in ipairs(plot.Built:GetChildren()) do local c,s=m:GetBoundingBox();table.insert(boxes,{name=m.Name,pos=cf:PointToObjectSpace(c.Position),size=s}) end
local overlaps={}
for i,a in ipairs(boxes) do for j=i+1,#boxes do local b=boxes[j];local d=a.pos-b.pos;local sum=(a.size+b.size)/2
 if math.abs(d.X)<sum.X-.1 and math.abs(d.Y)<sum.Y-.1 and math.abs(d.Z)<sum.Z-.1 then table.insert(overlaps,a.name..' / '..b.name) end
end end
check('Every production machine has a separate bounding volume',#overlaps==0)
local terrain=RaycastParams.new();terrain.FilterType=Enum.RaycastFilterType.Include;terrain.FilterDescendantsInstances={workspace.Terrain}
local obstructions={}
for i=1,6 do local m=C.PrestigeDefinition(i)
 for _,x in ipairs({m.x-10,m.x,m.x+10}) do for _,z in ipairs({98,108,120}) do
  local hit=workspace:Raycast(cf:PointToWorldSpace(Vector3.new(x,100,z)),Vector3.new(0,-100,0),terrain)
  if hit and hit.Position.Y>7 then table.insert(obstructions,{x=x,z=z,height=hit.Position.Y}) end
 end end
end
check('Canyon terrain clears expanded foundry',#obstructions==0)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
for index=1,4 do
 local other=workspace.Battlefield.Factories['Factory'..index];W.RenderFactory(other,P.Normalize({prestige=12,bestBoss=20,machines=machines}))
 local params=OverlapParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={other.Infrastructure,other.CommandCenter,other.Built,workspace.Battlefield.Landscape}
 for _,mount in ipairs(other.FireSupport:GetChildren()) do local box,size=mount:GetBoundingBox();local hits={}
  for _,part in ipairs(workspace:GetPartBoundsInBox(box,size-Vector3.one*.1,params)) do
   if part.Position.Y>1.5 and part.CanCollide and part.Transparency<.5 then table.insert(hits,part:GetFullName()) end
  end
  check('Support clearance plot '..index..' '..mount.Name,#hits==0)
 end
 local c=W.PlotFrame(index)
 for i=1,6 do local def=C.PrestigeDefinition(i)
  local hit=workspace:Raycast(c:PointToWorldSpace(Vector3.new(def.x,100,120)),Vector3.new(0,-100,0),terrain)
  check('Rear terrain clearance plot '..index..' bay '..i,not hit or hit.Position.Y<7)
 end
 if index~=1 then W.RenderFactory(other,P.Normalize(nil)) end
end
local folder=Instance.new('Folder');folder.Parent=workspace
for i=1,6 do
 local model=M.Unit(folder,'elite_'..i,Color3.new(1,1,1),6)
 check('Elite energy, electricity and aura '..i,model:FindFirstChild('PrestigeEnergy') and model:FindFirstChild('ElectricArc',true) and model:FindFirstChild('PrestigeAura',true) and model:FindFirstChild('PrestigeReactorLight',true))
 model:Destroy()
end
folder:Destroy()
local paths={};for _,target in ipairs({Vector3.new(103,11,86),Vector3.new(-80,11,94),Vector3.new(80,11,94)}) do
 local path=game:GetService('PathfindingService'):CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true});path:ComputeAsync(plot.HomeSpawn.Position+Vector3.new(0,3,0),cf:PointToWorldSpace(target));table.insert(paths,{target=tostring(target),status=path.Status.Name});check('Foundry walkway '..tostring(target),path.Status==Enum.PathStatus.Success)
end
return {passed=true,count=#checks,checks=checks,overlaps=overlaps,terrainObstructions=obstructions,paths=paths}
