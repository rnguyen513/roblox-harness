local A={}
local C=require(script.Parent.Config)
local Layout=require(script.Parent.Layout)
local colors=C.Colors
function A.Part(parent,name,size,cf,color,material)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color or colors.Dark;p.Material=material or Enum.Material.SmoothPlastic;p.Anchored=true;p.CanTouch=false;p.CastShadow=size.X*size.Y*size.Z>1;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
function A.Ball(parent,name,size,pos,color,material)
 local p=A.Part(parent,name,Vector3.new(size,size,size),CFrame.new(pos),color,material);p.Shape=Enum.PartType.Ball;return p
end
function A.Cylinder(parent,name,r,h,pos,color,material)
 local p=A.Part(parent,name,Vector3.new(h,r*2,r*2),CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2),color,material);p.Shape=Enum.PartType.Cylinder;return p
end
function A.Sign(part,text,color,face,size)
 local gui=Instance.new("SurfaceGui");gui.Name="Sign";gui.Face=face or Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=40;gui.Parent=part
 local t=Instance.new("TextLabel");t.Name="Text";t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold;t.Text=text;t.TextColor3=color or colors.Gold;t.TextScaled=true;t.Parent=gui
 if face==Enum.NormalId.Top then t.AnchorPoint=Vector2.new(.5,.5);t.Position=UDim2.fromScale(.5,.5);t.Size=UDim2.fromScale(part.Size.X/part.Size.Z,part.Size.Z/part.Size.X);t.Rotation=90 end
 local padding=Instance.new("UIPadding");padding.PaddingLeft=UDim.new(0.04,0);padding.PaddingRight=UDim.new(0.04,0);padding.PaddingTop=UDim.new(0.1,0);padding.PaddingBottom=UDim.new(0.1,0);padding.Parent=t
 return t
end
function A.Palm(parent,pos,scale)
 scale=scale or 1
 A.Cylinder(parent,"Travertine planter",2.6*scale,1.2*scale,pos+Vector3.new(0,.6*scale,0),colors.Cream,Enum.Material.Marble)
 A.Cylinder(parent,"Planter brass lip",2.68*scale,.12*scale,pos+Vector3.new(0,1.2*scale,0),colors.Gold,Enum.Material.Metal)
 A.Cylinder(parent,"Garden soil",2.35*scale,.1*scale,pos+Vector3.new(0,1.25*scale,0),Color3.fromRGB(53,43,35),Enum.Material.Ground)
 for i=1,8 do
  local trunk=A.Cylinder(parent,"Palm bark",(.46-i*.025)*scale,1.12*scale,pos+Vector3.new(math.sin(i*.13)*.4*scale,(1.1+i*1.04)*scale,0),Color3.fromRGB(107+i*3,83+i*2,61),Enum.Material.Wood)
 end
 for i=1,9 do
  local angle=i*math.pi*2/9
  for k=1,3 do
   local offset=Vector3.new(math.sin(angle)*(k*1.65),10.4+(k==1 and .5 or k==2 and .3 or -.7),math.cos(angle)*(k*1.65))*scale
   local leaf=A.Part(parent,"Sculpted palm leaf",Vector3.new(1.85*scale,.3*scale,3.8*scale),CFrame.new(pos+offset)*CFrame.Angles(0,angle,0)*CFrame.Angles(k*.2,0,0),i%2==0 and Color3.fromRGB(37,121,95) or Color3.fromRGB(62,154,112))
   local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=leaf
   leaf.CanCollide=false;leaf.CastShadow=false
  end
 end
