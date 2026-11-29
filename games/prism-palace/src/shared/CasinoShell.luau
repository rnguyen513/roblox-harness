local S={}
local A=require(script.Parent.Architecture)
local C=require(script.Parent.Config)
local L=require(script.Parent.Layout)
local c=C.Colors
local cream=Color3.fromRGB(210,219,226)
local ink=Color3.fromRGB(25,32,43)
local gold=Color3.fromRGB(203,174,113)
local function folder(parent,name) local f=Instance.new('Folder');f.Name=name;f.Parent=parent;return f end
function S.Build(plot)
 local origin=plot:GetAttribute('Origin')
 local shell=folder(plot,'Architecture')
 local function p(name,size,pos,color,mat,parent) return A.Part(parent or shell,name,size,CFrame.new(origin+pos),color or cream,mat or Enum.Material.SmoothPlastic) end
 local function sign(name,text,pos,size,face,color)
  local b=p(name,size or Vector3.new(12,2,.2),pos,ink);A.Sign(b,text,color or c.Gold,face or Enum.NormalId.Back);return b
 end
 local function light(pos,size)
  local b=p('Warm ceiling light',size or Vector3.new(5,.1,.35),pos,Color3.fromRGB(255,222,163),Enum.Material.Neon)
  local l=Instance.new('PointLight');l.Color=Color3.fromRGB(255,222,182);l.Range=29;l.Brightness=.35;l.Shadows=false;l.Parent=b
 end
 local function wall(name,from,to,height,bottom,windows)
  bottom=bottom or 1;local d=to-from;local length=d.Magnitude;local mid=(from+to)/2
  local cf=CFrame.lookAt(origin+Vector3.new(mid.X,bottom+height/2,mid.Z),origin+Vector3.new(to.X,bottom+height/2,to.Z))*CFrame.Angles(0,math.pi/2,0)
  -- Real apertures: masonry bands and piers leave clear space behind every pane.
  local function piece(label,x,y,w,h,depth,color,material)
   return A.Part(shell,label,Vector3.new(w,h,depth),cf*CFrame.new(x,y-height/2,0),color,material)
  end
  if windows and length>=10 then
   local centers={};for dx=-length/2+5,length/2-4,10 do table.insert(centers,dx) end
   local rows={{4.7,math.min(15,height-2)}}
   if height>32 then table.insert(rows,{24,math.min(36,height-2)}) end
   local lastY=0
   for _,row in ipairs(rows) do
    local low,high=row[1],row[2]
    piece(name,0,(lastY+low)/2,length,low-lastY,.65,cream,Enum.Material.Concrete)
    local edge=-length/2
    for _,dx in ipairs(centers) do
     local left,right=dx-3.4,dx+3.4
     piece(name,(edge+left)/2,(low+high)/2,left-edge,high-low,.65,cream,Enum.Material.Concrete)
     local pane=piece('Clear resort window',dx,(low+high)/2,6.8,high-low,.12,Color3.fromRGB(181,224,235),Enum.Material.Glass)
     pane.Transparency=.82;pane.Reflectance=.025;pane.CastShadow=false;pane:SetAttribute('ClearAperture',true)
     for _,x in ipairs({left,right}) do piece('Window mullion',x,(low+high)/2,.16,high-low+.18,.8,gold,Enum.Material.Metal) end
     for _,y in ipairs({low,high}) do piece('Window sill',dx,y,7,.18,.95,gold,Enum.Material.Metal) end
     edge=right
    end
    if edge<length/2 then piece(name,(edge+length/2)/2,(low+high)/2,length/2-edge,high-low,.65,cream,Enum.Material.Concrete) end
    lastY=high
   end
   piece(name,0,(lastY+height)/2,length,height-lastY,.65,cream,Enum.Material.Concrete)
  else piece(name,0,height/2,length,height,.65,cream,Enum.Material.Concrete) end
  for _,dy in ipairs({.3,4.5,height-.6}) do piece('Wall brass reveal',0,dy,length,.1,.72,gold,Enum.Material.Metal) end
  for _,side in ipairs({-1,1}) do
   local velvet=A.Part(shell,'Velvet wall panel',Vector3.new(length,3.7,.055),cf*CFrame.new(0,-height/2+2.2,side*.37),Color3.fromRGB(42,37,91),Enum.Material.Fabric);velvet:SetAttribute('HouseAccent',true)
   for dx=-length/2+1,length/2-1,16 do A.Part(shell,'Wainscot stile',Vector3.new(.07,3.5,.075),cf*CFrame.new(dx,-height/2+2.2,side*.41),gold,Enum.Material.Metal) end
   local ribbon=A.Part(shell,'Jewel cove',Vector3.new(length,.14,.1),cf*CFrame.new(0,height/2-1.2,side*.39),side==1 and c.Violet or c.Teal,Enum.Material.Neon);ribbon.CanCollide=false
  end
 end
 -- Four overlapping slabs form a stepped, nonrectangular footprint.
 for _,r in ipairs(L.Zones) do
  p(r.name..' foundation',Vector3.new(r.x2-r.x1,1,r.z2-r.z1),Vector3.new((r.x1+r.x2)/2,.5,(r.z1+r.z2)/2),cream,Enum.Material.Marble)
  local roofY=r.name=='Grand Hall' and 43 or r.name=='Arrival Pavilion' and 25 or 22
  local roof=p(r.name..' roof',Vector3.new(r.x2-r.x1+1,.7,r.z2-r.z1+1),Vector3.new((r.x1+r.x2)/2,roofY,(r.z1+r.z2)/2),ink,Enum.Material.Metal);roof:SetAttribute('Roof',true)
 end
 -- Outer polygon with a fourteen-stud entrance beneath a glazed canopy.
 local edges={
  {{-88,-70},{-62,-70},21,true},{{-62,-70},{62,-70},42,true},{{62,-70},{88,-70},21,true},{{88,-70},{88,12},21,true},{{88,12},{62,12},21,true},
  {{62,12},{62,30},42,true},{{62,30},{30,30},21,true},{{30,30},{30,58},24,true},
  {{30,58},{7,58},24,false},{{-7,58},{-30,58},24,false},{{-30,58},{-30,30},24,true},
  {{-30,30},{-88,30},21,true},{{-88,30},{-88,-70},21,true},
 }
 for _,e in ipairs(edges) do wall('Exterior wall',Vector3.new(e[1][1],0,e[1][2]),Vector3.new(e[2][1],0,e[2][2]),e[3],1,e[4]) end
 -- Higher central volume rises above the lower side wings.
 wall('Upper west facade',Vector3.new(-62,0,-70),Vector3.new(-62,0,30),21,22,true)
 wall('Upper east facade',Vector3.new(62,0,-70),Vector3.new(62,0,12),21,22,true)
 wall('Upper front facade',Vector3.new(-62,0,30),Vector3.new(62,0,30),21,22,true)
 p('Entrance lintel',Vector3.new(14,12,.7),Vector3.new(0,19,58),cream)
 p('Entrance canopy',Vector3.new(34,.6,13),Vector3.new(0,14.2,61),ink,Enum.Material.Metal)
 for _,x in ipairs({-16,16}) do p('Canopy post',Vector3.new(.5,14,.5),Vector3.new(x,7,65),gold,Enum.Material.Metal) end
 sign('Facade crest','P R I S M\nP A L A C E',Vector3.new(0,20,58.5),Vector3.new(19,6,.2),Enum.NormalId.Back)
 for _,x in ipairs({-6.5,6.5}) do p('Entry door jamb',Vector3.new(.3,12,.7),Vector3.new(x,7,58),gold,Enum.Material.Metal) end
 -- Automatic sliding doors preserve a generous entry when guests approach.
 for _,x in ipairs({-3.3,3.3}) do local glass=p('Sliding entrance door',Vector3.new(6.4,11,.18),Vector3.new(x,6.6,58),Color3.fromRGB(125,168,176),Enum.Material.Glass);glass.Transparency=.65;glass:SetAttribute('SlideSide',x<0 and -1 or 1) end
 p('Arrival carpet',Vector3.new(12,.06,27),Vector3.new(0,1.03,43.5),Color3.fromRGB(73,39,114),Enum.Material.Fabric)
 for _,x in ipairs({-6,6}) do p('Arrival brass inlay',Vector3.new(.08,.08,27),Vector3.new(x,1.04,43.5),gold,Enum.Material.Metal) end
 -- A layered art-deco ceiling medallion crowns the double-height atrium.
 for ring=1,3 do
  local radius=13+ring*2
  for j=1,12 do
   local angle=j*math.pi/6
   local beam=p('Atrium ceiling medallion',Vector3.new(radius*.52,.12,.18),Vector3.new(math.sin(angle)*radius,42.45,math.cos(angle)*radius-18),gold,Enum.Material.Metal);beam.CFrame*=CFrame.Angles(0,angle,0)
  end
 end
 -- Distinct salons and clear circulation aisles, with inlaid brass paths.
 for _,x in ipairs({-28,28}) do
  p('Salon carpet',Vector3.new(32,.05,73),Vector3.new(x,1.025,-14),x<0 and Color3.fromRGB(88,38,125) or Color3.fromRGB(20,108,111),Enum.Material.Fabric)
  for _,sx in ipairs({-16,16}) do p('Salon carpet edge',Vector3.new(.08,.065,73),Vector3.new(x+sx,1.035,-14),gold,Enum.Material.Metal) end
  for z=-48,20,8 do
   local inlay=p('Carpet diamond',Vector3.new(1,.025,1),Vector3.new(x,1.065,z),gold,Enum.Material.Metal);inlay.CFrame*=CFrame.Angles(0,math.pi/4,0);inlay.CanCollide=false
  end
 end
 for _,x in ipairs({-10,10}) do p('Atrium floor inlay',Vector3.new(.1,.04,83),Vector3.new(x,1.05,-12),gold,Enum.Material.Metal) end
 for _,x in ipairs({-38,38}) do
  for _,z in ipairs({-53,-27,0,25}) do
   A.Cylinder(shell,'Fluted atrium column',.75,18,origin+Vector3.new(x,10,z),cream,Enum.Material.Marble)
   A.Cylinder(shell,'Column plinth',1.25,.7,origin+Vector3.new(x,1.5,z),gold,Enum.Material.Metal)
   A.Cylinder(shell,'Column capital',1.35,.65,origin+Vector3.new(x,18.8,z),gold,Enum.Material.Metal)
   local sconce=p('Column sconce',Vector3.new(.35,2.2,.35),Vector3.new(x+(x<0 and 1 or -1),8,z),Color3.fromRGB(255,221,170),Enum.Material.Neon)
   local wash=Instance.new('PointLight');wash.Color=Color3.fromRGB(255,219,167);wash.Brightness=.35;wash.Range=22;wash.Parent=sconce

  end
 end
 for _,x in ipairs({-36,36}) do
  local color=x<0 and c.Pink or c.Teal
  p('Salon luminous cornice',Vector3.new(.22,.22,74),Vector3.new(x,18.85,-13),color,Enum.Material.Neon)
  for _,z in ipairs({-43,-10,20}) do
   local fixture=p('Jewel wash fixture',Vector3.new(1,.15,1),Vector3.new(x,18.5,z),color,Enum.Material.Neon)
   local wash=Instance.new('PointLight');wash.Color=color;wash.Range=25;wash.Brightness=.5;wash.Shadows=false;wash.Parent=fixture
  end
 end
 -- A real U-shaped mezzanine; the atrium remains open from floor to ceiling.
 p('Upper rear gallery',Vector3.new(124,.8,34),Vector3.new(0,19.6,-53),cream,Enum.Material.Marble)
 p('Upper west gallery',Vector3.new(22,.8,59),Vector3.new(-51,19.6,-6.5),cream,Enum.Material.Marble)
 p('Upper east landing',Vector3.new(22,.8,18),Vector3.new(51,19.6,-27),cream,Enum.Material.Marble)
 local function rail(size,pos)
  local pane=p('Gallery balustrade',size,pos,Color3.fromRGB(129,174,177),Enum.Material.Glass);pane.Transparency=.65
  p('Brass handrail',Vector3.new(size.X+.12,.18,size.Z+.12),pos+Vector3.new(0,1.65,0),gold,Enum.Material.Metal)
 end
 rail(Vector3.new(79,3,.18),Vector3.new(.5,21.6,-35.8))
 rail(Vector3.new(.18,3,59),Vector3.new(-39.9,21.6,-6.5))
 rail(Vector3.new(22,3,.18),Vector3.new(-51,21.6,23))
 rail(Vector3.new(.18,3,17),Vector3.new(39.9,21.6,-27))
 -- 38 half-stud risers: walkable by a normal Humanoid without jumping.
 local stairs=folder(plot,'GrandStair')
 for i=1,38 do
  local h=i*.5
  p('Stair'..i,Vector3.new(10,h,1.08),Vector3.new(52,1+h/2,20-i),cream,Enum.Material.Marble,stairs)
  p('Stair nosing',Vector3.new(10,.055,.11),Vector3.new(52,1+h+.035,20-i+.47),gold,Enum.Material.Metal,stairs)
 end
 for _,x in ipairs({46.8,57.2}) do
  for i=0,9 do p('Stair baluster',Vector3.new(.14,3.1,.14),Vector3.new(x,2.6+i*2,20-i*4),gold,Enum.Material.Metal,stairs) end
  local from=origin+Vector3.new(x,4.1,20);local to=origin+Vector3.new(x,23.1,-18)
  A.Part(stairs,'Stair handrail',Vector3.new(.22,.22,(to-from).Magnitude),CFrame.lookAt((from+to)/2,to),gold,Enum.Material.Metal)
 end
 sign('Stair directory','UPPER GALLERY  ↗',Vector3.new(61.55,7,22),Vector3.new(.2,1.5,11),Enum.NormalId.Left)
 -- Arrival directions live in the directory UI; keep the atrium sightline open.
 -- Owner wing: office, vault and conservatory, each entered through a real doorway.
 wall('Office inner wall',Vector3.new(-62,0,30),Vector3.new(-62,0,21),18)
 wall('Office inner wall',Vector3.new(-62,0,9),Vector3.new(-62,0,-44),18)
 wall('Conservatory inner wall',Vector3.new(-62,0,-58),Vector3.new(-62,0,-70),18)
 wall('Office partition',Vector3.new(-88,0,-2),Vector3.new(-80,0,-2),18)
 wall('Office partition',Vector3.new(-70,0,-2),Vector3.new(-62,0,-2),18)
 wall('Vault rear partition',Vector3.new(-88,0,-40),Vector3.new(-62,0,-40),18)
 p('Office ceiling',Vector3.new(26,.5,38),Vector3.new(-75,19,-21),ink)
 p('Office carpet',Vector3.new(23,.07,28),Vector3.new(-75,1.06,14),Color3.fromRGB(44,54,71),Enum.Material.Fabric)
 sign('Office doorway','OWNER OFFICE',Vector3.new(-62,11,15),Vector3.new(.2,2,10),Enum.NormalId.Right)
 local desk=p('ManagerDesk',Vector3.new(10,2.8,4),Vector3.new(-77,2.4,19),Color3.fromRGB(76,48,37),Enum.Material.Wood)
 p('Manager desk marble',Vector3.new(10.4,.22,4.3),Vector3.new(-77,3.91,19),ink,Enum.Material.Marble)
 for _,x in ipairs({-81,-73}) do p('Desk brass foot',Vector3.new(.18,2.8,3.7),Vector3.new(x,2.4,19),gold,Enum.Material.Metal) end
 p('Desk blotter',Vector3.new(4,.05,2.2),Vector3.new(-77,4.05,19),Color3.fromRGB(30,84,71),Enum.Material.Fabric)
 local ledger=p('OfficeTerminal',Vector3.new(3,1.4,.15),Vector3.new(-76,4.8,20),ink)
 A.Sign(ledger,'PRISM OPERATIONS\nYOUR LEGACY STARTS HERE',c.Gold,Enum.NormalId.Back)
 local prompt=Instance.new('ProximityPrompt');prompt.Name='OfficePrompt';prompt.ActionText='Review palace';prompt.ObjectText="Owner's desk";prompt.MaxActivationDistance=9;prompt.RequiresLineOfSight=false;prompt.Parent=ledger
 p('Executive chair seat',Vector3.new(3,.6,3),Vector3.new(-77,2.3,24),Color3.fromRGB(26,58,58),Enum.Material.Fabric)
 p('Executive chair back',Vector3.new(3,3,.5),Vector3.new(-77,3.5,25.3),Color3.fromRGB(26,58,58),Enum.Material.Fabric)
 for i=1,4 do
  p('Office library shelf',Vector3.new(1.8,.18,18),Vector3.new(-86,2+i*2.3,12),gold,Enum.Material.Metal)
  for k=1,11 do p('Leather-bound volume',Vector3.new(1.2,1.65,.45),Vector3.new(-86,2.95+i*2.3,3+k*1.4),({ink,c.Violet,Color3.fromRGB(105,48,52),Color3.fromRGB(43,86,75)})[(k+i)%4+1],Enum.Material.Fabric) end
 end
 local painting=p('Office framed art',Vector3.new(7,5,.3),Vector3.new(-84,10,-1.5),gold,Enum.Material.Metal);A.Sign(painting,'P R I S M\nTHE FOUNDER COLLECTION',ink,Enum.NormalId.Back)
 A.Palm(shell,origin+Vector3.new(-66,1,26),.6)
 -- Open vault portal and a large, offset wheel door: room stays physically accessible.
 p('Vault lintel',Vector3.new(12,7,1),Vector3.new(-75,15.5,-2),ink,Enum.Material.Metal)
 for _,x in ipairs({-80,-70}) do p('Vault jamb',Vector3.new(.6,11,1.2),Vector3.new(x,6.5,-2),gold,Enum.Material.Metal) end
 local door=p('Vault door',Vector3.new(.7,10,8),Vector3.new(-80.4,6,-6),Color3.fromRGB(90,104,113),Enum.Material.Metal)
 local wheel=A.Cylinder(shell,'Vault locking wheel',1.6,.2,origin+Vector3.new(-79.9,6,-6),gold,Enum.Material.Metal);wheel.CFrame=CFrame.new(origin+Vector3.new(-79.9,6,-6))
 for j=1,8 do local angle=j*math.pi/4;p('Vault bolt',Vector3.new(.6,.45,.45),Vector3.new(-79.9,6+math.cos(angle)*3.8,-6+math.sin(angle)*3),gold,Enum.Material.Metal) end
 sign('Vault heading','THE VAULT\nPROGRESS SAVES AUTOMATICALLY',Vector3.new(-75,12,-1.3),Vector3.new(11,2.8,.2),Enum.NormalId.Back)
 for _,x in ipairs({-85,-65}) do
  for level=1,3 do
   p('Vault shelf',Vector3.new(3,.2,23),Vector3.new(x,level*2.7,-19),ink,Enum.Material.Metal)
   for z=-27,-11,4 do
    for k=1,3 do p('Bullion ingot',Vector3.new(1.15,.45,2.2),Vector3.new(x+(k-2)*.82,level*2.7+.35,z),gold,Enum.Material.Metal) end
   end
  end
 end
 local vaultDisplay=p('VaultBalance',Vector3.new(10,4,.2),Vector3.new(-75,7,-39.5),ink)
 A.Sign(vaultDisplay,'THE VAULT\n$250',c.Gold,Enum.NormalId.Back)
 local vaultPrompt=Instance.new('ProximityPrompt');vaultPrompt.Name='VaultPrompt';vaultPrompt.ActionText='Inspect reserves';vaultPrompt.ObjectText='Palace vault';vaultPrompt.MaxActivationDistance=10;vaultPrompt.RequiresLineOfSight=false;vaultPrompt.Parent=vaultDisplay
 -- Ceiling coffers and restrained warm illumination at both levels.
 for _,x in ipairs({-51,-25,0,25,51}) do
  for _,z in ipairs({-55,-25,5}) do
   local y=(math.abs(x)>39 or z< -35) and 18.85 or 42.4
   p('Coffered ceiling rib',Vector3.new(18,.2,.3),Vector3.new(x,y,z),gold,Enum.Material.Metal)
   light(Vector3.new(x,y-.1,z),Vector3.new(8,.12,.3))
   if math.abs(x)>39 or z< -35 then light(Vector3.new(x,42.3,z),Vector3.new(7,.12,.3)) end
  end
 end
 for _,pos in ipairs({Vector3.new(-75,20.5,15),Vector3.new(-75,18.5,-18),Vector3.new(-75,20.5,-53),Vector3.new(74,20.5,-17),Vector3.new(74,20.5,-49),Vector3.new(0,24.3,44)}) do light(pos,Vector3.new(9,.12,.4)) end
 -- Keep the exterior glazing open; the art collection uses solid interior partitions.
 local clock=p('Lobby clock',Vector3.new(5,5,.25),Vector3.new(0,16,29.6),gold,Enum.Material.Metal)
 A.Sign(clock,'P R I S M\nIX  ·  XII  ·  III\nEVENING EDITION',ink,Enum.NormalId.Back)
 -- Decorative facade ribs, cornices and hotel identity.
 for _,x in ipairs({-61,61}) do p('Grand hall cornice',Vector3.new(1.1,.8,101),Vector3.new(x,43.5,-20),gold,Enum.Material.Metal) end
 for _,z in ipairs({-70,30}) do p('Grand hall crown',Vector3.new(124,.8,1.1),Vector3.new(0,43.5,z),gold,Enum.Material.Metal) end
 local bullion=0;for _,part in ipairs(shell:GetChildren()) do if part.Name=="Bullion ingot" then bullion+=1;part.Transparency=bullion<=3 and 0 or 1;part.CanCollide=bullion<=3 end end
 return shell
end
return S
