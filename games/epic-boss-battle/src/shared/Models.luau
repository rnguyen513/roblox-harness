-- Original procedural industrial models. Visual parts never participate in combat authority.
local M={}
M.Palette={
 steel=Color3.fromRGB(60,73,82),dark=Color3.fromRGB(33,43,51),edge=Color3.fromRGB(108,124,134),
 concrete=Color3.fromRGB(74,76,77),gold=Color3.fromRGB(232,164,63),cyan=Color3.fromRGB(91,217,231),
 hot=Color3.fromRGB(255,118,41),red=Color3.fromRGB(237,65,49),white=Color3.fromRGB(206,226,226),
}
local P=M.Palette
local Assets=require(script.Parent.AssetModels)
function M.Part(parent,name,size,cf,color,material,shape)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color or P.steel
 p.Material=material or Enum.Material.Metal;p.Anchored=true;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth
 if shape then p.Shape=shape end
 p.Parent=parent;return p
end
function M.Model(parent,name) local m=Instance.new("Model");m.Name=name;m.Parent=parent;return m end
function M.Glow(parent,name,size,cf,color)
 local p=M.Part(parent,name,size,cf,color,Enum.Material.Neon);p.CanCollide=false;return p
end
function M.Beam(parent,name,a,b,width,color,material)
 return M.Part(parent,name,Vector3.new(width,width,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),color,material)
end
function M.Label(part,text,color,size)
 local gui=Instance.new("BillboardGui");gui.Name="Label";gui.Size=UDim2.fromOffset(size or 220,55);gui.StudsOffset=Vector3.new(0,2.5,0)
 gui.MaxDistance=105;gui.AlwaysOnTop=false;gui.Parent=part
 local t=Instance.new("TextLabel");t.Name="Text";t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold
 t.TextSize=13;t.TextColor3=color or P.white;t.TextStrokeTransparency=.35;t.TextWrapped=true;t.Text=text;t.Parent=gui;return t
end
function M.Surface(part,text,color,face)
 local gui=Instance.new("SurfaceGui");gui.Name="Sign";gui.Face=face or Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
 gui.PixelsPerStud=28;gui.Parent=part
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(.94,.9);t.Position=UDim2.fromScale(.03,.05);t.BackgroundTransparency=1
 t.Text=text;t.TextColor3=color or P.white;t.Font=Enum.Font.GothamBold;t.TextScaled=true;t.Parent=gui;return t
end
function M.Prompt(part,action,object,hold)
 local p=Instance.new("ProximityPrompt");p.ActionText=action;p.ObjectText=object;p.HoldDuration=hold or .35
 p.MaxActivationDistance=11;p.RequiresLineOfSight=false;p.Parent=part;return p
end
function M.Cylinder(parent,name,size,cf,color,material)
 return M.Part(parent,name,size,cf,color,material,Enum.PartType.Cylinder)