end
function A.Fountain(parent,pos,large)
 local s=large or 1
 A.Cylinder(parent,"Fountain stone footing",6.8*s,.3,pos+Vector3.new(0,.15,0),colors.Dark,Enum.Material.Marble)
 A.Cylinder(parent,"Gold basin",7*s,0.7,pos+Vector3.new(0,0.6,0),colors.Gold,Enum.Material.Metal)
 A.Cylinder(parent,"Water",6.5*s,0.25,pos+Vector3.new(0,1,0),colors.Teal,Enum.Material.Neon)
 A.Cylinder(parent,"Pedestal",1.4*s,4*s,pos+Vector3.new(0,2*s,0),colors.Cream,Enum.Material.Marble)
 require(script.Parent.Sculpture).Peacock(A,parent,pos+Vector3.new(0,4.2*s,0),s*.9)
 local jet=A.Part(parent,"Water jets",Vector3.new(.2,.2,.2),CFrame.new(pos+Vector3.new(0,5*s,0)),colors.Teal);jet.Transparency=1;jet.CanCollide=false
 local e=Instance.new("ParticleEmitter");e.Color=ColorSequence.new(colors.Teal,Color3.new(1,1,1));e.Rate=24;e.Lifetime=NumberRange.new(1,1.5);e.Speed=NumberRange.new(7,11);e.SpreadAngle=Vector2.new(30,30);e.Acceleration=Vector3.new(0,-18,0);e.Size=NumberSequence.new(.18);e.LightEmission=.8;e.Parent=jet
end
function A.ApplyStyle(model,theme)
 local color=C.StyleColors[theme] or C.StyleColors[1]
 model:SetAttribute("HouseStyle",theme)
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("SurfaceAppearance") and part.Parent:IsA("MeshPart") and (part.Parent.Name:find("seat") or part.Parent.Name:find("back post")) then part.Color=Color3.new(1,1,1):Lerp(color,.22) end
  if part:IsA("BasePart") and (part.Material==Enum.Material.Fabric or part.Name=="Canopy" or part.Name=="Toe light") then
   local original=part:GetAttribute("OriginalStyleColor") or part.Color
   part:SetAttribute("OriginalStyleColor",original);part.Color=original:Lerp(color,.3)
  end
 end
end
function A.ApplyPlotStyle(plot,theme)
 local color=C.StyleColors[theme] or C.StyleColors[1];plot:SetAttribute("HouseStyle",theme)
 for _,part in ipairs(plot:GetChildren()) do
  if part:IsA("BasePart") and (part.Name=="Boundary" or part.Name=="ClaimPad") then part.Color=color end
 end
 for _,gui in ipairs(plot.OwnerSign:GetChildren()) do if gui:IsA("SurfaceGui") then gui.Text.TextColor3=color end end
 for _,part in ipairs(plot:GetDescendants()) do if part:IsA("BasePart") and part:GetAttribute("HouseAccent") then local original=part:GetAttribute("HouseBaseColor") or part.Color;part:SetAttribute("HouseBaseColor",original);part.Color=original:Lerp(color,.22) end end
 for _,model in ipairs(plot.Built:GetChildren()) do A.ApplyStyle(model,theme) end
