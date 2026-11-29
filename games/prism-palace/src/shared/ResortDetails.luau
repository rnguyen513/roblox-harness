-- Built-in hospitality details travel with their purchased structure or attraction.
local R={}
local L=require(script.Parent.Layout)
local function kit(parent,base,A,C,stage)
 local function p(name,size,at,color,material)
  local part=A.Part(parent,name,size,CFrame.new(base+at),color,material);part.CanCollide=false;part.CanQuery=false
  if stage then part:SetAttribute('BuildStage',stage) end
  return part
 end
 local function cyl(name,r,h,at,color,material)
  local part=A.Cylinder(parent,name,r,h,base+at,color,material);part.CanCollide=false;part.CanQuery=false
  if stage then part:SetAttribute('BuildStage',stage) end
  return part
 end
 local function lamp(at,color,brightness)
  local bulb=p('Jewel accent lens',Vector3.new(.28,.2,.28),at,color,Enum.Material.Neon)
  local light=Instance.new('PointLight');light.Name='InstallationGlow';light.Color=color;light.Range=10;light.Brightness=brightness or 1;light.Shadows=false;light:SetAttribute('PulseBase',light.Brightness);light.Parent=bulb
  return bulb
 end
 return p,cyl,lamp
end
function R.Attraction(model,item,origin,A,C)
 local base=origin+Vector3.new(item.x,L.FloorAt(item),item.z)
 local p,cyl,lamp=kit(model,base,A,C)
 local c=C.Colors;local accent=c[item.color]
 local group=Instance.new('Folder');group.Name='HospitalityDetails';group.Parent=model
 if item.kind=='slots' then
  for _,j in ipairs(item.id=='diamond' and {-.5,.5} or {-1,0,1}) do
   local hue=j<0 and c.Pink or j>0 and c.Violet or accent
   for _,x in ipairs({j*5-1.85,j*5+1.85}) do
    p('Arcade luminous bevel',Vector3.new(.11,4.2,.12),Vector3.new(x,3.35,1.92),hue,Enum.Material.Neon)
   end
   lamp(Vector3.new(j*5,5.85,1.9),hue,1.15)
  end
 elseif item.kind=='chandelier' then
  for i=1,6 do local a=i*math.pi/3;lamp(Vector3.new(math.sin(a)*6,29.5,math.cos(a)*6),i%2==0 and accent or c.Pink,.75) end
 elseif item.kind=='garden' or item.kind=='fountain' then
  for i=1,8 do local a=i*math.pi/4;local radius=item.kind=='garden' and 4.5 or 6.1
   local at=Vector3.new(math.sin(a)*radius,.5,math.cos(a)*radius)
   cyl('Garden light bezel',.23,.15,at,c.Gold,Enum.Material.Metal);lamp(at+Vector3.new(0,.14,0),i%2==0 and c.Teal or c.Pink,.65)
  end
 elseif item.kind=='columns' then
  for _,x in ipairs({-8,8}) do
   p('Column jewel uplight',Vector3.new(.16,8,.16),Vector3.new(x,4.7,.78),accent,Enum.Material.Neon);lamp(Vector3.new(x,1.2,1.15),accent,1)
  end
 elseif item.kind=='marquee' then
  for i=-7,7 do lamp(Vector3.new(i*2,13.5,.62),C.StyleColors[(i+8)%4+1],.45) end
 elseif item.kind=='crown' then
  for i=1,6 do local a=i*math.pi/3;lamp(Vector3.new(math.sin(a)*2.8,1.4,8+math.cos(a)*2.8),i%2==0 and accent or c.Pink,.8) end
 elseif item.kind=='carpet' then
  for _,x in ipairs({-5.6,5.6}) do for _,z in ipairs({-30,-10,10}) do lamp(Vector3.new(x,.16,z),x<0 and c.Pink or c.Teal,.75) end end
 elseif item.kind=='stage' then
  for _,x in ipairs({-10.5,10.5}) do p('Stage light blade',Vector3.new(.2,8,.2),Vector3.new(x,5,-4.4),accent,Enum.Material.Neon);lamp(Vector3.new(x,6,-4),accent,1.1) end
 else
  local h=(item.kind=='lounge' or item.kind=='vip' or item.kind=='penthouse') and .3 or 2.2
  for _,x in ipairs({-5.8,5.8}) do
   p('Installation jewel skirt',Vector3.new(1.4,.13,.13),Vector3.new(x,h,3.5),x<0 and c.Pink or accent,Enum.Material.Neon)
   lamp(Vector3.new(x,h+.2,3.55),x<0 and c.Pink or accent,.95)
  end
 end
 -- Every installation owns its decorative lighting; removed automatically on prestige.
 model:SetAttribute('VibrantLighting',true)
 if item.kind=='cards' or item.kind=='craps' or item.kind=='bar' then
  local top=item.kind=='bar' and 3.375 or 3.4
  for _,x in ipairs({-4,4}) do
   cyl('Service saucer',.48,.05,Vector3.new(x,top+.025,1.4),c.Cream,Enum.Material.Marble)
   cyl('Fresh drink glass',.2,.55,Vector3.new(x,top+.325,1.4),c.Teal,Enum.Material.Glass)
   p('Folded cocktail napkin',Vector3.new(.8,.05,.6),Vector3.new(x+.8,top+.025,1.4),c.Cream,Enum.Material.Fabric)
  end
 end
