local plot=workspace.PrismWorld.Plots.Plot1
local L=require(game.ReplicatedStorage.Prism.Layout)
local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Include;op.FilterDescendantsInstances={plot.Architecture,plot.GrandStair};op.RespectCanCollide=true
local hits={};local seen={}
for _,group in ipairs({plot.Built,plot.Decorations}) do
 for _,model in ipairs(group:GetChildren()) do
  for _,part in ipairs(model:GetDescendants()) do
   if part:IsA('BasePart') and part.Transparency<.9 then
    local size=part.Size-Vector3.new(.15,.15,.15)
    if math.min(size.X,size.Y,size.Z)>.05 then
     for _,hit in ipairs(workspace:GetPartBoundsInBox(part.CFrame,size,op)) do
      if hit.Transparency<.9 and (hit.Name:lower():find('wall') or hit.Name:lower():find('window') or hit.Name:lower():find('balustrade') or hit.Name:find('stair') or hit.Name:find('Stair')) then
       local key=model.Name..' / '..part.Name..' / '..hit.Name
       if not seen[key] then seen[key]=true;table.insert(hits,{model=model.Name,part=part.Name,obstacle=hit.Name,position=tostring(L.Local(plot,part.Position))}) end
      end
     end
    end
   end
  end
 end
end
print('[Visual intersections] '..game.HttpService:JSONEncode(hits));return true
