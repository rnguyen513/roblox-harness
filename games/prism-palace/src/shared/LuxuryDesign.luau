local C=require(script.Parent.Config)
local L={}
local metal=Enum.Material.Metal
local function ui(parent,class,props)
 local obj=Instance.new(class);for k,v in pairs(props) do obj[k]=v end;obj.Parent=parent;return obj
end
function L.Enhance(A,model,item,base,prestige)
 local c=C.Colors;local tier=C.Luxury(prestige);local accent=c[item.color]
 if prestige>=3 then local hue=select(1,accent:ToHSV());accent=Color3.fromHSV((hue+(prestige-3)*.085)%1,.58,1) end
 local trim=({Color3.fromRGB(199,157,82),Color3.fromRGB(255,204,108),Color3.fromRGB(198,228,245),Color3.fromRGB(255,223,141)})[tier]
 local shell=({Color3.fromRGB(27,34,49),Color3.fromRGB(31,28,35),Color3.fromRGB(214,222,228),Color3.fromRGB(40,23,70)})[tier]
 local upholstery=tier==3 and Color3.fromRGB(61,112,138) or tier==4 and Color3.fromRGB(114,46,145) or accent:Lerp(c.Dark,.42)
 model:SetAttribute("GemHue",prestige>=3 and (prestige-3)*.085%1 or 0);model:SetAttribute("LuxuryTier",tier);model:SetAttribute("Prestige",prestige);model:SetAttribute("Finish",C.LuxuryNames[tier])
 local function p(name,size,offset,color,material)
  return A.Part(model,name,size,CFrame.new(base+offset),color or trim,material or metal)
 end
 local function cyl(name,r,h,offset,color,material) return A.Cylinder(model,name,r,h,base+offset,color or trim,material or metal) end
 local function ball(name,size,offset,color,material) return A.Ball(model,name,size,base+offset,color or trim,material or metal) end
 for _,part in ipairs(model:GetDescendants()) do
  if part:IsA("BasePart") then
   if part.Material==metal then part.Color=trim;part.Reflectance=.12 end
   if part.Name=="Cabinet" or part.Name=="Table pedestal" or part.Name=="Roulette base" then part.Color=shell end
   if part.Material==Enum.Material.Fabric then part.Color=prestige>3 and accent:Lerp(c.Dark,.65) or upholstery end
   if prestige>3 and part.Material==Enum.Material.Neon then part.Color=accent end
   if part.Name=="AnimatedScreen" then
    part.Material=Enum.Material.SmoothPlastic;part.Color=Color3.fromRGB(9,15,30)
    local gui=part:FindFirstChild("Sign");if gui then gui:Destroy() end
    gui=ui(part,"SurfaceGui",{Name="ArcadeDisplay",Face=Enum.NormalId.Front,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(420,280),LightInfluence=0,Brightness=1.3})
    local bg=ui(gui,"Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(10,17,34),BorderSizePixel=0})
    ui(bg,"UIGradient",{Color=ColorSequence.new(Color3.fromRGB(15,53,63),Color3.fromRGB(20,18,47)),Rotation=75})
    ui(bg,"TextLabel",{Name="Heading",Text=item.name:upper(),Font=Enum.Font.GothamBold,TextSize=22,TextColor3=trim,BackgroundTransparency=1,Size=UDim2.fromScale(1,.19)})
    local art=ui(bg,"Frame",{Name="AttractMode",Size=UDim2.fromScale(.88,.52),Position=UDim2.fromScale(.06,.23),BackgroundColor3=Color3.fromRGB(8,19,28),BorderSizePixel=0})
    ui(art,"UICorner",{CornerRadius=UDim.new(0,14)})
    if item.id=="velvet" then
     for j=1,4 do
      local tile=ui(art,"Frame",{Name="MemoryTile",Size=UDim2.fromScale(.19,.67),Position=UDim2.fromScale(.045+(j-1)*.24,.16),BackgroundColor3=({c.Teal,c.Pink,c.Gold,c.Violet})[j],BorderSizePixel=0});tile:SetAttribute("MotionKind","Memory");tile:SetAttribute("TileIndex",j)
      ui(tile,"UICorner",{CornerRadius=UDim.new(0,10)})
      ui(tile,"TextLabel",{Text=tostring(j),TextSize=37,Font=Enum.Font.GothamBold,TextColor3=c.Dark,Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
     end
    elseif item.id=="diamond" then
     local track=ui(art,"Frame",{Name="InstrumentTrack",Size=UDim2.fromScale(.84,.17),Position=UDim2.fromScale(.08,.44),BackgroundColor3=Color3.fromRGB(70,78,99),BorderSizePixel=0})
     ui(track,"Frame",{Size=UDim2.fromScale(.15,1),Position=UDim2.fromScale(.58,0),BackgroundColor3=c.Teal,BorderSizePixel=0})
     local cursor=ui(track,"Frame",{Name="InstrumentCursor",Size=UDim2.fromScale(.025,2.2),Position=UDim2.fromScale(.35,-.6),BackgroundColor3=c.Cream,BorderSizePixel=0});cursor:SetAttribute("MotionKind","Precision")
     ui(art,"TextLabel",{Text="PRECISION INSTRUMENT",TextSize=16,Font=Enum.Font.GothamBold,TextColor3=trim,Size=UDim2.fromScale(1,.22),BackgroundTransparency=1})
    else
     for j=1,3 do
      local segment=ui(art,"Frame",{Name="CircuitLight",Size=j==2 and UDim2.fromScale(.4,.11) or UDim2.fromScale(.045,.4),Position=j==1 and UDim2.fromScale(.28,.12) or j==2 and UDim2.fromScale(.28,.45) or UDim2.fromScale(.64,.45),BackgroundColor3=c.Teal,BorderSizePixel=0});segment:SetAttribute("MotionKind","Circuit");segment:SetAttribute("TileIndex",j)
     end
     for _,point in ipairs({Vector2.new(.28,.12),Vector2.new(.64,.82)}) do local node=ui(art,"Frame",{Size=UDim2.fromOffset(18,18),Position=UDim2.fromScale(point.X,point.Y),AnchorPoint=Vector2.new(.15,.5),BackgroundColor3=trim,BorderSizePixel=0});ui(node,"UICorner",{CornerRadius=UDim.new(1,0)}) end
    end
    ui(bg,"TextLabel",{Text="FREE SKILL PLAY  /  "..(item.id=="velvet" and "MEMORY" or item.id=="diamond" and "TIMING" or "CIRCUITS"),TextSize=17,Font=Enum.Font.GothamBold,TextColor3=accent,Size=UDim2.fromScale(1,.2),Position=UDim2.fromScale(0,.8),BackgroundTransparency=1})
   end
  end
 end
 if item.kind=="slots" then
  for _,j in ipairs(item.id=="diamond" and {-.5,.5} or {-1,0,1}) do
   local x=j*5
   for _,side in ipairs({-1,1}) do
    p("Brushed edge",Vector3.new(.15,4.8,.15),Vector3.new(x+side*1.94,3.05,-1.59))
    p("Side fluting",Vector3.new(.08,4.1,2.6),Vector3.new(x+side*2.02,2.9,0),trim)
    for k=1,4 do p("Cabinet ventilation",Vector3.new(.03,.06,1.3),Vector3.new(x+side*2.07,.8+k*.17,.3),c.Dark) end
   end
   local bevel=p("Angled instrument deck",Vector3.new(3.8,.18,1.6),Vector3.new(x,2.42,-1.87),shell);bevel.CFrame*=CFrame.Angles(math.rad(13),0,0)
   local slot=p("Card reader",Vector3.new(.85,.2,.18),Vector3.new(x-.9,2.59,-2.29),c.Dark)
   p("Reader indicator",Vector3.new(.55,.04,.07),Vector3.new(x-.9,2.71,-2.29),accent,Enum.Material.Neon)
   cyl("Button surround",.43,.14,Vector3.new(x+.87,2.66,-2.12))
   cyl("Play control",.31,.17,Vector3.new(x+.87,2.73,-2.12),accent,Enum.Material.Neon)
   local crest=p("Sculpted marquee",Vector3.new(3.7,.8,.5),Vector3.new(x,6.04,0),shell)
   A.Sign(crest,"P R I S M",trim)
   for _,sx in ipairs({-1.7,1.7}) do ball("Cabinet finial",.36,Vector3.new(x+sx,6.5,0)) end
   cyl("Stool foot ring",.8,.12,Vector3.new(x,.65,-4))
   p("Seat back stem",Vector3.new(.16,1.1,.16),Vector3.new(x,2.4,-4.7))
   local back=p("Quilted backrest",Vector3.new(1.6,1.1,.35),Vector3.new(x,2.92,-4.7),upholstery,Enum.Material.Fabric)
   for _,dx in ipairs({-.45,.45}) do ball("Upholstery button",.12,Vector3.new(x+dx,2.95,-4.49)) end
   p("Toe light",Vector3.new(3.4,.09,.1),Vector3.new(x,.42,-1.56),accent,Enum.Material.Neon)
   if tier>=2 then
    for _,side in ipairs({-1,1}) do
     local fin=p("Gilded wing",Vector3.new(.55,1.3,.25),Vector3.new(x+side*1.8,6.15,0));fin.CFrame*=CFrame.Angles(0,0,side*-.35)
    end
   end
   if tier>=3 then local jewel=ball("Cut crystal crest",.67,Vector3.new(x,6.75,0),accent,Enum.Material.Glass);jewel.Reflectance=.25 end
   if tier>=4 then
    for k=-1,1 do local gem=p("Royal prism",Vector3.new(.22,.6,.22),Vector3.new(x+k*.7,6.9+(.25-math.abs(k)*.25),0),accent,Enum.Material.Neon);gem.CFrame*=CFrame.Angles(0,0,.65) end
   end
  end
 elseif item.kind=="cards" or item.kind=="craps" then
  for _,x in ipairs({-5.8,5.8}) do
   cyl("Rounded table rail",3.5,.65,Vector3.new(x,2.8,0))
   cyl("Rounded felt",3.05,.15,Vector3.new(x,3.23,0),Color3.fromRGB(24,87,76),Enum.Material.Fabric)
  end
  local field=model:FindFirstChild("Felt");if field then
   field.Color=Color3.fromRGB(24,87,76)
   for _,child in ipairs(field:GetChildren()) do child:Destroy() end
   local g=ui(field,"SurfaceGui",{Name="TableLayout",Face=Enum.NormalId.Top,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(800,400),LightInfluence=.4})
   ui(g,"TextLabel",{Text=item.id=="blackjack" and "P E R F E C T   2 1" or item.id=="baccarat" and "N I N E   G A L L E R Y" or item.kind=="craps" and "D I C E   D A S H" or "C A R D   C L U B",TextColor3=trim,TextSize=27,Font=Enum.Font.GothamBold,BackgroundTransparency=1,Size=UDim2.fromScale(1,.23),Position=UDim2.fromScale(0,.05)})
   for k=1,5 do
    local spot=ui(g,"Frame",{Size=UDim2.fromScale(.12,.4),Position=UDim2.fromScale(.04+(k-1)*.195,.42),BackgroundTransparency=1})
    ui(spot,"UICorner",{CornerRadius=UDim.new(.4,0)});ui(spot,"UIStroke",{Color=trim,Thickness=2,Transparency=.3})
    ui(spot,"TextLabel",{Text=({"♠","♥","♣","♦","♠"})[k],TextColor3=trim,TextSize=31,Font=Enum.Font.GothamBold,BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
   end
  end
  for _,card in ipairs(model:GetChildren()) do
   if card.Name=="Playing card" then
    card.Size=Vector3.new(.9,.065,1.4);card.CFrame*=CFrame.Angles(0,.15,0)
    A.Sign(card,"A\n♠",Color3.fromRGB(33,42,60),Enum.NormalId.Top)
   end
  end
  for j=-1,1 do
   local x=j*4
   p("Chair back",Vector3.new(1.8,1.45,.4),Vector3.new(x,2.65,-5.7),upholstery,Enum.Material.Fabric)
   for _,sx in ipairs({-.82,.82}) do p("Chair frame",Vector3.new(.12,2.1,.12),Vector3.new(x+sx,1.95,-5.65)) end
   for k=1,6 do cyl("Ivory chip edge",.42,.045,Vector3.new(x*.75+1,3.48+k*.12,1),k%2==0 and c.Cream or accent) end
  end
  p("Dealer shoe",Vector3.new(1.3,.65,1.8),Vector3.new(3.9,3.65,1.4),shell)
  p("Chip tray",Vector3.new(3.5,.2,.8),Vector3.new(-2.8,3.45,2.2),shell)
  for k=1,8 do cyl("Dealer reserve chips",.19,.13,Vector3.new(-4.15+k*.33,3.65,2.2),k%2==0 and c.Cream or accent) end
 elseif item.kind=="roulette" then
  cyl("Outer polished bowl",4.65,.16,Vector3.new(-2,3.15,0))
  cyl("Inner wheel",3.8,.12,Vector3.new(-2,3.28,0),Color3.fromRGB(45,24,35))
  for j=1,24 do
   local a=j*math.pi/12
   local sector=p("Number pocket",Vector3.new(.64,.07,.83),Vector3.new(-2+math.sin(a)*3.14,3.42,math.cos(a)*3.14),j%2==0 and Color3.fromRGB(160,39,68) or c.Dark)
   sector.CFrame*=CFrame.Angles(0,a,0);A.Sign(sector,tostring(j),c.Cream,Enum.NormalId.Top)
   local spoke=p("Wheel separator",Vector3.new(.035,.08,.9),Vector3.new(-2+math.sin(a+.13)*3.15,3.44,math.cos(a+.13)*3.15));spoke.CFrame*=CFrame.Angles(0,a+.13,0)
  end
  cyl("Central dome",1.3,.35,Vector3.new(-2,3.5,0))
  p("Spindle cross",Vector3.new(3,.16,.2),Vector3.new(-2,4.16,0))
  p("Spindle cross",Vector3.new(.2,.16,3),Vector3.new(-2,4.16,0))
  ball("Ivory ball",.3,Vector3.new(-2,3.63,3.6),c.Cream,Enum.Material.SmoothPlastic)
  for _,x in ipairs({3,7}) do p("Layout leg",Vector3.new(.35,2.7,.35),Vector3.new(x,1.4,2)) end
 elseif item.kind=="bar" then
  for j=-3,3 do
   local x=j*2
   cyl("Bar stool base",.7,.18,Vector3.new(x,.3,-4))
   cyl("Bar stool stem",.14,1.8,Vector3.new(x,1.2,-4))
   cyl("Bar stool cushion",.72,.25,Vector3.new(x,2.18,-4),upholstery,Enum.Material.Fabric)
   p("Counter fluting",Vector3.new(.09,2.5,.1),Vector3.new(x,1.55,-2.09))
   local garnish=ball("Citrus garnish",.25,Vector3.new(x,4.18,0),Color3.fromRGB(242,179,66),Enum.Material.SmoothPlastic)
  end
  p("Backbar shelf",Vector3.new(16,.16,1),Vector3.new(0,4.1,1.65))
  for j=-5,5 do
   cyl("Juice carafe",.2,.85,Vector3.new(j*1.2,4.6,1.65),j%2==0 and Color3.fromRGB(243,166,75) or Color3.fromRGB(212,87,135),Enum.Material.Glass)
   cyl("Carafe stopper",.12,.22,Vector3.new(j*1.2,5.13,1.65))
  end
 elseif item.kind=="lounge" or item.kind=="vip" or item.kind=="penthouse" then
  local lift=0
  for _,x in ipairs({-6,6}) do for _,z in ipairs({-3,0,3}) do
   local pillow=p("Velvet cushion",Vector3.new(1,1.1,1.4),Vector3.new(x+(x>0 and .65 or -.65),lift+2,z),trim,Enum.Material.Fabric);pillow.CFrame*=CFrame.Angles(0,0,x>0 and -.2 or .2)
  end end
  cyl("Porcelain vase",.45,.8,Vector3.new(0,lift+2,0),c.Cream,Enum.Material.Marble)
  for j=1,5 do local a=j*1.25;ball("Orchid petal",.43,Vector3.new(math.cos(a)*.45,lift+2.8,math.sin(a)*.45),accent,Enum.Material.SmoothPlastic) end
 elseif item.kind=="stage" then
  for k=-10,10 do p("Velvet curtain fold",Vector3.new(.45,9,.6),Vector3.new(k,5,4.5),upholstery,Enum.Material.Fabric) end
  for _,x in ipairs({-5,-1}) do p("Piano leg",Vector3.new(.4,2,.4),Vector3.new(x,1.5,1),shell) end
  p("Piano bench",Vector3.new(3,.4,1.2),Vector3.new(-3,1.9,-3.8),upholstery,Enum.Material.Fabric)
  cyl("Microphone stand",.09,3.2,Vector3.new(5,2.5,-1))
  ball("Microphone",.34,Vector3.new(5,4.2,-1),shell)
 end
 -- Prestige changes the materials above and adds permanent, visible craftsmanship.
 if tier>=2 and (item.kind=="cards" or item.kind=="craps" or item.kind=="roulette") then
  for _,x in ipairs({-6,6}) do
   for z=-2,2,1 do p("Gilded pedestal filigree",Vector3.new(.09,2,.12),Vector3.new(x,.95,z)) end
  end
 end
 if tier>=3 and (item.kind=="cards" or item.kind=="craps" or item.kind=="roulette") then
  for _,x in ipairs({-7.8,7.8}) do local gem=ball("Platinum table jewel",.55,Vector3.new(x,2.85,0),accent,Enum.Material.Glass);gem.Reflectance=.3 end
 end
 if tier>=4 and (item.kind=="cards" or item.kind=="craps" or item.kind=="roulette") then
  for _,x in ipairs({-7,7}) do for _,z in ipairs({-2,2}) do local gem=p("Royal table crystal",Vector3.new(.25,.55,.25),Vector3.new(x,3.2,z),accent,Enum.Material.Neon);gem.CFrame*=CFrame.Angles(0,0,.6) end end
 end
 -- The finish is shown in the collection UI; detached era plaques obscured displays.

end
return L