end
function A.BuildItem(plot,item,prestige,theme)
 prestige=prestige or 0
 local model=Instance.new("Model");model.Name=item.id;model:SetAttribute("ItemIndex",item.index);model.Parent=plot.Built
 local origin=plot:GetAttribute("Origin");local base=origin+Layout.ItemPosition(item);local accent=colors[item.color]
 local function p(name,size,offset,color,mat) return A.Part(model,name,size,CFrame.new(base+offset),color,mat) end
 local function cyl(name,r,h,offset,color,mat) return A.Cylinder(model,name,r,h,base+offset,color,mat) end
 local function label(text,offset,size)
  local board=p("Nameplate",Vector3.new(size or 13,.65,.12),offset,colors.Dark);board.CanCollide=false;board.CanQuery=false;A.Sign(board,text,accent);A.Sign(board,text,accent,Enum.NormalId.Back);return board
 end
 if item.kind=="slots" then
  p("Island",Vector3.new(item.id=="diamond" and 12 or 17,.35,9),Vector3.new(0,.15,0),accent,Enum.Material.Marble)
  for _,j in ipairs(item.id=="diamond" and {-.5,.5} or {-1,0,1}) do
   local x=j*5
   p("Cabinet",Vector3.new(4,5,3),Vector3.new(x,2.8,0),colors.Dark,Enum.Material.Metal)
   p("Gold frame",Vector3.new(4.25,3.2,.25),Vector3.new(x,4,-1.6),colors.Gold,Enum.Material.Metal)
   local screen=p("AnimatedScreen",Vector3.new(3.8,2.7,.26),Vector3.new(x,4,-1.77),accent,Enum.Material.Neon)
   A.Sign(screen,"◆  ★  ◆",colors.Dark)
   p("Canopy",Vector3.new(4.4,.4,3.4),Vector3.new(x,5.55,0),accent,Enum.Material.Neon)
   local deck=p("Control panel",Vector3.new(4,.25,1.6),Vector3.new(x,2.2,-2),colors.Gold,Enum.Material.Metal)
   p("Button",Vector3.new(.7,.2,.7),Vector3.new(x+1,2.45,-2),colors.Pink,Enum.Material.Neon)
   cyl("Stool leg",.22,1.6,Vector3.new(x,1,-4),colors.Gold,Enum.Material.Metal)
   cyl("Velvet stool",1,0.4,Vector3.new(x,1.9,-4),accent,Enum.Material.Fabric)
  end
  label(item.name:upper(),Vector3.new(0,5.55,1.83),12)
 elseif item.kind=="cards" or item.kind=="craps" then
  p("Table pedestal",Vector3.new(7,2.4,3),Vector3.new(0,1.2,0),colors.Dark,Enum.Material.Metal)
  p("Gold rail",Vector3.new(13,.8,7),Vector3.new(0,2.8,0),colors.Gold,Enum.Material.Metal)
  local felt=p("Felt",Vector3.new(12,.2,6),Vector3.new(0,3.3,0),Color3.fromRGB(26,107,93),Enum.Material.Fabric)
  A.Sign(felt,item.kind=="craps" and "◆   PRISM   ◆" or "♠    ♥    ♣    ♦",Color3.fromRGB(235,224,179),Enum.NormalId.Top)
  for j=-1,1 do
   p("Playing card",Vector3.new(1,.06,1.5),Vector3.new(j*3,3.46,0),colors.Cream)
   for k=1,3 do cyl("Chips",.4,.12,Vector3.new(j*3+1,3.4+k*.12,1),accent) end
   cyl("Seat",1,.45,Vector3.new(j*4,1.8,-5),accent,Enum.Material.Fabric)
   cyl("Seat base",.3,1.5,Vector3.new(j*4,0.8,-5),colors.Gold,Enum.Material.Metal)
  end
  if item.kind=="craps" then for j=1,2 do local d=p("Dice",Vector3.new(.9,.9,.9),Vector3.new(j*2,3.9,-1.5),colors.Cream);A.Sign(d,"••",colors.Dark) end end
  label(item.name:upper(),Vector3.new(0,2.65,3.64),10)
 elseif item.kind=="roulette" then
  cyl("Roulette base",4,2.5,Vector3.new(-2,1.4,0),colors.Dark,Enum.Material.Metal)
  cyl("Wheel rim",4.5,.5,Vector3.new(-2,2.9,0),colors.Gold,Enum.Material.Metal)
  cyl("Wheel",4,.15,Vector3.new(-2,3.2,0),colors.Dark)
  for j=1,16 do
   local a=j*math.pi/8
   local wedge=p("Wheel sector",Vector3.new(.95,.15,1.7),Vector3.new(-2+math.sin(a)*2.8,3.33,math.cos(a)*2.8),j%2==0 and colors.Pink or colors.Cream)
   wedge.CFrame*=CFrame.Angles(0,a,0)
  end
  cyl("Spindle",.4,1,Vector3.new(-2,3.7,0),colors.Gold,Enum.Material.Metal)
  local grid=p("Layout",Vector3.new(5,.4,7),Vector3.new(5,3,0),Color3.fromRGB(23,118,100));A.Sign(grid,"1  2  3\n4  5  6\n7  8  9",colors.Cream,Enum.NormalId.Top)
  label(item.name:upper(),Vector3.new(3,2.5,3.6),8)
 elseif item.kind=="carpet" then
  p("Royal runner",Vector3.new(12,.06,66),Vector3.new(0,.06,-10),Color3.fromRGB(61,40,77),Enum.Material.Fabric)
  for _,x in ipairs({-6,6}) do p("Inlaid edging",Vector3.new(.12,.08,66),Vector3.new(x,.07,-10),colors.Gold,Enum.Material.Metal) end
  for z=-38,18,8 do local mosaic=p("Art deco mosaic",Vector3.new(2,.02,2),Vector3.new(0,.11,z),colors.Gold,Enum.Material.Metal);mosaic.CFrame*=CFrame.Angles(0,math.pi/4,0) end
 elseif item.kind=="bar" then
  p("Counter",Vector3.new(17,3,4),Vector3.new(0,1.5,0),colors.Cream,Enum.Material.Marble)
  p("Counter top",Vector3.new(18,.35,5),Vector3.new(0,3.2,0),colors.Dark,Enum.Material.Marble)
  p("Glow strip",Vector3.new(16,.3,.1),Vector3.new(0,2,-2.06),accent,Enum.Material.Neon)
  for j=-3,3 do cyl("Juice glass",.24,.7,Vector3.new(j*2,3.8,0),j%2==0 and colors.Pink or colors.Teal,Enum.Material.Glass) end
  for _,x in ipairs({-8,8}) do p("Canopy column",Vector3.new(.4,6,.4),Vector3.new(x,3,2),colors.Gold,Enum.Material.Metal) end
  p("Canopy",Vector3.new(18,.5,5),Vector3.new(0,6.2,0),accent);label("THE CITRUS BAR",Vector3.new(0,5.2,2),15)
 elseif item.kind=="lounge" or item.kind=="vip" or item.kind=="penthouse" then
  for _,x in ipairs({-6,6}) do
   p("Sofa",Vector3.new(4,1,10),Vector3.new(x,1,0),accent,Enum.Material.Fabric)
   p("Sofa back",Vector3.new(1,3,10),Vector3.new(x+(x>0 and 1.5 or -1.5),2,0),accent,Enum.Material.Fabric)
   for _,z in ipairs({-4.5,4.5}) do p("Armrest",Vector3.new(4,2,1),Vector3.new(x,1.5,z),accent) end
  end
  cyl("Coffee table pedestal",.45,1.3,Vector3.new(0,.65,0),colors.Gold,Enum.Material.Metal)
  cyl("Coffee table",2.4,.4,Vector3.new(0,1.5,0),colors.Gold,Enum.Material.Metal)
  A.Ball(model,"Orchid",1.3,base+Vector3.new(0,2.7,0),colors.Pink)
  label(item.name:upper(),Vector3.new(6,1.05,5.12),3.6)
 elseif item.kind=="columns" then
  for _,x in ipairs({-8,8}) do
   cyl("Gallery display plinth",1.8,.5,Vector3.new(x,.3,0),colors.Gold,Enum.Material.Metal)
   cyl("Sculpted marble column",.7,10,Vector3.new(x,5.3,0),colors.Cream,Enum.Material.Marble)
   cyl("Corinthian capital",1.3,.8,Vector3.new(x,10.7,0),colors.Gold,Enum.Material.Metal)
   A.Ball(model,"Architectural crystal",1.6,base+Vector3.new(x,12,0),colors.Teal,Enum.Material.Glass)
  end
  p("Exhibit support",Vector3.new(4,3,.45),Vector3.new(-16,1.5,0),colors.Gold,Enum.Material.Metal)
  local art=p("Architecture exhibit",Vector3.new(8,4,.4),Vector3.new(-16,5,0),colors.Dark);A.Sign(art,"THE PRISM COLLECTION\nCRAFTED TO LAST",colors.Gold,Enum.NormalId.Back)
 elseif item.kind=="fountain" then
  A.Fountain(model,base,0.8)
  for j=1,16 do local a=j*math.pi/8;local stone=p("Mosaic basin edging",Vector3.new(1,.18,.6),Vector3.new(math.sin(a)*6.3,.36,math.cos(a)*6.3),j%2==0 and colors.Gold or colors.Dark,Enum.Material.Marble);stone.CFrame*=CFrame.Angles(0,a,0) end
 elseif item.kind=="stage" then
  p("Stage",Vector3.new(23,1,12),Vector3.new(0,.5,0),colors.Dark,Enum.Material.Marble)
  p("Stage trim",Vector3.new(24,.25,.25),Vector3.new(0,1,-6),accent,Enum.Material.Neon)
  p("Backdrop",Vector3.new(24,10,1),Vector3.new(0,5,5),Color3.fromRGB(78,30,86),Enum.Material.Fabric)
  label("S T A R L I G H T",Vector3.new(0,7,4.3),21)
  p("Piano",Vector3.new(7,2,5),Vector3.new(-3,2.5,0),colors.Dark,Enum.Material.Marble)
  local lid=p("Piano lid",Vector3.new(7,.3,5),Vector3.new(-3,4.4,0),colors.Dark);lid.CFrame*=CFrame.Angles(0,0,-.2)
  for j=1,12 do p("Piano key",Vector3.new(.45,.15,1.2),Vector3.new(-6+j*.48,3.6,-2.5),j%3==0 and colors.Dark or colors.Cream) end
  for _,x in ipairs({-10,10}) do local beam=p("Light sculpture",Vector3.new(.4,10,.4),Vector3.new(x,5,2),colors.Teal,Enum.Material.Neon);beam.CanCollide=false end
 elseif item.kind=="chandelier" then
  for ring=1,3 do
   local radius=9-ring*1.5;local y=36-ring*2.4
   for j=1,24 do
    local angle=j*math.pi/12
    local segment=p("Chandelier halo",Vector3.new(1.7,.22,.3),Vector3.new(math.sin(angle)*radius,y,math.cos(angle)*radius),colors.Gold,Enum.Material.Metal);segment.CFrame*=CFrame.Angles(0,angle,0)
    local drop=p("Cut crystal drop",Vector3.new(.23,1.6,.23),Vector3.new(math.sin(angle)*radius,y-1,math.cos(angle)*radius),ring%2==0 and colors.Cream or colors.Gold,Enum.Material.Glass);drop.Transparency=.2
   end
  end
  for _,x in ipairs({-5,5}) do p("Suspension cable",Vector3.new(.06,10,.06),Vector3.new(x,37,0),colors.Gold,Enum.Material.Metal) end
  local glow=p("Chandelier glow",Vector3.new(.3,.3,.3),Vector3.new(0,29,0),colors.Gold,Enum.Material.Neon)
  local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,235,205);light.Brightness=.65;light.Range=38;light.Parent=glow
 elseif item.kind=="garden" then
  for _,x in ipairs({-7,7}) do for _,z in ipairs({-7,4}) do A.Palm(model,base+Vector3.new(x,0,z),.55) end end
  cyl("Conservatory pond",4,.35,Vector3.new(0,.25,0),colors.Gold,Enum.Material.Metal)
  cyl("Still water",3.7,.1,Vector3.new(0,.5,0),colors.Teal,Enum.Material.Glass)
  for j=1,12 do local a=j*math.pi/6;A.Ball(model,"Orchid bloom",.65,base+Vector3.new(math.sin(a)*4.3,1.1,math.cos(a)*4.3),j%2==0 and colors.Pink or colors.Cream) end
 elseif item.kind=="marquee" then
  for _,x in ipairs({-14,14}) do p("Entrance pillar",Vector3.new(1.3,15,1.3),Vector3.new(x,7.5,0),colors.Gold,Enum.Material.Metal) end
  local sign=p("Marquee",Vector3.new(34,5,1),Vector3.new(0,15,0),colors.Dark)
  A.Sign(sign,"P R I S M   P A L A C E",accent);A.Sign(sign,"P R I S M   P A L A C E",accent,Enum.NormalId.Back)
  for j=-8,8 do A.Ball(model,"Marquee bulb",.45,base+Vector3.new(j*2,12.7,-.6),colors.Gold,Enum.Material.Neon) end
 elseif item.kind=="crown" then
  base+=Vector3.new(0,44,0)
  -- The skyline crown has a tangible ceremony display in the upper gallery.
  cyl("Ceremony plinth",2.8,1.1,Vector3.new(0,19.55,8),colors.Dark,Enum.Material.Marble)
  cyl("Ceremony brass rim",2.9,.16,Vector3.new(0,20.2,8),colors.Gold,Enum.Material.Metal)
  cyl("Founder crown band",1.65,.45,Vector3.new(0,20.7,8),colors.Gold,Enum.Material.Metal)
  for j=1,6 do local a=j*math.pi/3;local pos=Vector3.new(math.sin(a)*1.5,21.25,8+math.cos(a)*1.5);p("Founder crown point",Vector3.new(.32,1.1,.32),pos,colors.Gold,Enum.Material.Metal);A.Ball(model,"Ceremony crystal",.48,base+pos+Vector3.new(0,.65,0),j%2==0 and colors.Teal or colors.Pink,Enum.Material.Glass) end
  label("CROWN CEREMONY",Vector3.new(0,19.6,10.82),5.4)
  cyl("Crown rooftop pedestal",7.5,5.75,Vector3.new(0,41.125,0),colors.Dark,Enum.Material.Marble)
  cyl("Crown ring",9,2,Vector3.new(0,45,0),colors.Gold,Enum.Material.Metal)
  for j=1,8 do local a=j*math.pi/4;local tip=p("Crown point",Vector3.new(2,7,2),Vector3.new(math.sin(a)*8,49,math.cos(a)*8),colors.Gold,Enum.Material.Metal);A.Ball(model,"Crown jewel",1.8,tip.Position+Vector3.new(0,3.8,0),j%2==0 and colors.Teal or colors.Pink,Enum.Material.Neon) end
  -- The rooftop crown is its own landmark; no detached star sign.
 end
 require(script.Parent.LuxuryDesign).Enhance(A,model,item,item.kind=="crown" and origin+Vector3.new(item.x,Layout.FloorAt(item),item.z) or origin+Layout.ItemPosition(item),prestige)
 require(script.Parent.ModernMachines).Enhance(A,model,item,base,prestige,C)
 if item.kind=="slots" or item.kind=="bar" or item.kind=="stage" or item.kind=="cards" or item.kind=="craps" then
  model:PivotTo(CFrame.new(base)*CFrame.Angles(0,math.pi,0)*CFrame.new(-base)*model:GetPivot())
 end
 require(script.Parent.ResortDetails).Attraction(model,item,origin,A,C)
 -- A real Seat aligns with the furnished chair; it is enabled only for an owned activity.
 local seatOffset
 if item.kind=="slots" then seatOffset=Vector3.new(item.id=="diamond" and -2.5 or 0,1.95,4)
 elseif item.kind=="cards" or item.kind=="craps" then seatOffset=Vector3.new(0,1.95,5)
 elseif item.kind=="bar" then seatOffset=Vector3.new(0,2.3,4)
 elseif item.kind=="lounge" or item.kind=="vip" or item.kind=="penthouse" then seatOffset=Vector3.new(6,1.5,0) end
 if seatOffset then
  local seat=Instance.new("Seat");seat.Name="ActivitySeat";seat.Size=Vector3.new(1.7,.2,1.6);seat.Anchored=true;seat.Transparency=1;seat.CanCollide=false;seat.Disabled=true
  local pos=origin+Layout.ItemPosition(item)+seatOffset
  seat.CFrame=CFrame.lookAt(pos,pos+((item.kind=="lounge" or item.kind=="vip" or item.kind=="penthouse") and Vector3.new(-1,0,0) or Vector3.new(0,0,-1)));seat.Parent=model
 end
 -- A reachable interaction point also gives decorative attractions a playable activity.
 local point=origin+Layout.Interaction(item)
 local interaction=A.Part(model,"Interaction",Vector3.new(1.3,.2,1.3),CFrame.new(point),colors[item.color],Enum.Material.Neon)
 interaction.CanCollide=false;interaction.CanQuery=false;interaction.Transparency=1
 local floor=Layout.FloorAt(item)
 -- Mastery is an inlaid floor medallion, not another sign at eye level.
 local plaque=A.Part(model,"MasteryPlaque",Vector3.new(2.8,.025,1.1),CFrame.new(point.X,origin.Y+floor+.065,point.Z),colors.Dark,Enum.Material.Metal);plaque.CanCollide=false;plaque.CanQuery=false
 A.Sign(plaque,"☆☆☆",colors.Gold,Enum.NormalId.Top)
 local prompt=Instance.new("ProximityPrompt");prompt.Name="PlayPrompt";prompt.ActionText="Play "..require(script.Parent.Activities).Definitions[item.id].title;prompt.ObjectText=item.name;prompt.HoldDuration=0;prompt.MaxActivationDistance=9;prompt.RequiresLineOfSight=false;prompt.KeyboardKeyCode=Enum.KeyCode.E;prompt.Parent=interaction
 A.ApplyStyle(model,theme or 1)
 Layout.Rotate(plot,model)
 return model
end
return A
