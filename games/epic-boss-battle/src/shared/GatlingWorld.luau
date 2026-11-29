local M=require(script.Parent.Models)
local G={}
function G.Build(plot,cf,color)
 local model=M.Model(plot,"GatlingTurret");local P=M.Palette
 local function part(parent,name,size,pos,c,mat) return M.Part(parent,name,size,cf*CFrame.new(pos),c or P.steel,mat) end
 part(model,"Platform",Vector3.new(15,.6,14),Vector3.new(0,32.3,-43),P.dark,Enum.Material.DiamondPlate)
 part(model,"Pedestal",Vector3.new(5,4,5),Vector3.new(0,34.5,-45),P.edge)
 for _,side in ipairs({-1,1}) do
  part(model,"ArmorWing",Vector3.new(5,4,1),Vector3.new(side*5,37,-47),P.steel)
  part(model,"HazardStripe",Vector3.new(4,.4,1.1),Vector3.new(side*5,38,-47),P.gold)
 end
 local controls=part(model,"Controls",Vector3.new(5,2,2),Vector3.new(0,35,-39),P.dark)
 M.Prompt(controls,"Man Gatling gun","Unlimited ammo • heat limited",0);M.Label(controls,"GATLING",P.gold,150)
 part(model,"HeatDisplay",Vector3.new(3,.2,1.2),Vector3.new(0,36.1,-39),color,Enum.Material.Neon)
 local head=M.Model(model,"GunHead");local pivot=cf*CFrame.new(0,39,-45)
 local function gun(name,size,pos,c)
  local p=M.Part(head,name,size,pivot*CFrame.new(pos),c or P.steel);p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;return p
 end
 local base=gun("Pivot",Vector3.one*.2,Vector3.zero);base.Transparency=1;head.PrimaryPart=base
 gun("Receiver",Vector3.new(4,3,4),Vector3.new(0,0,0),P.dark)
 for _,side in ipairs({-1,1}) do gun("AmmoDrum",Vector3.new(2.5,3.5,3),Vector3.new(side*3,0,1),P.gold);gun("Grip",Vector3.new(.4,.4,2),Vector3.new(side*1.5,-1,3),P.edge) end
 for i=0,5 do
  local a=i*math.pi/3;local p=gun("RotaryBarrel",Vector3.new(8,.48,.48),Vector3.new(math.cos(a),math.sin(a),-5),P.edge)
  p.Shape=Enum.PartType.Cylinder;p.CFrame=pivot*CFrame.new(math.cos(a),math.sin(a),-5)*CFrame.Angles(0,math.pi/2,0)
  p:SetAttribute("RotorLocal",pivot:ToObjectSpace(p.CFrame))
 end
 for _,z in ipairs({-2.7,-7.5}) do
  local ring=gun("BarrelCollar",Vector3.new(.45,3,3),Vector3.new(0,0,z),P.dark);ring.Shape=Enum.PartType.Cylinder;ring.CFrame*=CFrame.Angles(0,math.pi/2,0)
 end
 local muzzle=Instance.new("Attachment");muzzle.Name="Muzzle";muzzle.Position=Vector3.new(0,0,-9);muzzle.Parent=base
 local steam=Instance.new("ParticleEmitter");steam.Name="CoolingSteam";steam.Texture="rbxasset://textures/particles/smoke_main.dds";steam.Enabled=false;steam.Rate=15;steam.Lifetime=NumberRange.new(.4,.8);steam.Speed=NumberRange.new(3,6);steam.Size=NumberSequence.new(1,3);steam.Transparency=NumberSequence.new(.5,1);steam.Color=ColorSequence.new(Color3.fromRGB(193,215,223));steam.Parent=muzzle
 model:SetAttribute("Heat",0);model:SetAttribute("CoolingUntil",0);model:SetAttribute("Firing",false)
 return model
end
return G
