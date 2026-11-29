-- Six textured elite templates with a primitive fallback while assets load.
local U={}
local Assets=require(script.Parent.AssetModels)
local templates={
 arc_strider={name="PrestigeArcStrider",size=Vector3.new(10,8,10),bottom=0,muzzle=.58},
 siege_roller={name="PrestigeSiegeRoller",size=Vector3.new(9,7,11),bottom=0,muzzle=.52},
 sun_lance={name="PrestigeSunLance",size=Vector3.new(15,6,12),bottom=2.5,muzzle=.48},
 tempest_carrier={name="PrestigeTempestCarrier",size=Vector3.new(8,7,15),bottom=0,muzzle=.64},
 gravity_warden={name="PrestigeGravityWarden",size=Vector3.new(11,10,11),bottom=1.5,muzzle=.5},
 dreadnought={name="PrestigeDreadnought",size=Vector3.new(15,13,18),bottom=0,muzzle=.68},
}
function U.Build(M,parent,def)
 local model=M.Model(parent,def.id);local P=M.Palette;local tint=def.color
 local function part(name,size,pos,color,material,shape) return M.Part(model,name,size,CFrame.new(pos),color or P.steel,material,shape) end
 local function glow(name,size,pos) return part(name,size,pos,tint,Enum.Material.Neon) end
 local function beam(name,a,b,w,color) return M.Beam(model,name,a,b,w,color or P.edge) end
 local function ring(name,pos,r,vertical)
  for i=0,11 do local a=i*math.pi/6;local b=(i+1)*math.pi/6
   local function v(t) return pos+(vertical and Vector3.new(math.cos(t)*r,math.sin(t)*r,0) or Vector3.new(math.cos(t)*r,0,math.sin(t)*r)) end
   beam(name,v(a),v(b),.23,tint)
  end
 end
 local kind=def.design
 local spec=templates[kind]
 local detailed=spec and Assets.Fit(spec.name,spec.size,spec.bottom,model)
 if detailed then
  detailed.Name="EliteArmorAssembly";Assets.Tint(detailed,Color3.fromRGB(245,245,250))
  model:SetAttribute("PolishedTemplate",spec.name)
  local _,size=detailed:GetBoundingBox()
  -- Dedicated muzzle also anchors the existing aura, trails and reactor light.
  local muzzle=glow("Muzzle",Vector3.one*.22,Vector3.new(0,spec.bottom+size.Y*spec.muzzle,-size.Z*.49))
  muzzle.Transparency=.35
 elseif kind=="arc_strider" then
  part("ReactorCarapace",Vector3.new(4,2.6,4),Vector3.new(0,4,0),P.dark,Enum.Material.Metal,Enum.PartType.Ball)
  for _,x in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
   local hip=Vector3.new(x*1.4,4,z);local knee=Vector3.new(x*4,3,z*3);local foot=Vector3.new(x*4.7,.5,z*3.8)
   beam("ArticulatedSpiderLeg",hip,knee,.85);beam("ArticulatedSpiderShin",knee,foot,.6);glow("TeslaJoint",Vector3.one*.65,knee)
  end end
  for _,x in ipairs({-1,1}) do part("TeslaProng",Vector3.new(.35,4,.35),Vector3.new(x*.8,6,-1));glow("ArcTip",Vector3.one*.65,Vector3.new(x*.8,8,-1)) end
  glow("Muzzle",Vector3.new(.5,.5,1),Vector3.new(0,4,-2.5))
 elseif kind=="siege_roller" then
  part("ArmoredSphere",Vector3.one*6,Vector3.new(0,3.7,0),P.steel,Enum.Material.Metal,Enum.PartType.Ball)
  ring("MagneticDriveRing",Vector3.new(0,3.7,0),3.3,true)
  for _,x in ipairs({-1,1}) do
   part("Stabilizer",Vector3.new(1.4,1.5,6),Vector3.new(x*3.3,1.4,0),P.dark)
   beam("ImpactLance",Vector3.new(x*1.5,3,-2),Vector3.new(x*1.5,3,-5.5),.8,tint)
  end
  glow("Muzzle",Vector3.new(1,1,1),Vector3.new(0,3.8,-3.2))
 elseif kind=="sun_lance" then
  part("OpticsHull",Vector3.new(3,1.4,8),Vector3.new(0,4.5,0),P.dark)
  for _,side in ipairs({-1,1}) do for i=1,3 do
   local fin=part("SolarCollector",Vector3.new(2,.25,5),Vector3.new(side*(1.8+i*1.5),4.6+i*.35,1),tint);fin.CFrame*=CFrame.Angles(0,0,side*.18)
   glow("CollectorCircuit",Vector3.new(1.4,.12,4),fin.Position+Vector3.new(0,.22,0))
  end end
  ring("FocusingLens",Vector3.new(0,4.5,-4.3),1.2,true);glow("Muzzle",Vector3.new(.8,.8,.5),Vector3.new(0,4.5,-4.5))
  for _,x in ipairs({-1,1}) do glow("HoverEngine",Vector3.new(.8,.5,2),Vector3.new(x,3.5,1)) end
 elseif kind=="tempest_carrier" then
  for car=0,2 do
   local z=(car-1)*4.5;part("TrainCarriage",Vector3.new(4,1.6,4),Vector3.new(0,1.7,z),P.dark)
   for _,x in ipairs({-2.2,2.2}) do part("CrawlerTrack",Vector3.new(.8,1.6,4.2),Vector3.new(x,1.1,z)) end
   for _,x in ipairs({-1,1}) do
    local pod=part("LaunchCell",Vector3.new(1.5,2,3),Vector3.new(x,3.2,z),tint);pod.CFrame*=CFrame.Angles(-.35,0,0)
    glow("MissileWarhead",Vector3.new(.7,.7,1),Vector3.new(x,3.6,z-1.3))
   end
  end
  glow("Muzzle",Vector3.new(.5,.5,1),Vector3.new(0,3.6,-7))
 elseif kind=="gravity_warden" then
  part("ContainedSingularity",Vector3.one*3.8,Vector3.new(0,5,0),Color3.fromRGB(9,7,19),Enum.Material.Glass,Enum.PartType.Ball)
  ring("EquatorialContainment",Vector3.new(0,5,0),3.2,false);ring("VerticalContainment",Vector3.new(0,5,0),3.7,true)
  for i=0,3 do local a=i*math.pi/2;local pos=Vector3.new(math.sin(a)*4,3,math.cos(a)*4)
   part("GravityAnchor",Vector3.new(1.5,3,1.5),pos,P.dark);glow("AnchorCore",Vector3.new(.5,2,.5),pos+Vector3.new(0,.2,0));beam("FieldLink",pos,Vector3.new(0,5,0),.2,tint)
  end
  glow("Muzzle",Vector3.one*.7,Vector3.new(0,5,-4))
 else
  part("FortressCitadel",Vector3.new(7,4,9),Vector3.new(0,6,0),P.dark)
  for _,side in ipairs({-1,1}) do for z=-3,3,3 do
   local hip=Vector3.new(side*3,5,z);local knee=Vector3.new(side*5,3.5,z);local foot=Vector3.new(side*6,.6,z-1)
   beam("FortressLeg",hip,knee,1.2);beam("FortressFoot",knee,foot,.85);glow("LegReactor",Vector3.one*.8,knee)
  end end
  part("CommandTower",Vector3.new(3,3,3),Vector3.new(0,9.4,1),tint)
  for _,x in ipairs({-2,2}) do part("SiegeCannon",Vector3.new(1.3,1.3,9),Vector3.new(x,8,-4),P.steel);glow("CannonVent",Vector3.new(.3,.3,5),Vector3.new(x,8.8,-3)) end
  glow("Muzzle",Vector3.new(1,1,1),Vector3.new(0,8,-8))
 end
 -- Higher Marks visibly gain more reactor cells in addition to combat strength.
 local center,size=model:GetBoundingBox()
 local cells=detailed and math.min(def.mark-1,4) or math.min(def.mark,5)
 for i=1,cells do
  -- Higher Marks add orbiting reactor sparks around the existing energy halo.
  local a=i*math.pi*2/math.max(1,cells)
  local radius=math.max(size.X,size.Z)*.47
  local pos=detailed and Vector3.new(math.cos(a)*radius,math.max(1.2,size.Y*.45),math.sin(a)*radius) or Vector3.new((i-3)*.55,2.5,2)
  glow("MarkReactor",Vector3.new(.25,.18,.4),pos)
 end
 for _,p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false;p.CanQuery=false;p.CanTouch=false end end
 model.PrimaryPart=model:FindFirstChildWhichIsA("BasePart");model.PrimaryPart.PivotOffset=model.PrimaryPart.CFrame:Inverse();model.WorldPivot=CFrame.new()
 require(script.Parent.PrestigeEnergy).Unit(M,model,def)
 model:SetAttribute("PrestigeDesign",kind);return model
end
return U
