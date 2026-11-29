-- Small, brightly lit 3D illustrations render locally; no external image loading.
local R=require(game.ReplicatedStorage.EpicBossBattle.ServiceRifle)
local I={}
function I.Icon(parent,kind,size)
 local viewport=Instance.new("ViewportFrame");viewport.Name="Illustration";viewport.Size=UDim2.fromOffset(size,size);viewport.Position=UDim2.new(0,5,.5,-size/2);viewport.BackgroundTransparency=1;viewport.Active=false;viewport.ZIndex=parent.ZIndex+1;viewport.Ambient=Color3.fromRGB(195,209,234);viewport.LightColor=Color3.fromRGB(255,245,215);viewport.LightDirection=Vector3.new(-1,-2,-1);viewport.Parent=parent
 local world=Instance.new("WorldModel");world.Parent=viewport
 local model=Instance.new("Model");model.Parent=world
 local gold=Color3.fromRGB(255,192,53);local steel=Color3.fromRGB(103,151,200);local dark=Color3.fromRGB(30,43,81);local cyan=Color3.fromRGB(82,237,255)
 local function part(name,size,pos,color,rotation)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(pos)*(rotation or CFrame.new());p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.Parent=model;return p
 end
 if kind=="units" then
  for _,x in ipairs({-1.3,1.3}) do
   part("Armor",Vector3.new(1.8,2,1.3),Vector3.new(x,0,0),steel);part("Helmet",Vector3.new(1.4,1.2,1.2),Vector3.new(x,1.7,0),gold);part("Visor",Vector3.new(1.1,.3,.2),Vector3.new(x,1.7,-.7),cyan)
  end
 elseif kind=="shop" then
  for i=1,3 do part("Credit",Vector3.new(3.5,.45,2.2),Vector3.new((i%2)*.5,i*.6,0),gold) end
 elseif kind=="daily" then
  part("Gift",Vector3.new(3.5,3,3),Vector3.zero,steel);part("Lid",Vector3.new(3.9,.6,3.4),Vector3.new(0,1.7,0),gold)
  part("Ribbon",Vector3.new(.6,3.2,3.2),Vector3.zero,cyan)
 elseif kind=="medal" or kind=="prestige" or kind=="ranks" then
  local color=kind=="prestige" and Color3.fromRGB(185,110,255) or gold
  part("Medallion",Vector3.new(2.8,2.8,.7),Vector3.zero,color,CFrame.Angles(0,0,math.pi/4))
  part("Inset",Vector3.new(1.4,1.4,.85),Vector3.zero,cyan,CFrame.Angles(0,0,math.pi/4))
  for _,x in ipairs({-1,1}) do part("Wing",Vector3.new(1,2.4,.5),Vector3.new(x*1.7,-.4,.3),gold,CFrame.Angles(0,0,-x*.3)) end
  if kind=="ranks" then for i=1,3 do part("Podium",Vector3.new(1.2,i*.55,1.5),Vector3.new((i-2)*1.3,-2.1,0),steel) end end
 elseif kind=="rifle" or kind=="rocket" or kind=="weapon_ion" then
  model:Destroy();model=R.Display(world,kind=="weapon_ion" and "ion" or kind)
  for _,p in ipairs(model:GetChildren()) do p.Material=Enum.Material.SmoothPlastic;if p.Color.R<.3 then p.Color=dark elseif p.Color.G<.6 then p.Color=steel end end
 elseif kind=="home" or kind=="factory" then
  part("Factory",Vector3.new(4,2.5,3),Vector3.new(0,0,0),steel)
  part("Roof",Vector3.new(4.7,.65,3.6),Vector3.new(0,1.5,0),gold)
  part("Door",Vector3.new(1.3,1.8,.2),Vector3.new(0,-.3,-1.6),cyan)
  for _,x in ipairs({-1.3,1.3}) do part("Window",Vector3.new(.6,.7,.2),Vector3.new(x,.5,-1.6),cyan) end
  if kind=="factory" then for _,x in ipairs({-1,1}) do part("Stack",Vector3.new(.75,2.7,.75),Vector3.new(x,2.6,.7),dark);part("StackRim",Vector3.new(1,.4,1),Vector3.new(x,4,.7),gold) end end
 elseif kind=="turret" then
  part("Base",Vector3.new(4,.7,3),Vector3.new(0,-1,0),dark)
  part("Turret",Vector3.new(3,1.5,2.5),Vector3.new(0,.3,0),steel)
  for _,x in ipairs({-.9,.9}) do part("Barrel",Vector3.new(.65,.65,3),Vector3.new(x,.5,-2),gold) end
 elseif kind=="missiles" then
  for _,x in ipairs({-1,1}) do
   part("Rocket",Vector3.new(.8,3.6,.8),Vector3.new(x,0,0),steel,CFrame.Angles(-.25,0,0))
   part("Nose",Vector3.new(.85,.8,.85),Vector3.new(x,2,-.5),gold)
   part("Fins",Vector3.new(1.7,.7,.4),Vector3.new(x,-1.6,.4),dark)
  end
 elseif kind=="ion" then
  part("Base",Vector3.new(3.6,.6,3),Vector3.new(0,-1,0),dark)
  part("Reactor",Vector3.new(2.8,1.7,2),Vector3.new(0,.2,0),steel)
  for _,x in ipairs({-1,1}) do part("Rail",Vector3.new(.6,.8,4),Vector3.new(x,1,-1.4),cyan) end
  local orb=part("Charge",Vector3.one*1.3,Vector3.new(0,1,-2.9),Color3.fromRGB(235,142,255));orb.Shape=Enum.PartType.Ball
 elseif kind=="nuke" then
  model:Destroy();model=require(game.ReplicatedStorage.EpicBossBattle.SupportWorld).Bomber(world)
  for _,p in ipairs(model:GetChildren()) do p.Material=Enum.Material.SmoothPlastic;if p.Name=="SweptWing" then p.Color=gold end end
 elseif kind=="air" then
  part("Body",Vector3.new(.9,.8,5),Vector3.new(0,0,0),steel)
  part("Wings",Vector3.new(6.2,.3,1.5),Vector3.new(0,.3,-.5),gold)
  part("Tail",Vector3.new(2.5,.25,.8),Vector3.new(0,.3,2),gold)
  part("Fin",Vector3.new(.25,1.2,.8),Vector3.new(0,.8,2),dark)
  for _,x in ipairs({-2,-1,1,2}) do part("Engine",Vector3.new(.5,.5,1.5),Vector3.new(x,0,-.8),dark) end
 end
 local center,extent=model:GetBoundingBox();local radius=math.max(extent.X,extent.Y,extent.Z)
 local camera=Instance.new("Camera");camera.FieldOfView=35;camera.CFrame=CFrame.lookAt(center.Position+Vector3.new(1,.65,-1.15).Unit*radius*1.8,center.Position);camera.Parent=viewport;viewport.CurrentCamera=camera
 return viewport
end
function I.Attach(hud)
 local function button(b,kind,size)
  I.Icon(b,kind,size)
  local label=Instance.new("TextLabel");label.Name="Caption";label.Size=UDim2.new(1,-size-11,1,0);label.Position=UDim2.fromOffset(size+7,0);label.BackgroundTransparency=1;label.ZIndex=b.ZIndex+1;label.TextWrapped=true;label.Parent=b
  local function update() label.Text=b.Text;label.TextSize=b.TextSize;label.TextColor3=b.TextColor3;label.Font=b.Font end
  b.TextTransparency=1;update()
  for _,property in ipairs({"Text","TextSize","TextColor3","Font"}) do b:GetPropertyChangedSignal(property):Connect(update) end
 end
 for name,kind in pairs({Home="home",Armory="rocket",Production="factory",Rifle="rifle"}) do button(hud.layout.Dock[name],kind,29) end
 for _,id in ipairs({"turret","missiles","ion","air","nuke"}) do button(hud.layout.FireSupport[id],id,38);hud.layout.FireSupport[id].TextSize=10 end
end
return I
