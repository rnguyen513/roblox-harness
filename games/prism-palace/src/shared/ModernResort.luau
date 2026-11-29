-- Authored resort detailing. All navigation corridors remain clear.
local M={}
local Assets=require(script.Parent.Assets)
function M.Build(world,A,C)
 local c=C.Colors
 local landscape=Instance.new('Folder');landscape.Name='ResortGardens';landscape.Parent=world
 local stone=Color3.fromRGB(184,190,203);local ink=Color3.fromRGB(28,34,53);local bronze=Color3.fromRGB(203,174,113)
 local function part(name,size,pos,color,material,parent)
  return A.Part(parent or landscape,name,size,CFrame.new(pos),color,material or Enum.Material.SmoothPlastic)
 end
 local function segment(name,from,to,width,color,material,parent)
  local b=A.Part(parent or landscape,name,Vector3.new(width,width,(to-from).Magnitude),CFrame.lookAt((from+to)/2,to),color,material or Enum.Material.Metal);b.CanCollide=false;return b
 end
 local function tree(pos,scale)
  A.Cylinder(landscape,'Sculpted tree trunk',.45*scale,7*scale,pos+Vector3.new(0,3.5*scale,0),Color3.fromRGB(93,75,68),Enum.Material.Wood)
  for i=1,5 do
   local angle=i*math.pi*2/5;local tip=pos+Vector3.new(math.sin(angle)*2.8*scale,(7+i%2)*scale,math.cos(angle)*2.8*scale)
   segment('Tree branch',pos+Vector3.new(0,4*scale,0),tip,.35*scale,Color3.fromRGB(93,75,68),Enum.Material.Wood)
   local crown=A.Ball(landscape,'Layered tree canopy',5*scale,tip,({Color3.fromRGB(38,112,104),Color3.fromRGB(60,137,111),Color3.fromRGB(74,157,135)})[i%3+1]);crown.Size=Vector3.new(5,3.5,5)*scale;crown.CanCollide=false
  end
 end
 for _,side in ipairs({-1,1}) do
  local center=Vector3.new(side*117,0,12);local hue=side<0 and c.Violet or c.Teal
  part('Garden terrace',Vector3.new(119,.35,60),center+Vector3.new(0,.18,0),stone,Enum.Material.Pavement)
  -- Low garden borders establish rooms without blocking the boulevard or palace entries.
  for _,z in ipairs({-28,28}) do
   part('Terrace retaining bench',Vector3.new(117,.8,2.4),center+Vector3.new(0,.75,z),ink,Enum.Material.Slate)
   part('Terrace edge light',Vector3.new(116,.06,.15),center+Vector3.new(0,1.18,z-1),hue,Enum.Material.Neon)
  end
  for _,x in ipairs({-51,51}) do
   part('Garden planting bed',Vector3.new(12,.7,48),center+Vector3.new(x,.63,0),Color3.fromRGB(35,83,74),Enum.Material.Grass)
   for _,z in ipairs({-19,19}) do tree(center+Vector3.new(x,1,z),1.15) end
  end
  local pool=center+Vector3.new(-side*16,.65,0)
  local rim=A.Cylinder(landscape,'Oval reflecting pool',20,.5,pool,bronze,Enum.Material.Metal);rim.Size=Vector3.new(.5,40,24)
  local water=A.Cylinder(landscape,'Still reflecting water',19.5,.13,pool+Vector3.new(0,.33,0),Color3.fromRGB(35,159,179),Enum.Material.Glass);water.Size=Vector3.new(.13,39,23);water.Transparency=.18;water.Reflectance=.22
  local pedestal=A.Cylinder(landscape,'Prism sculpture pedestal',3,1.6,pool+Vector3.new(0,1,0),ink,Enum.Material.Marble)
  -- An open sculptural loop reflects the brand's faceted geometry.
  for i=1,18 do
   local a=(i-1)*math.pi*2/18;local b=i*math.pi*2/18
   local from=pool+Vector3.new(math.cos(a)*7,8+math.sin(a)*7,0);local to=pool+Vector3.new(math.cos(b)*7,8+math.sin(b)*7,0)
   segment('Prism garden sculpture',from,to,.7,bronze)
   segment('Sculpture illuminated edge',from+Vector3.new(0,0,-.4),to+Vector3.new(0,0,-.4),.12,hue,Enum.Material.Neon)
  end
  local crystal=part('Garden prism',Vector3.new(2.7,5,2.7),pool+Vector3.new(0,8,0),hue,Enum.Material.Glass);crystal.CFrame*=CFrame.Angles(.25,0,.65);crystal.Transparency=.2;crystal.CanCollide=false
  local glow=Instance.new('PointLight');glow.Color=hue;glow.Range=22;glow.Brightness=.8;glow.Parent=crystal
  local pavilion=center+Vector3.new(side*30,0,0)
  part('Pavilion dais',Vector3.new(23,.4,35),pavilion+Vector3.new(0,.63,0),ink,Enum.Material.Marble)
  for _,x in ipairs({-10,10}) do for _,z in ipairs({-16,16}) do part('Pavilion column',Vector3.new(.5,13,.5),pavilion+Vector3.new(x,7,z),bronze,Enum.Material.Metal) end end
  for _,z in ipairs({-9,9}) do
   local pendant=part('Pavilion downlight',Vector3.new(2,.18,2),pavilion+Vector3.new(0,12.9,z),Color3.fromRGB(255,222,178),Enum.Material.Neon)
   local light=Instance.new('PointLight');light.Color=Color3.fromRGB(255,223,182);light.Range=24;light.Brightness=1.4;light.Parent=pendant
  end
  for _,x in ipairs({-10,10}) do part('Pavilion roof bearer',Vector3.new(.55,.45,34),pavilion+Vector3.new(x,13.2,0),bronze,Enum.Material.Metal) end
  for _,z in ipairs({-16,16}) do part('Pavilion roof header',Vector3.new(23,.45,.55),pavilion+Vector3.new(0,13.2,z),bronze,Enum.Material.Metal) end
  for i=-5,5 do part('Pavilion roof slat',Vector3.new(23,.35,.4),pavilion+Vector3.new(0,13.6,i*3),bronze,Enum.Material.Metal) end
  for _,z in ipairs({-10,10}) do
   part('Outdoor sofa base',Vector3.new(14,.65,4),pavilion+Vector3.new(0,1.4,z),bronze,Enum.Material.Metal)
   part('Outdoor sofa cushion',Vector3.new(13.5,.7,3.8),pavilion+Vector3.new(0,2,z),hue:Lerp(ink,.52),Enum.Material.Fabric)
   part('Outdoor sofa back',Vector3.new(14,2,.65),pavilion+Vector3.new(0,2.6,z+(z>0 and 1.7 or -1.7)),hue:Lerp(ink,.52),Enum.Material.Fabric)
   for x=-4,4,4 do local pillow=part('Outdoor accent pillow',Vector3.new(2,1.5,.6),pavilion+Vector3.new(x,2.9,z+(z>0 and 1.2 or -1.2)),x==0 and c.Gold or c.Cream,Enum.Material.Fabric);pillow.CFrame*=CFrame.Angles(0,0,.12) end
  end
  for _,dx in ipairs({-7,7}) do Assets.Place('LoungeChair',landscape,CFrame.new(pavilion+Vector3.new(dx,.84,0))*CFrame.Angles(0,dx>0 and math.pi/2 or -math.pi/2,0)) end
  Assets.Place('Monstera',landscape,CFrame.new(pavilion+Vector3.new(8,.84,-13)))
  A.Cylinder(landscape,'Garden coffee table',3.6,.3,pavilion+Vector3.new(0,2,0),stone,Enum.Material.Marble)
  A.Cylinder(landscape,'Coffee table leg',.5,1.3,pavilion+Vector3.new(0,1.2,0),bronze,Enum.Material.Metal)
 end
 part('District map pedestal',Vector3.new(8,3,.8),Vector3.new(17,1.8,26),ink,Enum.Material.Metal)
 -- Contemporary layered canopies and setback roof silhouettes on all four palaces.
 for _,plot in ipairs(world.Plots:GetChildren()) do
  local folder=Instance.new('Folder');folder.Name='ModernDetails';folder.Parent=plot.Architecture
  local origin=plot:GetAttribute('Origin');local accent=C.StyleColors[plot:GetAttribute('PlotId')]
  local function p(name,size,pos,color,mat) return part(name,size,origin+pos,color,mat,folder) end
  for _,x in ipairs({-28,28}) do
   p('Entrance stone fin',Vector3.new(.7,23,1.3),Vector3.new(x,12.5,58.4),stone,Enum.Material.Marble)
   p('Entrance color reveal',Vector3.new(.12,21,.12),Vector3.new(x+(x<0 and .48 or -.48),12.5,59.1),accent,Enum.Material.Neon)
  end
  for i=-7,7 do p('Canopy bronze louver',Vector3.new(.16,.15,11),Vector3.new(i*2,13.72,61),bronze,Enum.Material.Metal) end
  for _,x in ipairs({-54,54}) do
   p('Rooftop stepped volume',Vector3.new(12,2,72),Vector3.new(x,44.35,-20),ink,Enum.Material.Metal)
   p('Rooftop ribbon',Vector3.new(.12,.13,72),Vector3.new(x+(x<0 and -6 or 6),45.42,-20),accent,Enum.Material.Neon)
  end
  Assets.Place('LoungeChair',folder,CFrame.new(origin+Vector3.new(-84,1.1,10))*CFrame.Angles(0,-math.pi/2,0))
  Assets.Place('Monstera',folder,CFrame.new(origin+Vector3.new(-84,1.1,26)))
  Assets.Place('Monstera',folder,CFrame.new(origin+Vector3.new(24,1.1,49)))
  -- Slim suspended ring lights frame the salons without adding signage.
  for _,x in ipairs({-28,28}) do
   for _,z in ipairs({-32,11}) do
    local color=x<0 and c.Pink or c.Teal
    for i=1,16 do local a=(i-1)*math.pi/8;local b=i*math.pi/8
     segment('Salon halo',origin+Vector3.new(x+math.sin(a)*7,17.5,z+math.cos(a)*7),origin+Vector3.new(x+math.sin(b)*7,17.5,z+math.cos(b)*7),.16,color,Enum.Material.Neon,folder)
    end
    for _,dx in ipairs({-5,5}) do p('Halo suspension',Vector3.new(.05,1.2,.05),Vector3.new(x+dx,18.2,z),bronze,Enum.Material.Metal) end
   end
  end
  -- Mount art on the solid owner-wing partition; leave exterior glazing clear.
  for i=1,3 do
   local z=-32+(i-1)*15
   p('Atrium art backing',Vector3.new(.15,7,12),Vector3.new(-61.55,8.5,z),ink,Enum.Material.Metal)
   for j=1,3 do local tile=p('Atrium art prism',Vector3.new(.18,2.3,2.3),Vector3.new(-61.35,8.5,z+(j-2)*3),({c.Teal,c.Pink,c.Violet})[(i+j)%3+1],Enum.Material.Neon);tile.CFrame*=CFrame.Angles(math.pi/4,0,0) end
  end
 end
end
return M
