local assets=game.ReplicatedStorage:FindFirstChild('PrismAssets');assert(assets and assets:FindFirstChild('LoungeChair') and assets:FindFirstChild('Monstera'),'Missing saved asset templates')
local world=workspace.PrismWorld;local report={version=workspace:GetAttribute('PrismVersion'),plots=0,windows=0,meshParts=0,chairs=0,plants=0,pavilionSupports=0}
assert(report.version=='prism-4.0')
for _,o in ipairs(world:GetDescendants()) do
 if o.Name=='Pavilion roof bearer' or o.Name=='Pavilion roof header' then report.pavilionSupports+=1 end
 if o:IsA('MeshPart') then report.meshParts+=1 end
 if o:IsA('Model') and o.Name=='LoungeChair' then report.chairs+=1;assert(o:FindFirstChild('FurnitureFootprint')) end
 if o:IsA('Model') and o.Name=='Monstera' then report.plants+=1;assert(o:FindFirstChild('FurnitureFootprint')) end
end
for _,plot in ipairs(world.Plots:GetChildren()) do
 report.plots+=1;assert(#plot.Built:GetChildren()==0,'Authored starting plot must be empty')
 local shell=plot.Architecture;local origin=plot:GetAttribute('Origin');local solids={};local panes={}
 for _,o in ipairs(shell:GetDescendants()) do
  if o:GetAttribute('ClearAperture') then table.insert(panes,o)
  elseif o:IsA('BasePart') and o.Transparency<.5 then table.insert(solids,o) end
  if o.Name=='Atrium art backing' then assert(math.abs(o.Position.X-origin.X+61.55)<.02,'Art on wrong partition') end
 end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances=solids
 for _,pane in ipairs(panes) do
  assert(pane.Transparency>=.8 and pane.Material==Enum.Material.Glass and pane.CanCollide)
  local hit=workspace:Raycast(pane.Position+pane.CFrame.LookVector*1,pane.CFrame.LookVector*-2,params)
  assert(not hit,'Window center blocked by '..(hit and hit.Instance:GetFullName() or ''))
  report.windows+=1
 end
end
assert(report.plots==4 and report.windows==368);assert(report.chairs==8 and report.plants==10 and report.meshParts>40 and report.pavilionSupports==8)
for _,k in ipairs({'PrismCloudQA','PrismCloudQAKey','PrismCloudQAOffset','PrismQAReleaseDelay'}) do assert(workspace:GetAttribute(k)==nil) end
return game.HttpService:JSONEncode(report)
