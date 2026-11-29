local M=require(script.Parent.Models)
local P=M.Palette
local Land={}
local function reserved(position)
 local radius=require(script.Parent.Config).PlotRadius
 for i=0,3 do local a=i*math.pi/2;local cf=CFrame.lookAt(Vector3.new(math.sin(a)*radius,0,math.cos(a)*radius),Vector3.zero);local p=cf:PointToObjectSpace(position)
  if math.abs(p.X)<112 and p.Z>-72 and p.Z<145 then return true end
 end
 return false
end
local function wedge(parent,name,size,cf,color)
 local p=Instance.new("WedgePart");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=Enum.Material.Basalt;p.Anchored=true;p.Parent=parent;return p
end
function Land.Build(parent)
 local random=Random.new(91813)
 local skyline=M.Model(parent,"CanyonRim")
 local terrain=workspace.Terrain
 terrain:Clear();terrain:SetMaterialColor(Enum.Material.Rock,Color3.fromRGB(83,88,86))
 terrain:SetMaterialColor(Enum.Material.Basalt,Color3.fromRGB(64,72,78))
 for i=1,40 do
  local a=i*math.pi*2/40;local radius=random:NextNumber(450,480)
  terrain:FillBall(Vector3.new(math.sin(a)*radius,random:NextNumber(-10,18),math.cos(a)*radius),random:NextNumber(52,82),Enum.Material.Rock)
 end
 for i=1,25 do
  local a=i*math.pi*2/25;local radius=random:NextNumber(440,480)
  local width=random:NextNumber(42,70);local h=random:NextNumber(34,84);local depth=random:NextNumber(45,70)
  local yaw=a+random:NextNumber(-.4,.4)
  local cf=CFrame.new(math.sin(a)*radius,h/2+5,math.cos(a)*radius)*CFrame.Angles(random:NextNumber(-.22,.22),yaw,random:NextNumber(-.18,.18))
  local c=Color3.fromRGB(62+random:NextInteger(0,14),68+random:NextInteger(0,14),76+random:NextInteger(0,12))
  wedge(skyline,"BasaltSpire",Vector3.new(width,h,depth),cf,c)
  wedge(skyline,"BasaltSpire",Vector3.new(width*.85,h*.86,depth*.85),cf*CFrame.new(0,-h*.07,depth*.6)*CFrame.Angles(0,math.pi,0),c)
  if i%7==0 then
   local structure=CFrame.new(math.sin(a)*(radius-20),0,math.cos(a)*(radius-20))*CFrame.Angles(0,a,0)
   for j=1,3 do
    local x=(j-2)*10;local height=35+j*9
    M.Part(skyline,"DistantSilo",Vector3.new(7,height,7),structure*CFrame.new(x,height/2,0),P.steel)
    M.Glow(skyline,"WarningBeacon",Vector3.new(1.2,1.2,1.2),structure*CFrame.new(x,height+.5,0),P.red)
   end
   M.Part(skyline,"PipeBridge",Vector3.new(35,1.5,2),structure*CFrame.new(0,24,0),P.edge)
  end
 end
 -- Scattered outcrops break up the salvage fields, leaving the four deployment roads clear.
 for i=1,75 do
  local a=random:NextNumber(0,math.pi*2);local radius=random:NextNumber(115,255)
  local x,z=math.sin(a)*radius,math.cos(a)*radius
  if math.abs(x)>66 and math.abs(z)>66 and not reserved(Vector3.new(x,0,z)) then
   local size=random:NextNumber(2,7);local h=random:NextNumber(2,9)
   local cf=CFrame.new(x,h/2-1,z)*CFrame.Angles(random:NextNumber(-.1,.1),a,random:NextNumber(-.15,.15))
   wedge(parent,"ScatteredBasalt",Vector3.new(size,h,size*1.3),cf,Color3.fromRGB(70,78,80))
   M.Part(parent,"Rubble",Vector3.new(size*1.4,.6,size*1.4),CFrame.new(x,-.6,z),Color3.fromRGB(61,64,60),Enum.Material.Ground)
  end
 end
 local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds",workspace.Terrain)
 clouds.Cover=.94;clouds.Density=.78;clouds.Color=Color3.fromRGB(142,153,171)
 return skyline
end
return Land