end
function R.Shell(plot,A,C)
 local c=C.Colors;local origin=plot:GetAttribute('Origin')
 local details=Instance.new('Folder');details.Name='HospitalityInterior';details.Parent=plot.Architecture
 -- Shallow consoles hug the rear walls and front sky salons, away from all aisles.
 for _,entry in ipairs({{-58,-22,0,'walls',math.pi/2},{-58,1,0,'walls',math.pi/2},{-24,-68,19,'floor2',0},{24,-68,19,'floor2',0},{-42,27,43,'floor3',math.pi},{-28,27,43,'floor3',math.pi},{-42,27,63,'floor4',math.pi},{-28,27,63,'floor4',math.pi}}) do
  local x,z,y,stage,yaw=table.unpack(entry);local base=origin+Vector3.new(x,y+1.1,z)
  local m=Instance.new('Model');m.Name='Hospitality console';m.Parent=details
  local p,cyl,lamp=kit(m,base,A,C,stage)
  local cabinet=p('Walnut console',Vector3.new(8,2.2,1.6),Vector3.new(0,1.3,0),Color3.fromRGB(74,47,43),Enum.Material.Wood);cabinet.CanCollide=true;cabinet.CanQuery=true
  p('Stone console top',Vector3.new(8.2,.2,1.8),Vector3.new(0,2.5,0),c.Cream,Enum.Material.Marble)
  for _,dx in ipairs({-3,3}) do p('Console brass foot',Vector3.new(.2,.3,1.4),Vector3.new(dx,.15,0),c.Gold,Enum.Material.Metal) end
  for i=-3,3 do p('Cabinet fluting',Vector3.new(.055,1.9,.06),Vector3.new(i,1.3,.83),c.Gold,Enum.Material.Metal) end
  for i=1,5 do p('Hospitality art book',Vector3.new(.3,.65,.75),Vector3.new(-3+i*.35,2.925,0),C.StyleColors[i%4+1],Enum.Material.Fabric) end
  cyl('Console vase',.35,.65,Vector3.new(1,2.925,0),c.Cream,Enum.Material.Marble)
  for i=1,3 do p('Decorative blossom',Vector3.new(.3,.3,.3),Vector3.new(.6+i*.2,3.4+i%2*.1,0),c.Pink,Enum.Material.SmoothPlastic) end
  cyl('Console lamp foot',.48,.08,Vector3.new(2.8,2.64,0),c.Gold,Enum.Material.Metal)
  cyl('Console lamp stem',.055,.9,Vector3.new(2.8,3.13,0),c.Gold,Enum.Material.Metal)
  cyl('Silk lamp shade',.55,.5,Vector3.new(2.8,3.6,0),c.Cream,Enum.Material.Fabric)
  lamp(Vector3.new(2.8,3.58,.5),c.Gold,.35)
  local transform=CFrame.new(base)*CFrame.Angles(0,yaw,0)*CFrame.new(-base)
  for _,part in ipairs(m:GetDescendants()) do if part:IsA('BasePart') then part.CFrame=transform*part.CFrame end end
 end
end
function R.Furnishing(model,def,base,A,C)
 if def.kind~='suite' and def.kind~='seating' then return end
 local c=C.Colors;local p,cyl,lamp=kit(model,base,A,C)
 local tabletop=def.kind=='suite' and Vector3.new(0,1.8,0) or Vector3.new(0,1.93,2.5)
 for i=1,3 do p('Salon design journal',Vector3.new(1.1,.06,.8),tabletop+Vector3.new(-.7,i*.065,-.25),C.StyleColors[i],Enum.Material.SmoothPlastic) end
 for _,x in ipairs({-.5,.5}) do
  cyl('Porcelain espresso cup',.14,.24,tabletop+Vector3.new(x,.15,.6),c.Cream,Enum.Material.Marble)
  cyl('Espresso saucer',.23,.03,tabletop+Vector3.new(x,.015,.6),c.Gold,Enum.Material.Metal)
 end
 if def.kind=='suite' then
  p('Salon side table',Vector3.new(1.5,.2,1.5),Vector3.new(5,1.8,4),c.Cream,Enum.Material.Marble)
  cyl('Side table pedestal',.2,1.7,Vector3.new(5,.85,4),c.Gold,Enum.Material.Metal)
  cyl('Candle holder',.3,.4,Vector3.new(5,2.1,4),c.Gold,Enum.Material.Metal)
  lamp(Vector3.new(5,2.38,4),c.Gold,.3)
 end
end
return R
