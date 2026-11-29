local W=workspace.PrismWorld
local L=require(game.ReplicatedStorage.Prism.Layout)
local C=require(game.ReplicatedStorage.Prism.Config)
local D=require(game.ReplicatedStorage.Prism.Development)
local report={models=0,furnishings=0,windows=0,foundations=0,screens=0}
for _,plot in ipairs(W.Plots:GetChildren()) do
 local frame=L.Frame(plot)
 assert(not plot.OwnerSign.CanCollide and not plot.OwnerSign.CanQuery)
 assert(plot.OwnerSign.Size.Y<.1 and plot.OwnerSign.Sign.Face==Enum.NormalId.Top)
 for _,plans in ipairs({plot.Blueprints,plot.DevelopmentSites}) do for _,p in ipairs(plans:GetDescendants()) do if p:IsA('BasePart') then assert(not p.CanCollide and not p.CanQuery,p:GetFullName()) end end end
 local solids={};local floors={}
 for _,part in ipairs(plot.Architecture:GetDescendants()) do if part:IsA('BasePart') then
  if part.CanCollide and part.Transparency<.5 then table.insert(solids,part) end
  if part.Name:find('foundation') or part.Name:find('main floor') or part.Name:find('gallery') or part.Name:find('landing') or part.Name=='Stairwell outer walk' then
   if part.CanCollide and part.Size.Y<1.1 then
    assert(part.CFrame.UpVector:Dot(Vector3.yAxis)>.999,'Tilted floor '..part.Name)
    table.insert(floors,part);report.foundations+=1
   end
  end
 end end
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Include;rp.FilterDescendantsInstances=solids
 for _,part in ipairs(plot.Architecture:GetDescendants()) do if part:IsA('BasePart') and (part.Name=='Clear resort window' or part.Name=='Sky clear window') then
  assert(part.Transparency>=.8);local axis=part.Size.X<part.Size.Z and part.CFrame.RightVector or part.CFrame.LookVector
  assert(math.abs(axis.Y)<.001);assert(not workspace:Raycast(part.Position-axis*1.2,axis*2.4,rp),'Blocked window '..part:GetFullName());report.windows+=1
 end end
 local fp=RaycastParams.new();fp.FilterType=Enum.RaycastFilterType.Include;fp.FilterDescendantsInstances=floors
 for _,item in ipairs(C.Items) do
  local model=plot.Built[item.id];report.models+=1
  assert((model.Interaction.Position-L.World(plot,L.Interaction(item))).Magnitude<.01,'Misplaced interaction '..item.id)
  assert(not model.Interaction.CanCollide and not model.Interaction.CanQuery)
  assert(not model:FindFirstChild('Era signature'),'Detached era sign '..item.id)
  local pt=L.Interaction(item);local hit=workspace:Raycast(L.World(plot,pt+Vector3.new(0,1,0)),Vector3.new(0,-6,0),fp)
  assert(hit,'Unsupported interaction '..item.id)
  for _,part in ipairs(model:GetDescendants()) do if part:IsA('BasePart') then
   assert(part.Position.X==part.Position.X and part.Anchored,part:GetFullName())
   if part.Name=='AnimatedScreen' then
    assert(part.CFrame.LookVector:Dot(frame:VectorToWorldSpace(Vector3.zAxis))>.999,'Screen faces away from player')
    report.screens+=1
   elseif part.Name=='Nameplate' or part.Name=='MasteryPlaque' then assert(not part.CanCollide and not part.CanQuery,part.Name) end
  end end
 end
 for _,def in ipairs(D.Decorations) do
  local model=plot.Decorations[def.id];assert(model);report.furnishings+=1
  local hit=workspace:Raycast(L.World(plot,def.pos+Vector3.new(0,1,0)),Vector3.new(0,-3,0),fp)
  assert(hit,'Floating furnishing '..def.id)
 end
 -- Broad-phase boxes are inset to exclude legitimate trim touching the masonry.
 local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Include;op.FilterDescendantsInstances={plot.Architecture,plot.GrandStair};op.RespectCanCollide=true
 for _,group in ipairs({plot.Built,plot.Decorations}) do for _,model in ipairs(group:GetChildren()) do for _,part in ipairs(model:GetDescendants()) do
  if part:IsA('BasePart') and part.Transparency<.9 then
   local size=part.Size-Vector3.new(.15,.15,.15)
   if math.min(size.X,size.Y,size.Z)>.05 then for _,hit in ipairs(workspace:GetPartBoundsInBox(part.CFrame,size,op)) do
    if hit.Transparency<.9 and (hit.Name:lower():find('partition') or hit.Name:lower():find('wall') or hit.Name:lower():find('window') or hit.Name:lower():find('balustrade') or hit.Name:find('stair') or hit.Name:find('Stair')) then error(model.Name..'/'..part.Name..' intersects '..hit.Name) end
   end end
  end
 end end end
end
assert(report.models==80 and report.furnishings==256 and report.screens==32 and report.windows>600)
assert(game.Lighting.LightingStyle==Enum.LightingStyle.Realistic and game.Lighting.EnvironmentSpecularScale==1)
print('[Prism spatial audit] '..game.HttpService:JSONEncode(report))
return true
