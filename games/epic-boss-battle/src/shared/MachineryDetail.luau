-- Mechanical surface detail, instruments and assembly workpieces.
local Detail={}
function Detail.Build(model,def,cf,M)
 local P=M.Palette
 local function part(name,size,pos,color,material)
  local p=M.Part(model,name,size,cf*CFrame.new(pos),color or P.edge,material);return p
 end
 local function cylinder(name,size,pos,rotation,color)
  return M.Cylinder(model,name,size,cf*CFrame.new(pos)*(rotation or CFrame.new()),color or P.edge)
 end
 local function bolts(x,y,z,dx,dz,count)
  for i=0,count-1 do
   cylinder("Fastener",Vector3.new(.18,.28,.28),Vector3.new(x+dx*i,y,z+dz*i),CFrame.Angles(0,0,math.pi/2),P.dark)
  end
 end
 -- Mounting feet, base fasteners and individually plated service panels.
 for _,x in ipairs({-7,7}) do
  for _,z in ipairs({-6,6}) do
   part("MountingFoot",Vector3.new(2,.4,2),Vector3.new(x,1,z),P.edge)
   bolts(x-.5,1.26,z-.5,1,0,2);bolts(x-.5,1.26,z+.5,1,0,2)
  end
 end
 local console=part("ControlPedestal",Vector3.new(2.4,3.8,1.8),Vector3.new(6,2.8,6),P.steel)
 local face=part("ControlFace",Vector3.new(2.2,1.8,.15),Vector3.new(6,4.2,7),P.dark)
 M.Surface(face,"SYSTEM\nONLINE",P.cyan,Enum.NormalId.Back)
 for i=1,3 do
  local c=i==1 and P.red or i==2 and P.gold or P.cyan
  local lamp=part("ControlButton",Vector3.new(.3,.3,.18),Vector3.new(5.3+(i-1)*.7,3,7),c,Enum.Material.Neon);lamp.CanCollide=false
 end
 local kill=part("EmergencyStop",Vector3.new(.5,.5,.22),Vector3.new(6,2.3,7),P.red)
 for _,x in ipairs({-5,5}) do
  part("ServicePlate",Vector3.new(2.8,2,.18),Vector3.new(x,2.5,8.8),P.steel)
  for y=2,3,.35 do part("VentSlat",Vector3.new(2.2,.1,.08),Vector3.new(x,y,8.94),P.dark) end
 end
 if def.id=="intake" then
  for _,x in ipairs({-5.5,5.5}) do
   cylinder("FieldCoil",Vector3.new(4,2.5,2.5),Vector3.new(x,7,-6),CFrame.Angles(0,0,math.pi/2),P.edge)
   for y=5.5,8.5,1 do part("CoilBand",Vector3.new(2.6,.18,2.6),Vector3.new(x,y,-6),P.cyan,Enum.Material.Neon) end
  end
  for i=1,4 do part("ChargeGauge",Vector3.new(.5,.7,.2),Vector3.new((i-2.5)*.7,4,5.3),P.white,Enum.Material.Neon) end
 elseif def.id=="barracks" then
  if model:FindFirstChild("PressHead") then model.PressHead:Destroy() end
  if model:FindFirstChild("Ram") then model.Ram:Destroy() end
  local unit=M.Unit(model,"rifle",Color3.fromRGB(104,126,134));unit.Name="AssemblyWorkpiece";unit:PivotTo(cf*CFrame.new(0,2.8,-1)*CFrame.Angles(0,math.pi,0))
  part("ScannerBridge",Vector3.new(9,.5,1),Vector3.new(0,10,1),P.dark)
  for _,x in ipairs({-3.5,3.5}) do
   part("ScannerRail",Vector3.new(.35,7,.35),Vector3.new(x,6,1),P.edge)
   part("ScannerEmitter",Vector3.new(.3,2,.3),Vector3.new(x,6.2,1),P.cyan,Enum.Material.Neon)
   M.Beam(model,"Manipulator",cf:PointToWorldSpace(Vector3.new(x,4,-4)),cf:PointToWorldSpace(Vector3.new(x/2,6,-1)),.5,P.gold)
  end
 elseif def.id=="press" then
  for _,x in ipairs({-3,3}) do
   cylinder("HydraulicSleeve",Vector3.new(4,1.4,1.4),Vector3.new(x,10,-1),CFrame.Angles(0,0,math.pi/2),P.gold)
   cylinder("PistonRod",Vector3.new(3,.6,.6),Vector3.new(x,7.5,-1),CFrame.Angles(0,0,math.pi/2),P.white)
  end
  local work=M.Unit(model,"heavy",P.edge);work.Name="AssemblyWorkpiece";work:PivotTo(cf*CFrame.new(0,1,-1)*CFrame.Angles(0,math.pi,0))
  for x=-2,2 do cylinder("ShellCasing",Vector3.new(1.6,.35,.35),Vector3.new(x,3.5,0),CFrame.Angles(0,0,math.pi/2),P.gold) end
 elseif def.id=="reactor" then
  local drone=M.Unit(model,"drone",P.cyan);drone.Name="AssemblyWorkpiece";drone:PivotTo(cf*CFrame.new(0,1,0))
  for _,x in ipairs({-4,4}) do
   part("DockChargingRail",Vector3.new(.4,1,9),Vector3.new(x,3,0),P.cyan,Enum.Material.Neon)
   M.Beam(model,"DockManipulator",cf:PointToWorldSpace(Vector3.new(x,3,-4)),cf:PointToWorldSpace(Vector3.new(x/2,6,0)),.6,P.gold)
  end
 elseif def.id=="vehicle" or def.id=="mech" or def.id=="artillery" then
  if model:FindFirstChild("AssemblyChassis") then model.AssemblyChassis:Destroy() end
  local kind=def.id=="vehicle" and "tank" or def.id=="mech" and "mech" or "rail"
  local unit=M.Unit(model,kind,Color3.fromRGB(110,127,136));unit.Name="AssemblyWorkpiece";unit:PivotTo(cf*CFrame.new(0,1.2,0)*CFrame.Angles(0,math.pi,0))
  for _,x in ipairs({-7,7}) do
   for y=3,13,2 do
    part("ColumnPlate",Vector3.new(2.1,.16,3.1),Vector3.new(x,y,-2),P.dark)
   end
  end
  for _,tip in ipairs(model:GetChildren()) do if tip.Name=="WeldTip" then
   local a=Instance.new("Attachment");a.Parent=tip
   local e=Instance.new("ParticleEmitter");e.Name="Welding";e.Texture="rbxasset://textures/particles/sparkles_main.dds";e.Color=ColorSequence.new(Color3.fromRGB(173,232,255));e.LightEmission=1
   e.Rate=8;e.Lifetime=NumberRange.new(.15,.4);e.Speed=NumberRange.new(2,5);e.SpreadAngle=Vector2.new(75,75);e.Acceleration=Vector3.new(0,-12,0);e.Size=NumberSequence.new(.15);e.Parent=a
  end end
 end
end
return Detail
