-- Visible weapons sit beside the factory, clear of its production belts.
local C=require(script.Parent.Config)
local M=require(script.Parent.Models)
local S={}
function S.Render(plot,data,plotCF)
 local folder=plot:FindFirstChild("FireSupport") or Instance.new("Folder");folder.Name="FireSupport";folder.Parent=plot
 for _,def in ipairs(C.SupportAbilities) do
  local owned=data.machines[def.machine] and data.bestBoss>=def.boss
  local old=folder:FindFirstChild(def.id)
  if old and not owned then old:Destroy() elseif owned and not old then
   local model=M.Model(folder,def.id);local cf=plotCF*CFrame.new(def.x,0,def.z)
   local color=C.DamageTypes[def.damageType].color;local P=M.Palette
   local function part(name,size,pos,c,material)
    local p=M.Part(model,name,size,cf*CFrame.new(pos),c or P.steel,material);return p
   end
   part("Emplacement",Vector3.new(17,1.4,19),Vector3.new(0,0,0),P.concrete,Enum.Material.Concrete)
   for _,side in ipairs({-1,1}) do
    part("MountRail",Vector3.new(.6,.4,17),Vector3.new(side*7,.95,0),P.gold)
    part("HydraulicJack",Vector3.new(1.4,4,1.4),Vector3.new(side*5,2,3),P.edge)
   end
   M.Cylinder(model,"ArmoredTurntable",Vector3.new(2.5,9,9),cf*CFrame.new(0,2,0)*CFrame.Angles(0,0,math.pi/2),P.dark)
   part("Pedestal",Vector3.new(5,5,5),Vector3.new(0,4,0),P.steel)
   if def.id=="turret" then
    part("GunHousing",Vector3.new(7,3,6),Vector3.new(0,7,0),P.dark)
    for _,x in ipairs({-2,2}) do
     part("Autocannon",Vector3.new(1.1,1.1,9),Vector3.new(x,7.5,-4),P.edge)
     part("BarrelShroud",Vector3.new(1.8,1.8,3),Vector3.new(x,7.5,-1),P.steel)
     part("AmmoBox",Vector3.new(2,3,4),Vector3.new(x*2,6,1),P.gold)
    end
   elseif def.id=="missiles" then
    for _,x in ipairs({-3,3}) do
     part("LaunchPod",Vector3.new(4.8,5.5,6),Vector3.new(x,7,0),P.dark)
     for y=0,1 do for z=0,1 do
      local pos=Vector3.new(x+(z-.5)*2,6+y*2,-3.1)
      part("LaunchTube",Vector3.new(1.5,1.5,.4),pos,P.edge)
      part("MissileNose",Vector3.new(1,1,.5),pos-Vector3.new(0,0,.3),P.gold)
     end end
    end
   elseif def.id=="ion" then
    part("CapacitorHousing",Vector3.new(8,7,7),Vector3.new(0,7,1),P.dark)
    for _,side in ipairs({-1,1}) do
     part("InductionRail",Vector3.new(1.2,2,13),Vector3.new(side*2.2,11,-3),P.edge)
     part("ChargedRail",Vector3.new(.3,.6,12),Vector3.new(side*1.5,11,-3),color,Enum.Material.Neon)
     for z=-6,1,2 do part("MagneticCoil",Vector3.new(1,3,.65),Vector3.new(side*3,10.58,z),P.steel) end
    end
   end
   if def.id=="air" or def.id=="nuke" then
    part("AirControlCabinet",Vector3.new(6,5,5),Vector3.new(0,5,0),P.dark)
    part("AirControlAntenna",Vector3.new(.6,8,.6),Vector3.new(0,10,0),P.edge)
    local dish=M.Cylinder(model,"AirControlDish",Vector3.new(.5,6,6),cf*CFrame.new(0,12,0)*CFrame.Angles(0,0,.7),P.steel);dish.CanCollide=false
    part("Beacon",Vector3.new(.7,.7,.7),Vector3.new(0,14,0),P.cyan,Enum.Material.Neon)
   end
   local muzzle=part("Muzzle",Vector3.one*.5,def.muzzle,color,Enum.Material.Neon);muzzle.Transparency=1;muzzle.CanCollide=false
   local light=part("ReadyLight",Vector3.new(3,.3,1),Vector3.new(0,5,3.6),color,Enum.Material.Neon);light.CanCollide=false
   local panel=part("ControlPanel",Vector3.new(4,2,.3),Vector3.new(0,2.3,7.5),P.dark)
   M.Surface(panel,def.name,color,Enum.NormalId.Back)
   model.WorldPivot=cf
  end
 end