end
function M.Machine(parent,def,cf)
 if def.prestige then return require(script.Parent.PrestigeFoundry).Machine(M,parent,def,cf) end
 local model=M.Model(parent,def.id);model:SetAttribute("Machine",def.id)
 local function part(name,size,pos,color,mat) return M.Part(model,name,size,cf*CFrame.new(pos),color,mat) end
 part("Foundation",Vector3.new(18,.7,17),Vector3.new(0,.35,0),P.dark)
 for _,x in ipairs({-8.5,8.5}) do
  part("EdgeRail",Vector3.new(.4,.4,17),Vector3.new(x,.8,0),P.edge)
  for z=-7,7,2 do part("HazardStripe",Vector3.new(.6,.08,1),Vector3.new(x,1,z),P.gold) end
 end
 if def.id=="intake" then
  for _,x in ipairs({-5,5}) do
   part("SpawnerPillar",Vector3.new(2,10,3),Vector3.new(x,5,-3),P.steel)
   part("SpawnerLight",Vector3.new(.3,7,.3),Vector3.new(x,5,-4.7),P.cyan,Enum.Material.Neon)
  end
  part("SpawnerCrosshead",Vector3.new(13,3,7),Vector3.new(0,10,-8),P.dark)
  part("CoreNozzle",Vector3.new(4,2,4),Vector3.new(0,8,-11),P.edge)
  part("EmitterAperture",Vector3.new(2.5,.2,2.5),Vector3.new(0,6.9,-11),P.cyan,Enum.Material.Neon)
  part("ChargeTank",Vector3.new(5,6,4),Vector3.new(0,4,3),P.steel)
  part("ChargeWindow",Vector3.new(3,4,.2),Vector3.new(0,4,5.1),P.cyan,Enum.Material.Neon)
 elseif def.id=="smelter" then
  local color=def.id=="reactor" and P.cyan or P.hot
  M.Cylinder(model,"Vessel",Vector3.new(10,9,9),cf*CFrame.new(0,6,-1)*CFrame.Angles(0,0,math.pi/2),P.steel)
  for _,y in ipairs({2,5,9}) do M.Cylinder(model,"Reinforcement",Vector3.new(.7,10,10),cf*CFrame.new(0,y,-1)*CFrame.Angles(0,0,math.pi/2),P.edge) end
  part("Core",Vector3.new(4,5,.4),Vector3.new(0,5,3.6),color,Enum.Material.Neon)
  for _,x in ipairs({-6,6}) do
   part("Pipe",Vector3.new(1,12,1),Vector3.new(x,6,-3),P.edge)
   part("Exhaust",Vector3.new(2,2,2),Vector3.new(x,12,-3),P.dark)
  end
  local light=Instance.new("PointLight");light.Color=color;light.Brightness=2;light.Range=19;light.Parent=model.Core
  local a=Instance.new("Attachment");a.Position=Vector3.new(0,1,0);a.Parent=model.Exhaust
  local smoke=Instance.new("ParticleEmitter");smoke.Name="ExhaustVapor";smoke.Texture="rbxasset://textures/particles/explosion01_smoke_main.dds";smoke.Rate=4;smoke.Lifetime=NumberRange.new(2,3);smoke.Speed=NumberRange.new(2,4)
  smoke.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,4)})
  smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.7),NumberSequenceKeypoint.new(1,1)})
  smoke.Color=ColorSequence.new(Color3.fromRGB(139,149,150));smoke.Parent=a
 elseif def.id=="press" or def.id=="barracks" or def.id=="reactor" then
  for _,x in ipairs({-6,6}) do part("Column",Vector3.new(2,11,3),Vector3.new(x,6,-1),P.steel) end
  part("Crosshead",Vector3.new(15,3,6),Vector3.new(0,12,-1),P.steel)
  part("PressHead",Vector3.new(8,2,6),Vector3.new(0,7,-1),P.edge)
  part("Ram",Vector3.new(2,4,2),Vector3.new(0,9,-1),P.gold)
  part("Workpiece",Vector3.new(5,1.5,4),Vector3.new(0,2,-1),P.edge)
  for _,x in ipairs({-5,5}) do part("SafetyLight",Vector3.new(.4,7,.4),Vector3.new(x,5,3),P.cyan,Enum.Material.Neon) end
 elseif def.id=="vehicle" or def.id=="mech" or def.id=="artillery" then
  for _,x in ipairs({-7,7}) do
   part("GantryLeg",Vector3.new(2,15,3),Vector3.new(x,8,-2),P.steel)
   part("Track",Vector3.new(2,1,14),Vector3.new(x,1,0),P.gold)
   for y=3,13,3 do part("Brace",Vector3.new(2.3,.6,3.3),Vector3.new(x,y,-2),P.edge) end
  end
  part("GantryBeam",Vector3.new(17,2,4),Vector3.new(0,16,-2),P.gold)
  part("Hoist",Vector3.new(4,2,4),Vector3.new(0,14,-2),P.dark)
  part("Cable",Vector3.new(.2,5,.2),Vector3.new(0,11,-2),P.edge)
  part("AssemblyChassis",Vector3.new(7,3,9),Vector3.new(0,3,0),P.steel)
  for _,x in ipairs({-4,4}) do
   part("RobotBase",Vector3.new(2,3,2),Vector3.new(x,2,4),P.gold)
   M.Beam(model,"RobotArm",(cf*CFrame.new(x,3,4)).Position,(cf*CFrame.new(x/2,6,0)).Position,.8,P.gold)
   part("WeldTip",Vector3.new(.5,.5,.5),Vector3.new(x/2,6,0),P.cyan,Enum.Material.Neon)
  end
 else
  part("ControlBunker",Vector3.new(13,7,10),Vector3.new(0,4,-1),P.steel)
  part("Window",Vector3.new(10,2,.3),Vector3.new(0,5,4.1),P.cyan,Enum.Material.Neon)
  part("Antenna",Vector3.new(.5,12,.5),Vector3.new(0,12,-1),P.edge)
  M.Cylinder(model,"Radar",Vector3.new(.8,7,7),cf*CFrame.new(0,17,-1)*CFrame.Angles(0,0,.6),P.white)
 end
 local template=({smelter="ArcFurnace"})[def.id]
 local casing=template and Assets.Fit(template,Vector3.new(13,14,14),1,model,CFrame.Angles(0,math.pi,0))
 if casing then
  casing.Name="DetailedCasing";model:SetAttribute("Detailed",true)
  casing:PivotTo(cf*CFrame.new(0,0,-1)*casing:GetPivot())
  Assets.Tint(casing,Color3.fromRGB(160,177,192))
  local removed={Hopper=true,HopperRim=true,OreBed=true,OreRock=true,Hydraulic=true,FeedChute=true,Vessel=true,Reinforcement=true}
  for _,item in ipairs(model:GetChildren()) do if removed[item.Name] then item:Destroy() end end
  local core=model:FindFirstChild("Core");if core then core.Transparency=1;core.PointLight.Brightness=.8 end
  local bounds,size=casing:GetBoundingBox();local proxy=M.Part(model,"MachineCollision",size*.8,bounds,P.dark);proxy.Transparency=1;proxy.CanQuery=false
 end
 local plaque=part("Identity",Vector3.new(14,1.7,.3),Vector3.new(0,2,8.6),P.dark)
 M.Surface(plaque,def.name,P.white,Enum.NormalId.Back)
 local display=part("ProductionDisplay",Vector3.new(8,1.3,.25),Vector3.new(0,4.2,8.6),P.dark)
 M.Surface(display,"STANDBY",P.cyan,Enum.NormalId.Back)
 require(script.Parent.MachineryDetail).Build(model,def,cf,M)
 require(script.Parent.Geometry).Separate(model)
 model.WorldPivot=cf;
 return model
