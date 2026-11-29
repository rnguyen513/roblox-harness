local R={}
function R.Create(id)
 local def=require(script.Parent.Config).WeaponById[id or "rifle"]
 local tool=Instance.new("Tool");tool.Name=def.name;tool:SetAttribute("ArsenalWeapon",true);tool:SetAttribute("WeaponId",def.id);tool.ToolTip="Automatic target lock inside combat range";tool.CanBeDropped=false
 local dark=Color3.fromRGB(32,42,49);local steel=Color3.fromRGB(84,103,113);local cyan=Color3.fromRGB(92,215,229)
 local function part(name,size,pos,color,material)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Material=material or Enum.Material.Metal
  p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Massless=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=tool;return p
 end
 local handle=part("Handle",Vector3.new(.26,.55,.34),Vector3.new(0,-.35,.2),dark)
 part("Receiver",Vector3.new(.43,.47,1.25),Vector3.new(0,0,0),dark)
 part("UpperRail",Vector3.new(.3,.1,1.5),Vector3.new(0,.3,-.1),steel)
 part("Barrel",Vector3.new(.2,.2,1.25),Vector3.new(0,.02,-1.2),steel)
 part("MuzzleBrake",Vector3.new(.33,.3,.42),Vector3.new(0,.02,-1.95),dark)
 part("Foregrip",Vector3.new(.24,.4,.25),Vector3.new(0,-.3,-.8),dark)
 part("Magazine",Vector3.new(.3,.55,.43),Vector3.new(0,-.44,-.25),steel)
 part("ShoulderStock",Vector3.new(.27,.33,.65),Vector3.new(0,.02,.83),dark)
 part("ButtPlate",Vector3.new(.4,.58,.15),Vector3.new(0,-.02,1.2),steel)
 part("OpticHousing",Vector3.new(.3,.3,.44),Vector3.new(0,.46,0),dark)
 part("OpticGlass",Vector3.new(.21,.2,.04),Vector3.new(0,.46,-.24),cyan,Enum.Material.Neon)
 for i=1,4 do part("CoolingFin",Vector3.new(.49,.05,.08),Vector3.new(0,.12,-.25-i*.15),steel) end
 part("ChargeStrip",Vector3.new(.02,.1,.7),Vector3.new(.23,.03,-.15),cyan,Enum.Material.Neon)
 if def.id=="rocket" then
  for _,name in ipairs({"Barrel","MuzzleBrake","OpticHousing","OpticGlass"}) do local p=tool:FindFirstChild(name);if p then p:Destroy() end end
  local function tube(name,length,radius,z,color)
   local p=part(name,Vector3.new(length,radius,radius),Vector3.new(0,.2,z),color);p.Shape=Enum.PartType.Cylinder;p.CFrame*=CFrame.Angles(0,math.pi/2,0);return p
  end
  tube("LaunchTube",3.8,.95,-.45,Color3.fromRGB(97,127,91))
  tube("BlastShield",.3,1.3,.9,dark)
  tube("MuzzleRim",.2,1.08,-2.35,Color3.fromRGB(240,168,55))
  tube("MuzzleBore",.04,.78,-2.46,dark)
  for _,z in ipairs({-.9,.35}) do tube("LauncherBand",.15,1.05,z,steel) end
  part("LauncherSight",Vector3.new(.15,.7,.4),Vector3.new(.57,.6,-.15),dark)
  part("SightGlass",Vector3.new(.18,.25,.12),Vector3.new(.57,.85,-.39),cyan,Enum.Material.Neon)
 elseif def.id=="ion" then
  for _,side in ipairs({-1,1}) do
   part("IonRail",Vector3.new(.14,.25,2.2),Vector3.new(side*.33,.15,-1.3),cyan,Enum.Material.Neon)
  end
  for z=1,4 do part("Coil",Vector3.new(.7,.75,.15),Vector3.new(0,.1,-z*.4),steel) end
 end
 require(script.Parent.Geometry).Separate(tool)
 local muzzle=Instance.new("Attachment");muzzle.Name="Muzzle";muzzle.Position=Vector3.new(0,.37,-2.37);muzzle.Parent=handle
 for _,p in ipairs(tool:GetChildren()) do if p:IsA("BasePart") and p~=handle then
  local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=p;weld.Parent=p
 end end
 tool.Grip=CFrame.new(0,-.2,.25);return tool
end
-- The same authored geometry is used by held weapons, display racks and UI illustrations.
function R.Display(parent,id)
 local tool=R.Create(id);local model=Instance.new("Model");model.Name="WeaponIllustration";model.Parent=parent
 for _,p in ipairs(tool:GetChildren()) do if p:IsA("BasePart") then
  for _,child in ipairs(p:GetChildren()) do child:Destroy() end
  p.Anchored=true;p.Parent=model
 end end
 tool:Destroy();model.WorldPivot=CFrame.new();return model
end
return R
