local W={}
local A=require(script.Parent.Architecture)
local C=require(script.Parent.Config)
local L=require(script.Parent.Layout)
local c=C.Colors
function W.Build()
 if workspace:FindFirstChild('PrismWorld') then return workspace.PrismWorld end
 local world=Instance.new('Folder');world.Name='PrismWorld';world.Parent=workspace
 local function p(name,size,pos,color,mat) return A.Part(world,name,size,CFrame.new(pos),color,mat) end
 p('District ground',Vector3.new(720,4,740),Vector3.new(0,-3,20),Color3.fromRGB(39,48,51),Enum.Material.Ground)
 p('Resort esplanade',Vector3.new(486,.4,550),Vector3.new(0,-.3,22),Color3.fromRGB(100,106,111),Enum.Material.Pavement)
 p('Central boulevard',Vector3.new(36,.15,550),Vector3.new(0,.02,22),Color3.fromRGB(37,43,50),Enum.Material.Asphalt)
 for _,z in ipairs({-222,258}) do p('Resort avenue',Vector3.new(486,.16,23),Vector3.new(0,.06,z),Color3.fromRGB(37,43,50),Enum.Material.Asphalt) end
 for z=-235,285,14 do p('Road center line',Vector3.new(.25,.02,7),Vector3.new(0,.12,z),Color3.fromRGB(232,207,130)) end
 for _,x in ipairs({-20,20}) do p('Boulevard curb',Vector3.new(2,.65,550),Vector3.new(x,.22,22),Color3.fromRGB(173,174,166),Enum.Material.Concrete) end
 for _,z in ipairs({-222,258}) do
  for _,x in ipairs({-11,-7,-3,3,7,11}) do p('Pedestrian crossing',Vector3.new(2,.025,12),Vector3.new(x,.17,z),c.Cream) end
 end
 -- Clear physical boundaries: stone retaining walls, railings, gardens and a skyline beyond.
 for _,x in ipairs({-245,245}) do
  local barrier=p('District boundary',Vector3.new(2,16,555),Vector3.new(x,8,22),c.Dark);barrier.Transparency=1
  p('District stone border',Vector3.new(2,4,555),Vector3.new(x,2,22),Color3.fromRGB(95,105,108),Enum.Material.Slate)
  p('District bronze toprail',Vector3.new(.5,.3,555),Vector3.new(x,12,22),c.Gold,Enum.Material.Metal)
  for z=-250,297,10 do p('Perimeter baluster',Vector3.new(.2,8,.2),Vector3.new(x,8,z),c.Gold,Enum.Material.Metal) end
 end
 for _,z in ipairs({-255,300}) do
  local barrier=p('District boundary',Vector3.new(492,16,2),Vector3.new(0,8,z),c.Dark);barrier.Transparency=1
  p('District stone border',Vector3.new(492,4,2),Vector3.new(0,2,z),Color3.fromRGB(95,105,108),Enum.Material.Slate)
  p('District bronze toprail',Vector3.new(492,.3,.5),Vector3.new(0,12,z),c.Gold,Enum.Material.Metal)
  for x=-240,240,10 do p('Perimeter baluster',Vector3.new(.2,8,.2),Vector3.new(x,8,z),c.Gold,Enum.Material.Metal) end
 end
 for _,x in ipairs({-228,228}) do
  p('Perimeter garden',Vector3.new(20,.9,535),Vector3.new(x,.4,22),Color3.fromRGB(45,90,65),Enum.Material.Grass)
  for z=-220,270,55 do A.Palm(world,Vector3.new(x,1,z),1.5) end
 end
 for _,z in ipairs({-213,-160,-100,-10,45,100,158,247}) do
  for _,x in ipairs({-20,20}) do
   A.Cylinder(world,'Boulevard lamppost',.22,11,Vector3.new(x,5.5,z),Color3.fromRGB(115,102,76),Enum.Material.Metal)
   local bulb=A.Ball(world,'Warm street globe',1.2,Vector3.new(x,11.2,z),Color3.fromRGB(255,216,152),Enum.Material.Neon)
   local light=Instance.new('PointLight');light.Color=Color3.fromRGB(255,218,163);light.Range=24;light.Brightness=.7;light.Parent=bulb
  end
 end
 -- Valet vehicles occupy parking bays beyond the pedestrian approach routes.
 for _,park in ipairs({Vector3.new(-165,0,-222),Vector3.new(165,0,258)}) do
  local vehicle=Instance.new('Model');vehicle.Name='Valet grand tourer';vehicle.Parent=world
  local function car(name,size,offset,color,material) return A.Part(vehicle,name,size,CFrame.new(park+offset),color,material) end
  local body=Color3.fromRGB(25,35,42);local trim=Color3.fromRGB(184,151,91);local glass=Color3.fromRGB(50,78,89)
  car('Sculpted body',Vector3.new(13,1.1,5.2),Vector3.new(0,1.65,0),body,Enum.Material.Metal)
  car('Touring cabin',Vector3.new(6.6,1.4,4.5),Vector3.new(-.8,2.83,0),body,Enum.Material.Metal)
  car('Polished hood',Vector3.new(3.8,.2,4.8),Vector3.new(4.35,2.25,0),body,Enum.Material.Metal)
  car('Coach roof',Vector3.new(5.9,.15,4.35),Vector3.new(-.9,3.59,0),body,Enum.Material.Metal)
  for _,z in ipairs({-2.29,2.29}) do
   car('Smoked side glass',Vector3.new(5.5,1.02,.06),Vector3.new(-.9,2.91,z),glass,Enum.Material.Glass)
   car('Window divider',Vector3.new(.12,1.12,.08),Vector3.new(-.5,2.91,z),trim,Enum.Material.Metal)
   car('Chrome beltline',Vector3.new(12.3,.09,.1),Vector3.new(0,2.2,z*1.14),trim,Enum.Material.Metal)
   for _,x in ipairs({-2,1}) do car('Door handle',Vector3.new(.55,.12,.12),Vector3.new(x,2.13,z*1.14),trim,Enum.Material.Metal) end
  end
  for _,x in ipairs({2.55,-4.15}) do local pane=car('Touring windshield',Vector3.new(.08,1.03,4.1),Vector3.new(x,2.91,0),glass,Enum.Material.Glass);pane.Reflectance=.15 end
  for _,x in ipairs({-4.1,4.1}) do for _,z in ipairs({-2.65,2.65}) do
   local tire=A.Cylinder(vehicle,'Tire',1.03,.42,park+Vector3.new(x,1.08,z),Color3.fromRGB(20,22,25),Enum.Material.SmoothPlastic);tire.CFrame=CFrame.new(tire.Position)*CFrame.Angles(0,math.pi/2,0)
   local rim=A.Cylinder(vehicle,'Alloy wheel',.65,.46,park+Vector3.new(x,1.08,z),trim,Enum.Material.Metal);rim.CFrame=CFrame.new(rim.Position)*CFrame.Angles(0,math.pi/2,0)
  end end
  car('Signature grille',Vector3.new(.12,.7,2.3),Vector3.new(6.56,1.9,0),trim,Enum.Material.Metal)
  for z=-.9,.9,.3 do car('Grille flute',Vector3.new(.14,.62,.055),Vector3.new(6.64,1.9,z),body,Enum.Material.Metal) end
  for _,z in ipairs({-1.85,1.85}) do
   car('Headlight',Vector3.new(.12,.32,.65),Vector3.new(6.58,2.04,z),Color3.fromRGB(255,232,186),Enum.Material.Neon)
   car('Tail light',Vector3.new(.12,.3,.7),Vector3.new(-6.58,2.04,z),Color3.fromRGB(190,49,65),Enum.Material.Neon)
  end
  for _,z in ipairs({-4.8,4.8}) do p('Valet bay marking',Vector3.new(18,.025,.12),park+Vector3.new(0,.17,z),c.Gold) end
 end
 -- Arrival pocket plaza with seating and a map of the district.
 p('Arrival plaza',Vector3.new(62,.5,43),Vector3.new(0,.35,9),Color3.fromRGB(194,189,174),Enum.Material.Marble)
 A.Fountain(world,Vector3.new(0,.6,-6),.85)
 for _,x in ipairs({-25,25}) do
  for _,z in ipairs({-4,15}) do
   p('Plaza bench',Vector3.new(3,.5,8),Vector3.new(x,2,z),Color3.fromRGB(68,54,43),Enum.Material.Wood)
   p('Bench back',Vector3.new(.4,2,8),Vector3.new(x+(x<0 and -1.2 or 1.2),2.9,z),Color3.fromRGB(68,54,43),Enum.Material.Wood)
   for _,dz in ipairs({-3,3}) do p('Bench brass legs',Vector3.new(2,.9,.2),Vector3.new(x,1.3,z+dz),c.Gold,Enum.Material.Metal) end
  end
 end
 local board=p('District map',Vector3.new(10,4,.4),Vector3.new(17,3,26),c.Dark);board.CanCollide=false;board.CanQuery=false
 A.Sign(board,'PRISM PALACE DISTRICT\nNORTH: PALACES 01 / 02\nSOUTH: PALACES 03 / 04\nWalk to an entrance to claim your palace',c.Gold,Enum.NormalId.Back)
 local spawn=Instance.new('SpawnLocation');spawn.Name='Arrival';spawn.Size=Vector3.new(7,.3,7);spawn.CFrame=CFrame.new(0,.8,19);spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.Transparency=1;spawn.Parent=world
 local plots=Instance.new('Folder');plots.Name='Plots';plots.Parent=world
 for i,origin in ipairs(L.Origins) do
  local plot=Instance.new('Model');plot.Name='Plot'..i;plot:SetAttribute('PlotId',i);plot:SetAttribute('OwnerId',0);plot:SetAttribute('Origin',origin);plot:SetAttribute('Yaw',i%2==1 and math.pi/2 or -math.pi/2);plot.Parent=plots
  local accent=C.StyleColors[i]
  local built=Instance.new('Folder');built.Name='Built';built.Parent=plot
  require(script.Parent.CasinoShell).Build(plot)
  local pad=A.Part(plot,'ClaimPad',Vector3.new(10,.18,6),CFrame.new(origin+Vector3.new(0,1.13,62)),accent,Enum.Material.Neon)
  A.Sign(pad,'CLAIM PALACE 0'..i,c.Dark,Enum.NormalId.Top)
  local claim=Instance.new('ProximityPrompt');claim.Name='ClaimPrompt';claim.ActionText='Claim palace';claim.ObjectText='Palace 0'..i..' • office + vault included';claim.MaxActivationDistance=10;claim.HoldDuration=.6;claim.RequiresLineOfSight=false;claim.Parent=pad
  local board=A.Part(plot,'OwnerSign',Vector3.new(24,2.5,.25),CFrame.new(origin+Vector3.new(0,10.5,58.55)),c.Dark)
  A.Sign(board,'PALACE 0'..i..'  /  AVAILABLE',accent,Enum.NormalId.Back)
  local desk=A.Part(plot,'HostDesk',Vector3.new(10,3,4),CFrame.new(origin+L.Concierge+Vector3.new(0,2.5,0)),c.Dark,Enum.Material.Marble)
  A.Part(plot,'Concierge brass counter',Vector3.new(10.3,.22,4.3),desk.CFrame*CFrame.new(0,1.65,0),c.Gold,Enum.Material.Metal)
  A.Sign(desk,'GUEST SERVICES',c.Gold,Enum.NormalId.Back)
  local host=Instance.new('ProximityPrompt');host.Name='HostPrompt';host.ActionText='Welcome guest';host.ObjectText='Guest services';host.MaxActivationDistance=9;host.HoldDuration=.7;host.RequiresLineOfSight=false;host.KeyboardKeyCode=Enum.KeyCode.F;host.Parent=desk
  local plans=Instance.new('Folder');plans.Name='Blueprints';plans.Parent=plot
  for _,item in ipairs(C.Items) do
   local model=Instance.new('Model');model.Name=item.id;model:SetAttribute('ItemIndex',item.index);model.Parent=plans
   local pos=origin+L.Interaction(item)
   local anchor=A.Part(model,'Anchor',Vector3.new(.2,.05,.2),CFrame.new(origin+Vector3.new(pos.X-origin.X,L.FloorAt(item)+.06,pos.Z-origin.Z)),c.Gold,Enum.Material.Metal);anchor.CanCollide=false;anchor.CanQuery=false
   local plaque=A.Part(model,'Board',Vector3.new(5,.035,2.7),anchor.CFrame*CFrame.new(0,.015,0),c.Dark);plaque.CanCollide=false;plaque.CanQuery=false
   A.Sign(plaque,item.name:upper()..'\n'..C.Money(item.cost)..'  /  +'..C.Money(item.income)..'/s',accent,Enum.NormalId.Top)
   local ring=A.Cylinder(model,'Build marker',2.2,.08,origin+Vector3.new(pos.X-origin.X,L.FloorAt(item)+.03,pos.Z-origin.Z),accent,Enum.Material.Neon);ring.CanCollide=false;ring.CanQuery=false
   local prompt=Instance.new('ProximityPrompt');prompt.Name='BuildPrompt';prompt.ActionText='Install • '..C.Money(item.cost);prompt.ObjectText=item.name;prompt.HoldDuration=.7;prompt.MaxActivationDistance=9;prompt.RequiresLineOfSight=false;prompt.Enabled=false;prompt.Parent=anchor
   model:SetAttribute('Available',false);for _,o in ipairs(model:GetDescendants()) do if o:IsA('BasePart') then o.Transparency=1;o.CanCollide=false elseif o:IsA('SurfaceGui') then o.Enabled=false end end
  end
 end
 -- A layered skyline sits beyond the closed resort perimeter, never in the walkable district.
 local rng=Random.new(73)
 for i=1,18 do
  local x,z
  if i<=6 then x=-289;z=-210+i*76 elseif i<=12 then x=289;z=-210+(i-6)*76 else x=(i-15.5)*87;z=-300 end
  local h=rng:NextInteger(52,124);local w=rng:NextInteger(29,42);local tint=({c.Teal,c.Gold,c.Violet})[i%3+1]
  p('City hotel',Vector3.new(w,h,34),Vector3.new(x,h/2,z),Color3.fromRGB(31,40,55),Enum.Material.Concrete)
  p('Hotel setback',Vector3.new(w*.76,8,26),Vector3.new(x,h+4,z),Color3.fromRGB(42,50,63),Enum.Material.Metal)
  p('Hotel cornice',Vector3.new(w+1,.6,35),Vector3.new(x,h,z),tint,Enum.Material.Neon)
  for y=10,h-3,12 do for bay=-2,2 do
   local pos=i<=12 and Vector3.new(x+(x<0 and w/2+.1 or -w/2-.1),y,z+bay*5.6) or Vector3.new(x+bay*6,y,z+17.1)
   local size=i<=12 and Vector3.new(.1,5,3.3) or Vector3.new(3.3,5,.1)
   p('City window',size,pos,(i+bay+math.floor(y))%3==0 and Color3.fromRGB(225,187,116) or tint:Lerp(Color3.fromRGB(85,116,135),.65),Enum.Material.Neon)
  end end
 end
 -- A complete resort horizon: distant silhouettes behind a jewel-lit waterfront.
 for i=1,16 do
  local x=-360+(i-1)*48;local z=i%2==0 and 369 or -376
  local h=65+(i*37)%102;local width=32+(i%3)*7;local hue=({c.Teal,c.Pink,c.Violet,c.Gold})[i%4+1]
  p('Skyline landmark',Vector3.new(width,h,38),Vector3.new(x,h/2,z),Color3.fromRGB(43,46,77),Enum.Material.Concrete)
  p('Landmark crown',Vector3.new(width*.7,12,29),Vector3.new(x,h+6,z),Color3.fromRGB(57,52,93),Enum.Material.Metal)
  p('Illuminated skyline crown',Vector3.new(width*.74,.6,30),Vector3.new(x,h+12,z),hue,Enum.Material.Neon)
  for _,dx in ipairs({-width/2+.3,width/2-.3}) do
   p('Skyline vertical light',Vector3.new(.35,h*.86,.35),Vector3.new(x+dx,h*.49,z+(z>0 and -19.1 or 19.1)),hue,Enum.Material.Neon)
  end
  for y=8,h-4,9 do
   p('Skyline ribbon window',Vector3.new(width-6,2,.15),Vector3.new(x,y,z+(z>0 and -19.1 or 19.1)),hue:Lerp(Color3.fromRGB(252,213,171),.35),Enum.Material.Neon)
  end
 end
 for _,z in ipairs({-279,324}) do
  p('Reflecting lagoon',Vector3.new(480,.14,32),Vector3.new(0,-.1,z),Color3.fromRGB(31,105,142),Enum.Material.Glass).Reflectance=.25
  for _,dz in ipairs({-16,16}) do p('Lagoon light ribbon',Vector3.new(480,.15,.25),Vector3.new(0,.25,z+dz),dz<0 and c.Violet or c.Teal,Enum.Material.Neon) end
  for x=-216,216,36 do
   p('Lagoon terrace island',Vector3.new(9,.8,10),Vector3.new(x,.3,z),Color3.fromRGB(55,69,92),Enum.Material.Slate)
   A.Palm(world,Vector3.new(x,.8,z),1.8)
  end
 end
 for _,x in ipairs({-228,228}) do
  for z=-233,280,28 do
   local color=({c.Pink,c.Violet,c.Teal})[(math.floor((z+233)/28)%3)+1]
   p('Garden lantern base',Vector3.new(3,.3,3),Vector3.new(x,1,z),c.Gold,Enum.Material.Metal)
   local lantern=p('Garden jewel lantern',Vector3.new(.65,2.4,.65),Vector3.new(x,2.3,z),color,Enum.Material.Neon)
   local glow=Instance.new('PointLight');glow.Color=color;glow.Range=12;glow.Brightness=.6;glow.Parent=lantern
   for j=1,4 do
    local blossom=A.Ball(world,'Resort flowering border',1.6,Vector3.new(x+(j%2==0 and 4 or -4),1.5,z+math.floor(j/2)*3),j%2==0 and c.Pink or c.Violet,Enum.Material.SmoothPlastic);blossom.CanCollide=false
   end
  end
 end
 -- Facade accents make the district readable from the arrival plaza.
 for _,plot in ipairs(plots:GetChildren()) do
  local origin=plot:GetAttribute('Origin');local hue=C.StyleColors[plot:GetAttribute('PlotId')]
  for _,x in ipairs({-30,30}) do A.Part(plot,'Palace facade light',Vector3.new(.24,22,.24),CFrame.new(origin+Vector3.new(x,12,58.45)),hue,Enum.Material.Neon) end
  A.Part(plot,'Arrival canopy glow',Vector3.new(33,.14,.22),CFrame.new(origin+Vector3.new(0,14,67.5)),hue,Enum.Material.Neon)
 end
 require(script.Parent.ModernResort).Build(world,A,C)
 require(script.Parent.District).Build(world,A,C)
 local Construction=require(script.Parent.Construction)
 for _,plot in ipairs(plots:GetChildren()) do Construction.Extend(plot);Construction.Apply(plot,{},{},0,0) end
 local lighting=game:GetService('Lighting');lighting.ClockTime=17.8;lighting.Brightness=2;lighting.Ambient=Color3.fromRGB(68,66,82);lighting.OutdoorAmbient=Color3.fromRGB(100,111,136);lighting.ExposureCompensation=-.35;lighting.EnvironmentDiffuseScale=1;lighting.EnvironmentSpecularScale=1;lighting.GlobalShadows=true
 local bloom=lighting:FindFirstChild('PrismBloom') or Instance.new('BloomEffect');bloom.Name='PrismBloom';bloom.Intensity=.09;bloom.Size=20;bloom.Threshold=2.2;bloom.Parent=lighting
 local at=lighting:FindFirstChild('PrismAtmosphere') or Instance.new('Atmosphere');at.Name='PrismAtmosphere';at.Density=.22;at.Offset=.2;at.Color=Color3.fromRGB(173,183,210);at.Decay=Color3.fromRGB(73,66,103);at.Haze=1.3;at.Parent=lighting
 local grade=lighting:FindFirstChild('PrismGrade') or Instance.new('ColorCorrectionEffect');grade.Name='PrismGrade';grade.Contrast=.06;grade.Saturation=.06;grade.TintColor=Color3.fromRGB(249,244,255);grade.Parent=lighting
 workspace:SetAttribute('PrismVersion',C.Version)
 return world
end
return W