end
local function baseUnit(parent,kind,color)
 local model=M.Model(parent,kind);local cf=CFrame.new()
 local function p(name,s,pos,c,mat) local part=M.Part(model,name,s,cf*CFrame.new(pos),c or color,mat);part.CanCollide=false;part.CanQuery=false;return part end
 local root=p("Root",Vector3.new(.2,.2,.2),Vector3.zero,P.dark);root.Transparency=1;model.PrimaryPart=root
 local infantry=kind=="rifle" or kind=="heavy"
 local height=({rifle=5.8,heavy=6.8,tank=4,rail=4.6,mech=11.5,drone=3.4})[kind] or 6
 local template=infantry and "Rifleman" or kind=="mech" and "AssaultWalker" or kind=="drone" and "RepairDrone" or "SiegeTank"
 local detailed=Assets.Clone(template,height,kind=="drone" and 2.5 or 0,model)
 if detailed then
  detailed.Name="ArmorAssembly"
  Assets.Tint(detailed,kind=="heavy" and Color3.fromRGB(137,153,170) or Color3.fromRGB(170,182,194))
  if kind=="drone" then
   p("IFFBeacon",Vector3.new(.3,.2,.3),Vector3.new(0,5.8,0),color,Enum.Material.Neon)
   p("RepairEmitter",Vector3.new(.4,.2,.4),Vector3.new(0,2.6,-.5),Color3.fromRGB(117,239,170),Enum.Material.Neon)
  elseif infantry or kind=="mech" then
   Assets.Legs(detailed,height*.52)
   p("IFFPanel",Vector3.new(.65,.3,.12)*(height/6),Vector3.new(0,height*.72,-height*.115),color,Enum.Material.Neon)
   if kind=="heavy" then
    for _,side in ipairs({-1,1}) do
     p("HeavyPauldron",Vector3.new(.7,.65,1.3),Vector3.new(side*1.25,5.05,0),color)
     p("AmmoPack",Vector3.new(.65,1.7,.7),Vector3.new(side*.55,3.6,1.05),P.dark)
    end
    p("HeavyBarrel",Vector3.new(.3,.3,2.4),Vector3.new(.85,3.65,-1.8),P.dark)
   end
  else
   for _,side in ipairs({-1,1}) do
    p("FactionArmor",Vector3.new(.15,.7,1.5),Vector3.new(side*2.15*(height/4),1.85*(height/4),.2),color)
   end
   if kind=="rail" then
    p("RailHousing",Vector3.new(1.4,.7,5.3),Vector3.new(0,3.8,-2.7),P.dark)
    for _,side in ipairs({-1,1}) do
     p("InductionRail",Vector3.new(.18,.25,5.8),Vector3.new(side*.5,4.1,-3.2),P.cyan,Enum.Material.Neon)
     for z=-4,0 do p("MagneticCoil",Vector3.new(.25,.8,.35),Vector3.new(side*.8,3.85,z),P.edge) end
    end
   end
  end
  model:PivotTo(CFrame.new());return model
 end
 if kind=="tank" or kind=="rail" then
  p("Hull",Vector3.new(4.2,1.5,6),Vector3.new(0,1.8,0),color)
  for _,x in ipairs({-2.1,2.1}) do
   p("Track",Vector3.new(1,1.5,6.6),Vector3.new(x,1,0),P.dark)
   for z=-2.5,2.5,1 do
    local w=M.Cylinder(model,"RoadWheel",Vector3.new(.3,1.1,1.1),CFrame.new(x*1.22,1,z),P.edge);w.CanCollide=false;w.CanQuery=false
   end
  end
  p("Turret",Vector3.new(3,1.2,3),Vector3.new(0,3,0),P.steel)
  p("Barrel",Vector3.new(kind=="rail" and .7 or .5,.5,5),Vector3.new(0,3.1,-3),P.dark)
  p("Muzzle",Vector3.new(.7,.65,.7),Vector3.new(0,3.1,-5.5),kind=="rail" and P.cyan or P.gold,Enum.Material.Neon)
  p("Hatch",Vector3.new(1.5,.3,1.5),Vector3.new(0,3.8,.2),P.edge)
  for _,x in ipairs({-1.6,1.6}) do p("Headlamp",Vector3.new(.5,.3,.2),Vector3.new(x,2,-3.1),P.white,Enum.Material.Neon) end
 elseif kind=="drone" then
  p("DroneCore",Vector3.new(2.2,.8,2.3),Vector3.new(0,4,0),P.steel)
  for _,x in ipairs({-1.6,1.6}) do for _,z in ipairs({-1.3,1.3}) do
   local rotor=M.Cylinder(model,"DuctedFan",Vector3.new(.45,1.8,1.8),CFrame.new(x,4,z)*CFrame.Angles(0,0,math.pi/2),P.dark);rotor.CanCollide=false;rotor.CanQuery=false
   p("FanHub",Vector3.new(.3,.3,.3),Vector3.new(x,4.2,z),color)
  end end
  p("Optics",Vector3.new(1,.25,.15),Vector3.new(0,4,-1.3),P.cyan,Enum.Material.Neon)
  p("RepairArm",Vector3.new(.3,1.2,.3),Vector3.new(0,3,0),P.edge)
  p("RepairEmitter",Vector3.new(.5,.2,.5),Vector3.new(0,2.4,0),Color3.fromRGB(117,239,170),Enum.Material.Neon)
 else
  local s=kind=="mech" and 2.3 or kind=="heavy" and 1.25 or 1
  p("Torso",Vector3.new(2,2.3,1)*s,Vector3.new(0,3.3,0)*s,color)
  p("ChestPlate",Vector3.new(1.7,1.2,.35)*s,Vector3.new(0,3.5,-.65)*s,P.edge)
  p("Head",Vector3.new(1.25,1.1,1.1)*s,Vector3.new(0,5,0)*s,P.dark)
  p("Visor",Vector3.new(1,.22,.15)*s,Vector3.new(0,5.1,-.6)*s,P.cyan,Enum.Material.Neon)
  for _,side in ipairs({-1,1}) do
   p(side<0 and "LeftLeg" or "RightLeg",Vector3.new(.75,2,.8)*s,Vector3.new(side*.6,1.15,0)*s,P.dark)
   p("Knee",Vector3.new(.8,.6,.3)*s,Vector3.new(side*.6,1.35,-.5)*s,color)
   p("Boot",Vector3.new(.9,.45,1.25)*s,Vector3.new(side*.6,.25,-.15)*s,P.dark)
   p("Arm",Vector3.new(.65,1.8,.75)*s,Vector3.new(side*1.4,3.3,-.1)*s,color)
   p("Shoulder",Vector3.new(1,.6,1.3)*s,Vector3.new(side*1.4,4.25,0)*s,P.edge)
  end
  p("Weapon",Vector3.new(.5,.5,2.8)*s,Vector3.new(1.35,3.3,-1.65)*s,P.dark)
  p("Muzzle",Vector3.new(.25,.25,.4)*s,Vector3.new(1.35,3.3,-3.1)*s,P.gold,Enum.Material.Neon)
  p("Backpack",Vector3.new(1.5,1.8,.7)*s,Vector3.new(0,3.4,.8)*s,P.dark)
  if kind=="mech" then
   for _,x in ipairs({-1.5,1.5}) do p("MissilePod",Vector3.new(1,1.4,2)*s,Vector3.new(x,4.5,.2)*s,P.dark) end
  end
 end
 model:PivotTo(CFrame.new());return model
