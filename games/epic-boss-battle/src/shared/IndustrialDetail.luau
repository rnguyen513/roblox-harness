-- Architectural layers and utility infrastructure shared by all foundries.
local M=require(script.Parent.Models)
local P=M.Palette
local D={}
function D.Factory(plot,cf,color,index)
 local detail=M.Model(plot,"Infrastructure")
 local function part(name,size,pos,c,mat) return M.Part(detail,name,size,cf*CFrame.new(pos),c or P.steel,mat) end
 local function beam(name,a,b,w,c) return M.Beam(detail,name,cf:PointToWorldSpace(a),cf:PointToWorldSpace(b),w,c or P.steel) end
 for _,side in ipairs({-1,1}) do
  for y=2,8,2 do
   local stripe=part("GateHazardPaint",Vector3.new(1.7,.65,.08),Vector3.new(side*12,y,-49.56),P.gold,Enum.Material.SmoothPlastic)
   stripe.CFrame*=CFrame.Angles(0,0,.3);stripe.CanCollide=false
  end
  local housing=part("GateStatusHousing",Vector3.new(1.5,1.6,.35),Vector3.new(side*12,10.8,-49.7),P.dark);housing.CanCollide=false
  local lamp=part("GateClearanceLamp",Vector3.new(.6,.9,.4),Vector3.new(side*12,10.8,-49.9),color,Enum.Material.Neon);lamp.CanCollide=false
  for _,y in ipairs({.8,12.2}) do
   for _,dx in ipairs({-.6,.6}) do
    local bolt=M.Cylinder(detail,"GateAnchorBolt",Vector3.new(.12,.3,.3),cf*CFrame.new(side*12+dx,y,-49.6)*CFrame.Angles(0,math.pi/2,0),P.edge)
    bolt.CanCollide=false
   end
  end
 end
 -- Structural portal frames remain open to the arena and camera.
 for _,z in ipairs({-40,15,44}) do
  for _,x in ipairs({-43,43}) do
   part("ColumnFooting",Vector3.new(4,1,4),Vector3.new(x,1.2,z),P.concrete,Enum.Material.Concrete)
   part("IBeamColumn",Vector3.new(1.2,30,1.5),Vector3.new(x,15.5,z),P.steel)
   for _,dx in ipairs({-.8,.8}) do part("ColumnFlange",Vector3.new(.2,30,2),Vector3.new(x+dx,15.5,z),P.edge) end
   part("SafetySleeve",Vector3.new(2,4,2.2),Vector3.new(x,3,z),P.gold)
   part("Gusset",Vector3.new(3,.3,4),Vector3.new(x,29.5,z),P.edge)
  end
  part("RoofChord",Vector3.new(87,1.2,1.5),Vector3.new(0,31,z),P.steel)
  part("RoofChord",Vector3.new(87,.6,1.5),Vector3.new(0,27.5,z),P.edge)
  for x=-40,32,8 do
   beam("TrussWeb",Vector3.new(x,27.5,z),Vector3.new(x+4,31,z),.45,P.edge)
   beam("TrussWeb",Vector3.new(x+4,31,z),Vector3.new(x+8,27.5,z),.45,P.edge)
  end
  for _,x in ipairs({-26,0,26}) do
   local lamp=M.Glow(detail,"TaskLight",Vector3.new(7,.25,1.1),cf*CFrame.new(x,27.2,z),Color3.fromRGB(226,234,228))
   local light=Instance.new("PointLight");light.Color=Color3.fromRGB(213,223,222);light.Brightness=.8;light.Range=28;light.Shadows=false;light.Parent=lamp
  end
 end
 -- Side walls with inset panels, air handling, cable troughs and access hatches.
 for _,x in ipairs({-45,45}) do
  if x<0 then
   part("LowBlastWall",Vector3.new(1.5,4,50),Vector3.new(x,3,-22),P.concrete,Enum.Material.Concrete)
   part("LowBlastWall",Vector3.new(1.5,4,30),Vector3.new(x,3,32),P.concrete,Enum.Material.Concrete)
  else part("LowBlastWall",Vector3.new(1.5,4,94),Vector3.new(x,3,0),P.concrete,Enum.Material.Concrete) end
  for z=-36,36,12 do
   if x<0 and z==12 then continue end
   part("WallPanel",Vector3.new(1.7,2.5,10),Vector3.new(x,3.1,z),P.steel)
   part("WallSeam",Vector3.new(1.8,3,.15),Vector3.new(x,3.2,z+5.5),P.edge)
  end
  part("CableTray",Vector3.new(2,.6,94),Vector3.new(x*.95,6,0),P.dark)
  for z=-42,42,6 do part("CableTraySupport",Vector3.new(3,.25,.3),Vector3.new(x*.96,5.5,z),P.edge) end
  part("RoofRail",Vector3.new(1.3,1.5,86),Vector3.new(x*.95,32,0),P.gold)
 end
 -- Utility spine connects three rows of manufacturing equipment.
 for _,x in ipairs({-32,32}) do
  part("UtilityPipe",Vector3.new(.6,.6,81),Vector3.new(x,1.8,0),P.edge)
  part("CoolantLine",Vector3.new(.25,.25,81),Vector3.new(x+1,1.8,0),color,Enum.Material.Neon)
  for z=-36,36,12 do
   part("PipeCollar",Vector3.new(1,.9,.5),Vector3.new(x,1.8,z),P.gold)
  end
 end
 for _,z in ipairs({42,18,-6,-32}) do
  for x=-29,29,3 do part("WalkwayMarking",Vector3.new(1.4,.04,.22),Vector3.new(x,1.06,z),Color3.fromRGB(189,188,152),Enum.Material.SmoothPlastic) end
 end
 -- Service corner: switchgear, pressure vessels, firefighting equipment and storage.
 for i=1,3 do
  local z=-20+i*8
  part("SwitchCabinet",Vector3.new(3,5,5),Vector3.new(-41,3.5,z),Color3.fromRGB(77,93,101))
  part("CabinetDoor",Vector3.new(.15,4,4),Vector3.new(-39.4,3.5,z),P.edge)
  part("Handle",Vector3.new(.3,1,.2),Vector3.new(-39.2,3.3,z+1.2),P.dark)
  part("StatusLamp",Vector3.new(.3,.25,.6),Vector3.new(-39.1,4.8,z),color,Enum.Material.Neon)
 end
 part("TankServiceApron",Vector3.new(13,.6,24),Vector3.new(52,.2,32),P.concrete,Enum.Material.Concrete)
 for i=1,3 do
  local z=20+i*6
  M.Cylinder(detail,"PressureTank",Vector3.new(6,3,3),cf*CFrame.new(52,4,z)*CFrame.Angles(0,0,math.pi/2),P.edge)
  part("TankBand",Vector3.new(3.2,.5,3.2),Vector3.new(52,3,z),P.dark)
  part("Valve",Vector3.new(.4,1,.4),Vector3.new(52,7.5,z),P.gold)
 end
 for i=1,4 do
  local x=25+(i%2)*5;local z=55+math.floor(i/2)*4
  part("SupplyCrate",Vector3.new(4,3,3.5),Vector3.new(x,2.5,z),Color3.fromRGB(75,91,79))
  for _,dx in ipairs({-1.5,1.5}) do part("CrateBand",Vector3.new(.25,3.1,3.6),Vector3.new(x+dx,2.5,z),P.dark) end
 end
 local plaque=part("FactoryDesignation",Vector3.new(8,4,.25),Vector3.new(-32,9,47),P.dark)
 M.Surface(plaque,"F-0"..index.."\nHEAVY INDUSTRIES",color)
 local record=part("ServiceRecord",Vector3.new(10,3.6,.3),Vector3.new(-32,4.8,47),P.dark)
 M.Surface(record,"SERVICE RECORD\nFIRST DEPLOYMENT",P.white)
 for j=1,5 do
  local stripe=part("ServiceStripe"..j,Vector3.new(1,.2,.32),Vector3.new(-35+(j-1)*1.5,2.5,47),P.edge)
  stripe.CanCollide=false
 end
 local safety=part("SafetyBoard",Vector3.new(8,3,.25),Vector3.new(32,10,47),P.gold)
 M.Surface(safety,"CAUTION\nAUTOMATED ASSEMBLY",P.dark)
 -- Small maintenance light fixtures make the floor readable under the roof trusses.
 for _,x in ipairs({-40,40}) do
  local lamp=M.Glow(detail,"FloorWash",Vector3.new(.3,1.3,2),cf*CFrame.new(x,4,-30),color)
  local l=Instance.new("PointLight");l.Color=color;l.Range=19;l.Brightness=.6;l.Parent=lamp
 end
 return detail
