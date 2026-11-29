local M={}
function M.Build(world,A,C)
 local folder=Instance.new('Folder');folder.Name='CityHorizon';folder.Parent=world
 local c=C.Colors;local rng=Random.new(9125)
 local function p(name,size,pos,color,mat) return A.Part(folder,name,size,CFrame.new(pos),color,mat or Enum.Material.Concrete) end
 p('Continuous city ground',Vector3.new(2400,5,2400),Vector3.new(0,-5,20),Color3.fromRGB(29,35,53))
 -- Four closed city blocks surround every view from all four floors.
 for row=1,4 do
  local radius=355+(row-1)*112
  for side=1,4 do
   for i=-6-row,6+row do
    local span=radius*2/(13+row*2);local offset=i*span
    local h=65+row*28+rng:NextInteger(0,90);local width=span+2
    local center=side==1 and Vector3.new(offset,h/2,-radius) or side==2 and Vector3.new(offset,h/2,radius+20) or side==3 and Vector3.new(-radius,h/2,offset) or Vector3.new(radius,h/2,offset)
    local face=(Vector3.new(0,h/2,10)-center).Unit;local hue=C.StyleColors[(i+side+row)%4+1]
    local size=side<3 and Vector3.new(width,h,55) or Vector3.new(55,h,width)
    p('District tower R'..row,size,center,Color3.fromRGB(28+row*3,33+row*4,52+row*7))
    local top=p('Neon tower crown',Vector3.new(size.X+1,.5,size.Z+1),center+Vector3.new(0,h/2,0),hue,Enum.Material.Neon)
    local front=side==1 and Vector3.new(0,0,27.6) or side==2 and Vector3.new(0,0,-27.6) or side==3 and Vector3.new(27.6,0,0) or Vector3.new(-27.6,0,0)
    for j=1,5 do
     local strip=side<3 and Vector3.new(width-7,1.7,.14) or Vector3.new(.14,1.7,width-7)
     p('Distant ribbon windows',strip,center+front+Vector3.new(0,-h/2+h*j/6,0),hue:Lerp(c.Cream,.35),Enum.Material.Neon)
    end
    if i%3==0 then p('Tower antenna',Vector3.new(.7,14,.7),center+Vector3.new(0,h/2+7,0),hue,Enum.Material.Neon) end
   end
  end
 end
 for _,x in ipairs({-860,860}) do p('Continuous distant city mass',Vector3.new(100,265,1820),Vector3.new(x,125,20),Color3.fromRGB(46,49,75)) end
 for _,z in ipairs({-850,890}) do p('Continuous distant city mass',Vector3.new(1820,265,100),Vector3.new(0,125,z),Color3.fromRGB(46,49,75)) end
 local secrets=Instance.new('Folder');secrets.Name='DistrictSecrets';secrets.Parent=world
 local names={'The tiny founder','Midnight gardener','A golden guest','The lost constellation','Velvet rooftop dream'}
 local positions={Vector3.new(-222,1,-210),Vector3.new(221,1,257),Vector3.new(-184,1,22),Vector3.new(184,1,-238),Vector3.new(18,1,275)}
 for i,pos in ipairs(positions) do
  local model=Instance.new('Model');model.Name='Secret'..i;model.Parent=secrets
  A.Cylinder(model,'Secret pedestal',1.2,.35,pos,c.Dark,Enum.Material.Marble)
  local body=A.Ball(model,'Tiny golden visitor',1.25,pos+Vector3.new(0,.8,0),c.Gold,Enum.Material.Metal)
  local head=A.Ball(model,'Visitor head',.8,pos+Vector3.new(.3,1.5,0),C.StyleColors[i%4+1],Enum.Material.Metal)
  for _,z in ipairs({-.28,.28}) do A.Ball(model,'Curious eyes',.14,pos+Vector3.new(.6,1.62,z),c.Dark) end
  local prompt=Instance.new('ProximityPrompt');prompt.Name='SecretPrompt';prompt.ActionText='Inspect curious visitor';prompt.ObjectText='A tiny discovery';prompt.HoldDuration=.5;prompt.MaxActivationDistance=8;prompt.RequiresLineOfSight=false;prompt.Parent=body;prompt:SetAttribute('SecretId',tostring(i));prompt:SetAttribute('SecretName',names[i])
 end
 -- Public street furniture, outside player-owned building footprints.
 for _,x in ipairs({-224,224}) do
  for z=-200,260,92 do
   p('District flower trough',Vector3.new(7,1,4),Vector3.new(x,1,z),c.Dark,Enum.Material.Marble)
   for i=1,5 do A.Ball(folder,'Boulevard flowers',1.4,Vector3.new(x+(i-3)*1.25,2,z),C.StyleColors[i%4+1]) end
  end
 end
end
return M
