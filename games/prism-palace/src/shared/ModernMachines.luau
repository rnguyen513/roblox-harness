-- Contemporary finishing layered over each attraction's existing craftsmanship.
local M={}
local Assets=require(script.Parent.Assets)
function M.Enhance(A,model,item,base,prestige,C)
 local c=C.Colors;local tier=C.Luxury(prestige or 0)
 local metal=({Color3.fromRGB(201,173,112),Color3.fromRGB(238,192,85),Color3.fromRGB(190,218,236),Color3.fromRGB(247,225,172)})[tier]
 local dark=Color3.fromRGB(17,24,37);local accent=c[item.color]
 local function p(name,size,offset,color,mat)
  local part=A.Part(model,name,size,CFrame.new(base+offset),color or metal,mat or Enum.Material.Metal);part.CanCollide=false;return part
 end
 local function cyl(name,r,h,offset,color,mat)
  local part=A.Cylinder(model,name,r,h,base+offset,color or metal,mat or Enum.Material.Metal);part.CanCollide=false;return part
 end
 if item.kind=='slots' then
  local positions=item.id=='diamond' and {-.5,.5} or {-1,0,1}
  for _,j in ipairs(positions) do
   local x=j*5
   -- Rounded full-height edging, an inset touch deck, and a grounded light plinth.
   for _,dx in ipairs({-1.92,1.92}) do
    cyl('Rounded cabinet edge',.14,4.8,Vector3.new(x+dx,2.85,-1.64),metal)
    p('Cabinet edge light',Vector3.new(.07,3.8,.06),Vector3.new(x+dx,3.3,-1.82),accent,Enum.Material.Neon)
   end
   local deck=p('Inset touch deck',Vector3.new(2.2,.06,.95),Vector3.new(x-.45,2.36,-2.02),dark)
   A.Sign(deck,'PLAY  /  '..(item.id=='velvet' and 'MEMORY' or item.id=='diamond' and 'PRECISION' or 'CIRCUITS'),accent,Enum.NormalId.Top)
   for k=-1,1 do
    local button=cyl('Tactile illuminated key',.15,.05,Vector3.new(x+k*.47,2.43,-2.15),k==0 and c.Gold or accent,Enum.Material.Neon)
   end
   p('Cabinet toe shadow',Vector3.new(4.1,.22,3.4),Vector3.new(x,.44,0),dark)
   p('Cabinet toe glow',Vector3.new(3.75,.09,.1),Vector3.new(x,.47,-1.76),accent,Enum.Material.Neon)
   for k=1,3 do p('Cabinet vent',Vector3.new(.04,.075,1.5),Vector3.new(x+2.03,.9+k*.2,.2),dark) end
   cyl('Stool foot ring',.7,.1,Vector3.new(x,.67,-4),metal)
  end
 elseif item.kind=='cards' or item.kind=='craps' then
  -- Small hardware at hand height gives the table a believable service edge.
  p('Dealer service tray',Vector3.new(4,.14,1),Vector3.new(0,3.49,2),dark)
  for i=-2,2 do
   p('Dealer chip channel',Vector3.new(.12,.16,.9),Vector3.new(i*.7,3.58,2),metal)
   for k=1,3 do cyl('Sorted house token',.22,.08,Vector3.new(i*.7+.25,3.63+k*.085,2),i%2==0 and accent or c.Cream,Enum.Material.SmoothPlastic) end
  end
  for _,x in ipairs({-5,5}) do
   cyl('Inset cup rim',.4,.06,Vector3.new(x,3.28,-2.5),metal)
   cyl('Inset cup well',.32,.065,Vector3.new(x,3.29,-2.5),dark)
  end
  p('Table underglow',Vector3.new(10,.075,.12),Vector3.new(0,2.12,-3.52),accent,Enum.Material.Neon)
 elseif item.kind=='roulette' then
  for i=1,12 do local a=i*math.pi/6
   local part=p('Atelier pedestal flute',Vector3.new(.08,1.8,.1),Vector3.new(-2+math.sin(a)*3.8,1.3,math.cos(a)*3.8),metal);part.CFrame*=CFrame.Angles(0,a,0)
  end
  cyl('Atelier illuminated footing',3.85,.08,Vector3.new(-2,.22,0),accent,Enum.Material.Neon)
 elseif item.kind=='bar' then
  p('Backbar illuminated shelf',Vector3.new(16,.08,.2),Vector3.new(0,4.25,1.08),accent,Enum.Material.Neon)
  for _,x in ipairs({-6,0,6}) do
   cyl('Pendant canopy',.55,.18,Vector3.new(x,6.25,-1.6),metal)
   cyl('Pendant stem',.06,1.05,Vector3.new(x,5.69,-1.6),metal)
   local globe=A.Ball(model,'Mocktail pendant',.6,base+Vector3.new(x,5.15,-1.6),c.Gold,Enum.Material.Neon);globe.CanCollide=false
  end
 elseif item.kind=='lounge' or item.kind=='vip' or item.kind=='penthouse' then
  local chair=Assets.Place('LoungeChair',model,CFrame.new(base+Vector3.new(6,0,0))*CFrame.Angles(0,math.pi/2,0))
  if chair then
   for _,old in ipairs(model:GetChildren()) do
    if old:IsA('BasePart') and old.Position.X>base.X and (old.Name=='Sofa' or old.Name=='Sofa back' or old.Name=='Armrest' or old.Name=='Velvet cushion') then old:Destroy() end
   end
   chair:SetAttribute('LuxuryTier',tier)
   for _,mesh in ipairs(chair:GetDescendants()) do if mesh:IsA('MeshPart') and mesh.Name:find('legs') then mesh.Color=metal;local appearance=mesh:FindFirstChildOfClass('SurfaceAppearance');if appearance then appearance.Color=Color3.new(1,1,1):Lerp(metal,.25) end end end
  end
  Assets.Place('Monstera',model,CFrame.new(base+Vector3.new(-7,0,-6)))
  for _,x in ipairs(chair and {-6} or {-6,6}) do
   p('Lounge plinth',Vector3.new(4.1,.5,10),Vector3.new(x,.25,0),dark)
   p('Lounge accent piping',Vector3.new(.07,1.9,9),Vector3.new(x+(x>0 and 1 or -1),2.1,0),metal)
  end
  for i=1,3 do
   p('Design journal',Vector3.new(1.5,.08,2),Vector3.new(.7,1.78+i*.09,-.7),i%2==0 and c.Cream or accent,Enum.Material.SmoothPlastic)
  end
 elseif item.kind=='stage' then
  p('Piano lacquer accent',Vector3.new(6.8,.08,.08),Vector3.new(-3,3.73,-2.54),metal)
  for _,x in ipairs({-8,8}) do
   p('Stage monitor',Vector3.new(2,1.4,1.5),Vector3.new(x,1.45,-4.5),dark)
   for i=1,4 do p('Speaker grille',Vector3.new(1.7,.045,.04),Vector3.new(x,1.05+i*.2,-5.27),metal) end
  end
 end
 model:SetAttribute('ModernFinish',true)
end
return M