end
function D.Arena(arena)
 local infrastructure=M.Model(arena,"DefenseInfrastructure")
 for i=0,7 do
  local a=i*math.pi/4+math.pi/8;local x,z=math.sin(a)*108,math.cos(a)*108
  local cf=CFrame.new(x,0,z)*CFrame.Angles(0,a,0)
  M.Part(infrastructure,"PylonBase",Vector3.new(9,3,9),cf*CFrame.new(0,1,0),P.concrete,Enum.Material.Concrete)
  M.Part(infrastructure,"ContainmentPylon",Vector3.new(4,25,4),cf*CFrame.new(0,14,0),P.steel)
  M.Part(infrastructure,"EmitterCrown",Vector3.new(7,3,7),cf*CFrame.new(0,27,0),P.dark)
  M.Glow(infrastructure,"Emitter",Vector3.new(2,19,.4),cf*CFrame.new(0,14,-2.2),P.hot)
  for y=7,24,5 do M.Part(infrastructure,"PylonBrace",Vector3.new(5,.8,5),cf*CFrame.new(0,y,0),P.edge) end
  local light=M.Glow(infrastructure,"PylonLamp",Vector3.new(2,1,2),cf*CFrame.new(0,29,0),Color3.fromRGB(198,223,255))
  local l=Instance.new("PointLight");l.Color=light.Color;l.Brightness=.5;l.Range=24;l.Shadows=false;l.Parent=light
 end
 -- Soft downward fill reveals floor markings and rubble without lifting the whole scene.
 for i=0,3 do
  local a=i*math.pi/2+math.pi/4
  local mount=M.Part(infrastructure,"ArenaFloorFill",Vector3.one*.2,CFrame.new(math.sin(a)*40,35,math.cos(a)*40),P.dark)
  mount.Transparency=1;mount.CanCollide=false;mount.CanQuery=false;mount.CanTouch=false
  local light=Instance.new("SpotLight");light.Name="FloorFill";light.Face=Enum.NormalId.Bottom;light.Angle=115;light.Range=60;light.Brightness=2.2
  light.Color=Color3.fromRGB(166,190,220);light.Shadows=false;light.Parent=mount
 end
 for i=0,11 do
  local a=i*math.pi/6
  local cf=CFrame.new(math.sin(a)*77,1.22,math.cos(a)*77)*CFrame.Angles(0,a,0)
  M.Part(infrastructure,"DeckRadial",Vector3.new(.18,.06,12),cf,P.edge)
  if i%3~=0 then
   local plate=M.Part(infrastructure,"DeckStencil",Vector3.new(6,.05,4),cf,P.dark)
   M.Surface(plate,"DANGER",P.gold,Enum.NormalId.Top)
  end
 end
end
return D