end
function M.Unit(parent,kind,color,prestige,mutated)
 local def=require(script.Parent.Config).UnitById[kind]
 local model=def and def.design and require(script.Parent.PrestigeUnits).Build(M,parent,def) or baseUnit(parent,kind,color)
 require(script.Parent.Geometry).Separate(model)
 require(script.Parent.PrestigeAppearance).Unit(model,kind,prestige,mutated)
 return model
end
function M.Boss(parent,wave,def)
 local model=M.Model(parent,"BossVisual");local scale=require(script.Parent.Config).BossScale(wave)
 local function p(name,size,pos,color,mat)
  local part=M.Part(model,name,size*scale,CFrame.new(pos*scale),color or P.dark,mat);part.CanCollide=false;part.CanQuery=false
  if name=="UpperArm" or name=="Forearm" or name=="Gauntlet" or name=="Finger" or name=="ArmCore" then part:SetAttribute("ArmSide",math.sign(pos.X)) end
  return part
 end
 local root=p("Root",Vector3.new(1,1,1),Vector3.zero);root.Transparency=1;model.PrimaryPart=root
 for _,s in ipairs({-1,1}) do
  p("Foot",Vector3.new(8,3,13),Vector3.new(s*7,2,-2),P.dark)
  p("Shin",Vector3.new(5,11,6),Vector3.new(s*7,9,0),P.steel)
  p("ShinPlate",Vector3.new(6,8,1.3),Vector3.new(s*7,9,-3.3),P.edge)
  p("Knee",Vector3.new(6,4,7),Vector3.new(s*7,16,0),P.dark)
  p("Thigh",Vector3.new(5,9,6),Vector3.new(s*6,21,0),P.steel)
  p("HipJoint",Vector3.new(5,5,6),Vector3.new(s*6,25,0),P.dark)
  p("Shoulder",Vector3.new(9,7,11),Vector3.new(s*14,36,0),P.steel)
  p("ShoulderPlate",Vector3.new(10,2,12),Vector3.new(s*14,40,0),P.edge)
  p("UpperArm",Vector3.new(5,9,6),Vector3.new(s*15,29,0),P.dark)
  p("Forearm",Vector3.new(7,10,8),Vector3.new(s*16,21,-1),P.steel)
  p("Gauntlet",Vector3.new(8,5,9),Vector3.new(s*16,15,-2),P.dark)
  p("ArmCore",Vector3.new(.4,6,5),Vector3.new(s*19.6,21,-1),def.color,Enum.Material.Neon)
  for j=1,3 do p("Finger",Vector3.new(1.8,4,2),Vector3.new(s*16+(j-2)*2.1,12,-5),P.edge) end
  for j=1,3 do p("ShoulderVent",Vector3.new(1.5,.3,5),Vector3.new(s*14+(j-2)*2.5,41.1,0),def.color,Enum.Material.Neon) end
 end
 p("Pelvis",Vector3.new(16,6,9),Vector3.new(0,25,0),P.dark)
 p("Torso",Vector3.new(21,14,12),Vector3.new(0,34,0),P.steel)
 p("Breastplate",Vector3.new(22,7,2),Vector3.new(0,36,-6),P.dark)
 p("ReactorHousing",Vector3.new(8,9,2),Vector3.new(0,33,-7),P.edge)
 p("ReactorCore",Vector3.new(5,6,1),Vector3.new(0,33,-8.2),def.color,Enum.Material.Neon)
 for y=28,38,2 do p("ReactorGrille",Vector3.new(8,.4,.5),Vector3.new(0,y,-8.9),P.dark) end
 p("Neck",Vector3.new(5,3,5),Vector3.new(0,43,0),P.dark)
 p("Head",Vector3.new(10,7,9),Vector3.new(0,47,0),P.dark)
 p("Crown",Vector3.new(12,2,10),Vector3.new(0,51,0),P.edge)
 p("EyeSlit",Vector3.new(8,1,1),Vector3.new(0,48,-5),def.color,Enum.Material.Neon)
 p("Faceplate",Vector3.new(5,4,2),Vector3.new(0,44.5,-5),P.steel)
 for _,s in ipairs({-1,1}) do
  p("Horn",Vector3.new(2,9,2),Vector3.new(s*6,53,0),P.steel)
  p("CoolingTower",Vector3.new(4,16,4),Vector3.new(s*6,40,8),P.dark)
  p("CoolingGlow",Vector3.new(4.1,1,4.1),Vector3.new(s*6,48,8),def.color,Enum.Material.Neon)
 end
 local assets=game.ReplicatedStorage:FindFirstChild("BattleAssets")
 local fullBody=def.model and Assets.Clone(def.model,60*scale,0,model)
 local template=assets and assets:FindFirstChild("IronWardenBody")
 if fullBody then
  for _,part in ipairs(model:GetChildren()) do if part~=root and part~=fullBody then part:Destroy() end end
  fullBody.Name="ArmoredBody";Assets.Arms(fullBody,45*scale,12*scale);Assets.Tint(fullBody,Color3.fromRGB(137,146,163))
  local torso=fullBody:FindFirstChild("torso_geom",true)
  local corePosition=torso and Vector3.new(0,torso.Position.Y+torso.Size.Y*.06,torso.Position.Z-torso.Size.Z/2-.15)/scale or Vector3.new(0,38,-6.1)
  p("ReactorCore",Vector3.new(3,3,.3),corePosition,def.color,Enum.Material.Neon).Shape=Enum.PartType.Ball
  local head=fullBody:FindFirstChild("head_geom",true)
  if head then
   local eye=Vector3.new(head.Position.X,head.Position.Y,head.Position.Z-head.Size.Z/2-.15)/scale
   p("EyeSlit",Vector3.new(head.Size.X/scale*.5,.5,.25),eye,def.color,Enum.Material.Neon)
  end
 elseif template then
  local keep={Root=true,Foot=true,Shin=true,ShinPlate=true,Knee=true,Thigh=true,HipJoint=true,Pelvis=true}
  for _,part in ipairs(model:GetChildren()) do if not keep[part.Name] then part:Destroy() end end
  local body=template:Clone();body.Name="ArmoredBody";body:ScaleTo(1.55*scale)
  body:PivotTo(CFrame.Angles(0,math.pi,0)*body:GetPivot())
  local bodyCF,size=body:GetBoundingBox();local target=Vector3.new(0,26*scale+size.Y/2,0)
  body:PivotTo(CFrame.new(target-bodyCF.Position)*body:GetPivot());body.Parent=model
  Assets.Tint(body,Color3.fromRGB(137,146,163))
  for _,part in ipairs(body:GetDescendants()) do if part:IsA("BasePart") then
   part.Anchored=true;part.CanCollide=false;part.CanQuery=false
   local name=string.lower(part.Name)
   if string.find(name,"arm") then part:SetAttribute("ArmSide",math.sign(part.Position.X)) end
  end end
  p("ReactorCore",Vector3.new(3.5,3.5,.3),Vector3.new(0,40,-8.4),def.color,Enum.Material.Neon).Shape=Enum.PartType.Ball
  p("EyeSlit",Vector3.new(4,.45,.25),Vector3.new(0,53,-5.8),def.color,Enum.Material.Neon)
  -- Purpose-built load-bearing legs match the width and weight of the torso.
  for _,part in ipairs(model:GetChildren()) do if keep[part.Name] and part~=root then part:Destroy() end end
  for _,side in ipairs({-1,1}) do
   p("SiegeBoot",Vector3.new(10,4,15),Vector3.new(side*7,2,-2),P.dark)
   p("ToeArmor",Vector3.new(10.5,2,5),Vector3.new(side*7,3,-8),P.edge)
   p("ArmoredShin",Vector3.new(8,11,8),Vector3.new(side*7,9.5,0),P.steel)
   p("ShinFace",Vector3.new(8.5,8,1.5),Vector3.new(side*7,10,-4.5),P.edge)
   p("KneeGuard",Vector3.new(9,5,9),Vector3.new(side*7,16,0),P.dark)
   local joint=M.Cylinder(model,"KneeBearing",Vector3.new(9.8,4.5,4.5)*scale,CFrame.new(side*7*scale,16*scale,0),P.edge);joint.CanCollide=false;joint.CanQuery=false
   for _,dx in ipairs({-4.8,4.8}) do
    local hub=M.Cylinder(model,"KneeHub",Vector3.new(.3,2.6,2.6)*scale,CFrame.new((side*7+dx)*scale,16*scale,0),P.dark);hub.CanCollide=false;hub.CanQuery=false
   end
   local plate=Instance.new("WedgePart");plate.Name="SlopedShinArmor";plate.Size=Vector3.new(8.6,8,2)*scale;plate.CFrame=CFrame.new(side*7*scale,10*scale,-4.5*scale);plate.Color=P.edge;plate.Material=Enum.Material.Metal;plate.Anchored=true;plate.CanCollide=false;plate.CanQuery=false;plate.Parent=model
   for _,dx in ipairs({-2.5,2.5}) do
    p("ArmorFastener",Vector3.new(.5,.5,.35),Vector3.new(side*7+dx,13,-5.7),P.dark)
    p("AnkleBrace",Vector3.new(1.4,3,7),Vector3.new(side*7+dx,4,0),P.steel)
   end
   for j=1,3 do p("KneeHazardStripe",Vector3.new(1,.7,.2),Vector3.new(side*7+(j-2)*1.7,17,-4.6),P.gold) end
   p("ReinforcedThigh",Vector3.new(8,10,8),Vector3.new(side*6.5,22,0),P.steel)
   for _,dx in ipairs({-3,3}) do
    p("LegHydraulic",Vector3.new(.8,14,.8),Vector3.new(side*7+dx,12,3.8),P.edge)
    p("HydraulicSleeve",Vector3.new(1.3,6,1.3),Vector3.new(side*7+dx,9,3.8),P.dark)
   end
   p("LegReactorStrip",Vector3.new(1,6,.2),Vector3.new(side*7,10,-5.3),def.color,Enum.Material.Neon)
   for y=7,13,2 do p("ShinVent",Vector3.new(5,.4,.25),Vector3.new(side*7,y,-5.35),P.dark) end
  end
  p("ArmoredPelvis",Vector3.new(20,6,11),Vector3.new(0,26,0),P.dark)
  p("AbdominalPlate",Vector3.new(12,6,2),Vector3.new(0,29,-4.7),P.steel)
  p("WaistCore",Vector3.new(6,1,.3),Vector3.new(0,29,-5.8),def.color,Enum.Material.Neon)

 end
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("BasePart") and part~=root and part.Position.Y<26*scale and math.abs(part.Position.X)>3*scale and not part:GetAttribute("ArmSide") then part:SetAttribute("BossLegSide",math.sign(part.Position.X)) end
 end
 local l=Instance.new("PointLight");l.Color=def.color;l.Brightness=.8;l.Range=24;l.Parent=model.ReactorCore
 require(script.Parent.Geometry).Separate(model)
 model:PivotTo(CFrame.new(0,1,0));return model
end
return M