end
function S.Gunship(parent)
 local model=M.Model(parent,"AC130Gunship");local P=M.Palette
 local function part(name,size,pos,color)
  local p=M.Part(model,name,size,CFrame.new(pos),color or P.steel);p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;return p
 end
 part("Fuselage",Vector3.new(6,6,32),Vector3.new(0,0,0))
 part("Nose",Vector3.new(5,4.5,5),Vector3.new(0,-.5,-18),P.dark)
 part("Cockpit",Vector3.new(4.8,1.6,4),Vector3.new(0,2,-12),Color3.fromRGB(56,125,143))
 part("HighWing",Vector3.new(49,1.2,8),Vector3.new(0,2,-2),P.edge)
 part("TailPlane",Vector3.new(19,.7,4),Vector3.new(0,2,14),P.edge)
 part("TailFin",Vector3.new(1,10,7),Vector3.new(0,5,13))
 for _,side in ipairs({-1,1}) do
  local light=part("NavigationLight",Vector3.one*.7,Vector3.new(side*24,2,-2),side<0 and Color3.fromRGB(255,67,49) or Color3.fromRGB(99,235,126));light.Material=Enum.Material.Neon
  for _,x in ipairs({8,17}) do
   part("EngineNacelle",Vector3.new(3,3,9),Vector3.new(side*x,.8,-4),P.dark)
   local prop=part("Propeller",Vector3.new(7,.3,.3),Vector3.new(side*x,.8,-9),P.edge);prop:SetAttribute("Propeller",true)
   local cross=part("Propeller",Vector3.new(.3,7,.3),Vector3.new(side*x,.8,-9),P.edge);cross:SetAttribute("Propeller",true)
  end
 end
 part("HeavyCannon",Vector3.new(7,1.3,1.3),Vector3.new(-4,-1.3,2),P.dark)
 part("MinigunHousing",Vector3.new(3,2,2),Vector3.new(-3,-1.3,-5),P.dark)
 for i=1,6 do local angle=i*math.pi/3;part("MinigunBarrel",Vector3.new(5,.22,.22),Vector3.new(-5,-1.3+math.sin(angle)*.5,-5+math.cos(angle)*.5),P.edge) end
 for _,side in ipairs({-1,1}) do
  part("RocketPod",Vector3.new(2.5,2.5,5),Vector3.new(side*12,-1,-2),P.dark)
  for _,x in ipairs({-.65,.65}) do for _,y in ipairs({-.65,.65}) do part("RocketTube",Vector3.new(.7,.7,5.2),Vector3.new(side*12+x,-1+y,-2.3),P.edge) end end
 end
 local stripe=part("Callsign",Vector3.new(.1,2,8),Vector3.new(3.1,0,5),P.dark);M.Surface(stripe,"AC-130",P.white,Enum.NormalId.Right)
 model.WorldPivot=CFrame.new();return model
end
function S.Bomber(parent)
 local model=M.Model(parent,"B2Bomber");local dark=Color3.fromRGB(31,36,46)
 local function part(name,size,pos,color)
  local p=M.Part(model,name,size,CFrame.new(pos),color or dark);p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;return p
 end
 part("Fuselage",Vector3.new(7,2.5,25),Vector3.new(0,0,-2))
 -- Swept flying wing with no vertical tail, recessed engines and a central bomb bay.
 for _,side in ipairs({-1,1}) do
  for i=1,12 do local x=i*3;part("SweptWing",Vector3.new(3.15,math.max(.4,1.8-x*.03),30-x*.6),Vector3.new(side*x,-.3,x*.22),i%3==0 and Color3.fromRGB(39,44,54) or dark) end
  part("EngineIntake",Vector3.new(3,.6,7),Vector3.new(side*5,1,-2),Color3.fromRGB(10,15,22))
  part("Exhaust",Vector3.new(4,.4,2),Vector3.new(side*5,0,11),Color3.fromRGB(84,107,145))
  part("NavigationLight",Vector3.one*.5,Vector3.new(side*36,0,8),side<0 and M.Palette.red or M.Palette.cyan).Material=Enum.Material.Neon
 end
 part("Cockpit",Vector3.new(4,.5,4),Vector3.new(0,1.4,-9),Color3.fromRGB(67,140,176))
 part("BombBay",Vector3.new(4,.35,9),Vector3.new(0,-1.4,1),Color3.fromRGB(10,12,18))
 model.WorldPivot=CFrame.new();return model
end
return S
