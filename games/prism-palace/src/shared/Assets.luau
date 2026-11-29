-- Studio-authored templates are saved in PrismPalace.rbxl, separately from Rojo code.
local M={}
function M.Place(name,parent,cf)
 local assets=game:GetService('ReplicatedStorage'):FindFirstChild('PrismAssets')
 local template=assets and assets:FindFirstChild(name)
 if not template then return nil end
 local model=template:Clone();model.Name=name;model.Parent=parent
 model:PivotTo(cf*template:GetPivot())
 local footprint=Instance.new('Part');footprint.Name='FurnitureFootprint';footprint.Size=name=='LoungeChair' and Vector3.new(2.8,1.1,2.2) or Vector3.new(1.8,1.7,1.8);footprint.CFrame=cf*CFrame.new(0,footprint.Size.Y/2,0);footprint.Anchored=true;footprint.Transparency=1;footprint.CanTouch=false;footprint.CastShadow=false;footprint.Parent=model
 return model
end
return M
