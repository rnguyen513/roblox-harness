-- Ruined industrial blocks occupy the diagonal edges, leaving four approach lanes clear.
local M=require(script.Parent.Models)
local R={}
function R.Build(arena)
 local ruins=M.Model(arena,"WarzoneRuins");local rng=Random.new(7421)
 local concrete=Color3.fromRGB(88,85,78);local rust=Color3.fromRGB(92,58,39);local char=Color3.fromRGB(32,34,34)
 local function part(parent,name,size,cf,color,material)
  local p=M.Part(parent,name,size,cf,color,material or Enum.Material.CorrodedMetal);p.CanCollide=false;p.CanTouch=false;return p
 end
 local function burner(parent,cf,flare)
  local glow=part(parent,flare and "RoadFlare" or "BurningEngine",flare and Vector3.new(.25,.8,.25) or Vector3.new(2.4,.3,2),cf,Color3.fromRGB(255,139,48),Enum.Material.Neon)
  glow.CanQuery=false
  local fire=Instance.new("Fire");fire.Name="WarzoneFire";fire.Color=Color3.fromRGB(255,159,49);fire.SecondaryColor=Color3.fromRGB(255,62,24);fire.Size=flare and 1.4 or 4;fire.Heat=flare and 1 or 3;fire.Parent=glow
  local light=Instance.new("PointLight");light.Name="WarzoneGlow";light.Color=flare and Color3.fromRGB(255,107,65) or Color3.fromRGB(255,180,99);light.Brightness=flare and 1.3 or 1.8;light.Range=flare and 20 or 26;light.Shadows=false;light.Parent=glow
  if not flare then local smoke=Instance.new("Smoke");smoke.Name="EngineSmoke";smoke.Color=Color3.fromRGB(63,59,55);smoke.Opacity=.12;smoke.Size=3;smoke.RiseVelocity=3;smoke.Parent=glow end
 end
 for sector=0,3 do
  local angle=math.pi/4+sector*math.pi/2
  local cf=CFrame.new(math.sin(angle)*80,1.2,math.cos(angle)*80)*CFrame.Angles(0,angle+.25,0)
  local block=M.Model(ruins,"CollapsedStructure"..sector)
  part(block,"CrackedFoundation",Vector3.new(19,.6,14),cf,concrete,Enum.Material.Concrete)
  for i=1,3 do
   local height=({10,6,3})[i]
   part(block,"BrokenWall",Vector3.new(5,height,1.6),cf*CFrame.new((i-2)*6,height/2,5),concrete,Enum.Material.Concrete)
   for n=1,2 do part(block,"ExposedRebar",Vector3.new(.15,2.5,.15),cf*CFrame.new((i-2)*6+n-1,height+1,5)*CFrame.Angles(.15*n,0,.25),rust) end
   part(block,"WindowSill",Vector3.new(5.4,.7,2.2),cf*CFrame.new((i-2)*6,2,5),char)
  end
  for _,x in ipairs({-8,8}) do
   part(block,"SteelColumn",Vector3.new(1.4,12,1.4),cf*CFrame.new(x,6,0)*CFrame.Angles(0,0,x*.012),rust)
   part(block,"ColumnFoot",Vector3.new(3,.7,3),cf*CFrame.new(x,.5,0),char)
  end
  part(block,"FallenGirder",Vector3.new(22,1.2,1.2),cf*CFrame.new(0,3,-3)*CFrame.Angles(0,.4,.2),rust)
  local sign=part(block,"RuinedFacilitySign",Vector3.new(10,2,.3),cf*CFrame.new(-1,7,5.9)*CFrame.Angles(0,0,-.13),char)
  M.Surface(sign,({"SECTOR 04","EVACUATE","REACTOR ACCESS","NO ENTRY"})[sector+1],Color3.fromRGB(155,133,96),Enum.NormalId.Back)
  for i=1,8 do
   part(block,"ConcreteRubble",Vector3.new(rng:NextNumber(1,4),rng:NextNumber(.4,1.3),rng:NextNumber(1,3)),cf*CFrame.new(rng:NextNumber(-12,12),.6,rng:NextNumber(-8,8))*CFrame.Angles(.15,rng:NextNumber(0,6),.12),concrete,Enum.Material.Concrete)
  end
  for _,offset in ipairs({-.16,.16}) do local a=angle+offset;burner(block,CFrame.new(math.sin(a)*59,1.7,math.cos(a)*59)*CFrame.Angles(0,0,.2),true) end
  -- Two stripped vehicles per sector, with crushed cabins and exposed wheel hubs.
  for car=1,2 do
   local a=angle+(car==1 and -.24 or .25);local vcf=CFrame.new(math.sin(a)*70,1.3,math.cos(a)*70)*CFrame.Angles(0,a+(car==1 and .8 or -1.1),car==2 and .18 or -.06)
   local vehicle=M.Model(ruins,"WreckedVehicle"..sector.."_"..car)
   local paint=car==1 and Color3.fromRGB(75,83,71) or Color3.fromRGB(111,89,57)
   part(vehicle,"BurnedChassis",Vector3.new(5.5,1.2,11),vcf*CFrame.new(0,1.4,0),char)
   part(vehicle,"CrushedHood",Vector3.new(5.2,1.2,3.8),vcf*CFrame.new(0,2.4,-3.4)*CFrame.Angles(.2,0,.05),paint)
   part(vehicle,"CollapsedRoof",Vector3.new(4.5,.5,4.5),vcf*CFrame.new(.2,4,0)*CFrame.Angles(.13,0,.1),paint)
   for _,side in ipairs({-1,1}) do
    part(vehicle,"BrokenDoor",Vector3.new(.4,2.4,4),vcf*CFrame.new(side*2.5,2.7,0)*CFrame.Angles(0,side*.15,0),paint)
    for _,z in ipairs({-3.5,3.5}) do
     local wheel=M.Cylinder(vehicle,"FlatTire",Vector3.new(.8,2.4,2.4),vcf*CFrame.new(side*2.9,1.2,z),char,Enum.Material.SmoothPlastic);wheel.CanCollide=false
     local hub=M.Cylinder(vehicle,"WheelHub",Vector3.new(.85,1.2,1.2),vcf*CFrame.new(side*2.9,1.2,z),rust);hub.CanCollide=false
     part(vehicle,"CabinPillar",Vector3.new(.35,1.8,.35),vcf*CFrame.new(side*2,3.3,z*.45)*CFrame.Angles(0,0,side*.15),rust)
    end
   end
   part(vehicle,"DetachedBumper",Vector3.new(5.5,.5,.6),vcf*CFrame.new(1,.5,-7)*CFrame.Angles(0,.3,0),rust)
   part(vehicle,"CharredCargo",Vector3.new(4.7,1,3),vcf*CFrame.new(0,2.2,3.7),paint)
   if car==1 then burner(vehicle,vcf*CFrame.new(0,3,-3.4),false) end
  end
 end
 -- Flat scorch scars and fragments do not hide attack markings or snag soldiers.
 for i=1,28 do
  local a=rng:NextNumber(0,math.pi*2);local radius=rng:NextNumber(34,88);local x,z=math.sin(a)*radius,math.cos(a)*radius
  if math.abs(x)>18 and math.abs(z)>18 then
   part(ruins,"ScorchScar",Vector3.new(rng:NextNumber(3,8),.035,rng:NextNumber(2,5)),CFrame.new(x,1.22,z)*CFrame.Angles(0,a,0),char,Enum.Material.Slate)
   part(ruins,"Shrapnel",Vector3.new(1.5,.18,3),CFrame.new(x+1,1.4,z)*CFrame.Angles(.06,a,.06),rust)
  end
 end
 return ruins
end
return R
