-- Generated templates are stored in the place; code controls scale, animation and faction details.
local A={}
function A.Clone(name,height,bottom,parent,rotation)
 local assets=game.ReplicatedStorage:FindFirstChild("BattleAssets")
 local template=assets and assets:FindFirstChild(name)
 if not template then return nil end
 local model=template:Clone()
 local _,size=model:GetBoundingBox()
 model:ScaleTo(model:GetScale()*height/size.Y)
 model:PivotTo(rotation or CFrame.new())
 local cf,scaled=model:GetBoundingBox()
 model:PivotTo(CFrame.new(Vector3.new(0,bottom+scaled.Y/2,0)-cf.Position)*model:GetPivot())
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("BasePart") then part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false end
  if part:IsA("SurfaceAppearance") then part.Color=Color3.fromRGB(148,155,167) end
 end
 model.Parent=parent;return model
end
function A.Legs(model,hipHeight)
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("BasePart") and string.find(string.lower(part.Name),"leg") then
   part:SetAttribute("WalkSide",math.sign(part.Position.X))
   part:SetAttribute("HipHeight",hipHeight)
  end
 end
end
function A.Fit(name,limits,bottom,parent,rotation)
 local assets=game.ReplicatedStorage:FindFirstChild("BattleAssets");local template=assets and assets:FindFirstChild(name)
 if not template then return nil end
 local _,size=template:GetBoundingBox()
 local ratio=math.min(limits.X/size.X,limits.Y/size.Y,limits.Z/size.Z)
 return A.Clone(name,size.Y*ratio,bottom,parent,rotation)
end
function A.Tint(model,color)
 for _,item in ipairs(model:GetDescendants()) do
  if item:IsA("SurfaceAppearance") then item.Color=color end
 end
end
function A.Arms(model,shoulderHeight,shoulderWidth)
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("BasePart") and string.find(string.lower(part.Name),"arm") then
   part:SetAttribute("ArmSide",math.sign(part.Position.X))
   part:SetAttribute("ShoulderHeight",shoulderHeight)
   part:SetAttribute("ShoulderWidth",shoulderWidth)
  end
 end
end
return A
