local M={}
local A=require(script.Parent.Architecture)
local L=require(script.Parent.Layout)
local C=require(script.Parent.Config)
local D=require(script.Parent.Development)
local c=C.Colors
local function folder(parent,name) local f=Instance.new('Folder');f.Name=name;f.Parent=parent;return f end
local function stage(root,id)
 root:SetAttribute('BuildStage',id)
 for _,p in ipairs(root:GetDescendants()) do if p:IsA('BasePart') then p:SetAttribute('BuildStage',id) end end
end
function M.Extend(plot)
 local origin=plot:GetAttribute('Origin');local shell=plot.Architecture
 local function part(name,size,pos,color,mat,id)
  local p=A.Part(shell,name,size,CFrame.new(origin+pos),color,mat);p:SetAttribute('BuildStage',id);return p
 end
 for _,p in ipairs(shell:GetDescendants()) do
  if p:IsA('BasePart') then
   local v=p.Position-origin;local name=p.Name;local id='walls'
   -- Open real access gaps in the mezzanine rail for the new stair and lift landings.
   if (name=='Gallery balustrade' or name=='Brass handrail') and p.Size.Z>10 then
    if math.abs(v.X-39.9)<.2 then p.Size=Vector3.new(p.Size.X,p.Size.Y,8);p.CFrame+=Vector3.new(0,0,-5) end
   end
   if name:find('foundation') then id='foundation'
   elseif name:find('Upper .*gallery') or name=='Upper east landing' or name=='Gallery balustrade' or name=='Brass handrail' then id='floor2'
   elseif v.X< -62 and v.Z> -40 and v.Y<21 then id='office'
   elseif name:find('roof') or name:find('Rooftop') or name=='Grand hall cornice' or name=='Grand hall crown' then
    if math.abs(v.X)<63 and v.Z<31 and v.Y>40 then p.CFrame+=Vector3.new(0,40,0);id='roof' else id='walls' end
   elseif v.Y>40 then id='floor3'
   elseif v.Z>58 then id='forecourt' end
   p:SetAttribute('BuildStage',id)
  end
 end
 stage(plot.GrandStair,'stairs2')
 for _,p in ipairs(plot:GetChildren()) do if p:IsA('BasePart') and p.Name~='ClaimPad' and p.Name~='OwnerSign' then p:SetAttribute('BuildStage',(p.Name=='HostDesk' or p.Name=='Concierge brass counter') and 'foundation' or 'forecourt');if p.Name=='HostDesk' then p:SetAttribute('BuildStage','foundation') end end end
 -- Two new full floors, with a real open stairwell down the east side.
 for level,y in ipairs({43,63}) do
  local id='floor'..(level+2)
  part('Level '..(level+2)..' main floor',Vector3.new(91,.8,100),Vector3.new(-16.5,y+.6,-20),c.Cream,Enum.Material.Marble,id)
  part('Stairwell outer walk',Vector3.new(4,.8,100),Vector3.new(60,y+.6,-20),c.Cream,Enum.Material.Marble,id)
  part('Stairwell rear landing',Vector3.new(29,.8,50),Vector3.new(43.5,y+.6,-45),c.Cream,Enum.Material.Marble,id)
  part('Stairwell front landing',Vector3.new(29,.8,10),Vector3.new(43.5,y+.6,25),c.Cream,Enum.Material.Marble,id)
  local hue=level==1 and c.Teal or c.Violet
  for _,z in ipairs({-70,30}) do
   part('Sky floor sill',Vector3.new(124,4,1),Vector3.new(0,y+3,z),c.Dark,Enum.Material.Marble,id)
   for x=-56,56,14 do
    local glass=part('Sky clear window',Vector3.new(13.6,13,.12),Vector3.new(x,y+11.5,z),Color3.fromRGB(181,224,235),Enum.Material.Glass,id);glass.Transparency=.84
    part('Sky window pier',Vector3.new(.4,18,1),Vector3.new(x+7,y+10,z),c.Gold,Enum.Material.Metal,id)
   end
   part('Sky floor header',Vector3.new(124,1.5,1),Vector3.new(0,y+19.2,z),c.Dark,Enum.Material.Marble,id)
   part('Sky illuminated cornice',Vector3.new(124,.18,1.2),Vector3.new(0,y+18.4,z),hue,Enum.Material.Neon,id)
  end
  for _,x in ipairs({-62,62}) do
   part('Sky side sill',Vector3.new(1,4,100),Vector3.new(x,y+3,-20),c.Dark,Enum.Material.Marble,id)
   for z=-62,22,14 do
    local glass=part('Sky clear window',Vector3.new(.12,13,13.6),Vector3.new(x,y+11.5,z),Color3.fromRGB(181,224,235),Enum.Material.Glass,id);glass.Transparency=.84
    part('Sky window pier',Vector3.new(1,18,.4),Vector3.new(x,y+10,z+7),c.Gold,Enum.Material.Metal,id)
   end
   part('Sky side header',Vector3.new(1,1.5,100),Vector3.new(x,y+19.2,-20),c.Dark,Enum.Material.Marble,id)
   part('Sky illuminated cornice',Vector3.new(1.2,.18,100),Vector3.new(x,y+18.4,-20),hue,Enum.Material.Neon,id)
  end
  for _,x in ipairs({-30,0,18}) do
   part('Sky salon runner',Vector3.new(18,.04,65),Vector3.new(x,y+1.02,-15),hue:Lerp(c.Dark,.7),Enum.Material.Fabric,id)
   for _,z in ipairs({-50,-10,20}) do
    local lamp=part('Sky coffer light',Vector3.new(7,.15,3),Vector3.new(x,y+19,z),Color3.fromRGB(255,235,203),Enum.Material.Neon,id)
    local light=Instance.new('SurfaceLight');light.Face=Enum.NormalId.Bottom;light.Angle=130;light.Range=28;light.Brightness=1.1;light.Shadows=true;light.Color=Color3.fromRGB(255,237,210);light.Parent=lamp
   end
  end
  local glass=part('Stairwell safety glass',Vector3.new(.25,3.2,40),Vector3.new(29,y+2.7,0),c.Teal,Enum.Material.Glass,id);glass.Transparency=.7
  part('Stairwell handrail',Vector3.new(.35,.2,40),Vector3.new(29,y+4.4,0),c.Gold,Enum.Material.Metal,id)
 end
 -- Temporary balustrades keep unfinished connections safe until their project is built.
 for _,entry in ipairs({{39.9,-23,'stairs3'}}) do
  local pane=part('Future landing balustrade',Vector3.new(.18,3,10),Vector3.new(entry[1],21.6,entry[2]),c.Teal,Enum.Material.Glass,'floor2');pane.Transparency=.65;pane:SetAttribute('RemovedBy',entry[3])
  local rail=part('Future landing handrail',Vector3.new(.3,.18,10),Vector3.new(entry[1],23.25,entry[2]),c.Gold,Enum.Material.Metal,'floor2');rail:SetAttribute('RemovedBy',entry[3])
 end
 for _,x in ipairs({-23,23}) do
  for _,z in ipairs({60,66}) do
   part('Arrival planter',Vector3.new(7,.9,3.5),Vector3.new(x,1,z),c.Dark,Enum.Material.Marble,'forecourt')
   for i=1,5 do
    local bloom=A.Ball(shell,'Arrival flowers',1.2,origin+Vector3.new(x+(i-3)*1.15,1.9,z),i%2==0 and c.Pink or c.Violet);bloom:SetAttribute('BuildStage','forecourt');bloom.CanCollide=false
   end
   part('Arrival jewel bollard',Vector3.new(.4,3,.4),Vector3.new(x+4,1.7,z),c.Teal,Enum.Material.Neon,'forecourt')
  end
 end
 -- Switchback stairs: 48 half-stud risers, then 40 half-stud risers.
 for _,r in ipairs({{19,43,-20,1,'stairs3'},{43,63,20,-1,'stairs4'}}) do
  local low,high,z,direction,id=table.unpack(r);local n=(high-low)*2;local sx=id=='stairs3' and 35 or 52
  for i=1,n do
   local h=i*.5;local at=z+direction*(i-.5)*40/n
   part('Upper stair riser',Vector3.new(10,h,40/n+.025),Vector3.new(sx,low+1+h/2,at),c.Cream,Enum.Material.Marble,id)
   part('Upper stair nosing',Vector3.new(10,.05,.1),Vector3.new(sx,low+1+h+.025,at-direction*40/n/2),c.Gold,Enum.Material.Metal,id)
  end
  for _,x in ipairs({sx-5.4,sx+5.4}) do
   local from=origin+Vector3.new(x,low+4,z);local to=origin+Vector3.new(x,high+4,z+direction*40)
   local rail=A.Part(shell,'Upper stair handrail',Vector3.new(.2,.2,(to-from).Magnitude),CFrame.lookAt((from+to)/2,to),c.Gold,Enum.Material.Metal);rail:SetAttribute('BuildStage',id)
   for i=0,10 do part('Upper stair baluster',Vector3.new(.15,3,.15),Vector3.new(x,low+2.5+(high-low)*i/10,z+direction*i*4),c.Gold,Enum.Material.Metal,id) end
  end
 end
 part('Switchback transfer landing',Vector3.new(28,.8,6),Vector3.new(44,19.6,-23),c.Cream,Enum.Material.Marble,'stairs3')
 -- Lift lounges sit outside the stairwell, with one physical selector per floor.
 for i,y in ipairs({0,19,43,63}) do
  -- Rear gallery bay: every landing is on a full slab, clear of the arcades.
  part('Lift lobby floor',Vector3.new(12,.1,13),L.Lift+Vector3.new(0,y+1.05,1),c.Cream,Enum.Material.Marble,'elevator')
  part('Lift platform',Vector3.new(9,.2,9),L.Lift+Vector3.new(0,y+1.15,0),c.Dark,Enum.Material.Marble,'elevator')
  for _,x in ipairs({-5,5}) do
   local g=part('Lift glass',Vector3.new(.2,9,10),L.Lift+Vector3.new(x,y+5.6,0),c.Teal,Enum.Material.Glass,'elevator');g.Transparency=.82
  end
  local back=part('Lift glass',Vector3.new(10,9,.2),L.Lift+Vector3.new(0,y+5.6,-5),c.Teal,Enum.Material.Glass,'elevator');back.Transparency=.82
  part('Lift header',Vector3.new(10,.3,10),L.Lift+Vector3.new(0,y+10.2,0),c.Gold,Enum.Material.Metal,'elevator')
  for destination=1,4 do
   local b=part('LiftButton'..i..'_'..destination,Vector3.new(.9,.65,.15),L.Lift+Vector3.new(4.4,y+3.2+destination*.75,5.1),c.Dark,Enum.Material.Metal,'elevator')
   A.Sign(b,tostring(destination),c.Gold,Enum.NormalId.Back)
   local prompt=Instance.new('ProximityPrompt');prompt.Name='LiftPrompt';prompt.ActionText='Travel to floor '..destination;prompt.ObjectText='Panoramic express';prompt.HoldDuration=.4;prompt.MaxActivationDistance=7;prompt.RequiresLineOfSight=false;prompt.Parent=b;prompt:SetAttribute('Destination',destination);prompt.Enabled=destination==1;if destination~=1 then prompt:Destroy() else prompt.ActionText='Choose floor';prompt:SetAttribute('Floor',i) end
  end
 end
 -- Prestige changes the whole building: layered cornices, illuminated fins and roof jewels.
 for tier=2,4 do
  for _,x in ipairs({-60,60}) do
   for _,z in ipairs({-68,28}) do
    local fin=part('Legacy facade fin',Vector3.new(.4*tier,77,.4*tier),Vector3.new(x+(tier-2)*.45,40,z),c.Gold,Enum.Material.Metal,'roof');fin:SetAttribute('LuxuryLevel',tier)
   end
  end
  for _,z in ipairs({-68,28}) do
   local trim=part('Legacy layered cornice',Vector3.new(124+(tier-2)*2,.6,2),Vector3.new(0,84+(tier-2)*1.1,z),c.Gold,Enum.Material.Metal,'roof');trim:SetAttribute('LuxuryLevel',tier)
  end
  for x=-48,48,16 do
   local jewel=part('Legacy roof crystal',Vector3.new(tier,3+tier,tier),Vector3.new(x,87+(tier-2)*2,-68),tier==4 and c.Violet or c.Teal,Enum.Material.Glass,'roof');jewel.CFrame*=CFrame.Angles(0,0,math.pi/4);jewel.Transparency=.25;jewel:SetAttribute('LuxuryLevel',tier)
  end
 end
 -- Construction markers have no floating signs; inspect the small floor medallion.
 local plans=folder(plot,'DevelopmentSites');folder(plot,'Decorations')
 for _,def in ipairs(D.All) do
  local model=Instance.new('Model');model.Name=def.id;model.Parent=plans
  local pos=def.pos+(def.kind and Vector3.new(0,0,4) or Vector3.zero)
  local anchor=A.Part(model,'Anchor',Vector3.new(2,.07,2),CFrame.new(origin+Vector3.new(pos.X,pos.Y-(def.kind and 0 or .8),pos.Z)),def.kind and c.Violet or c.Teal,Enum.Material.Neon);anchor.CanCollide=false;anchor.CanQuery=false
  local prompt=Instance.new('ProximityPrompt');prompt.Name='DevelopPrompt';prompt.ActionText=(def.kind and 'Furnish · ' or 'Build · ')..C.Money(def.cost);prompt.ObjectText=def.name;prompt.MaxActivationDistance=9;prompt.HoldDuration=.8;prompt.RequiresLineOfSight=false;prompt.Parent=anchor
 end
 -- A low survey outline makes the vacant footprint legible without gifting structures.
 for _,zone in ipairs(L.Zones) do
  for _,z in ipairs({zone.z1,zone.z2}) do
   local line=A.Part(plot,'Plot survey inlay',Vector3.new(zone.x2-zone.x1,.03,.12),CFrame.new(origin+Vector3.new((zone.x1+zone.x2)/2,.03,z)),C.StyleColors[plot:GetAttribute('PlotId')],Enum.Material.Neon);line.CanCollide=false
  end
  for _,x in ipairs({zone.x1,zone.x2}) do
   local line=A.Part(plot,'Plot survey inlay',Vector3.new(.12,.03,zone.z2-zone.z1),CFrame.new(origin+Vector3.new(x,.03,(zone.z1+zone.z2)/2)),C.StyleColors[plot:GetAttribute('PlotId')],Enum.Material.Neon);line.CanCollide=false
  end
 end
 local board=plot.OwnerSign;board.Size=Vector3.new(16,.035,2);board.CFrame=CFrame.new(origin+Vector3.new(0,.09,68));board.CanCollide=false;board.CanQuery=false
 for _,gui in ipairs(board:GetChildren()) do if gui:IsA('SurfaceGui') then gui:Destroy() end end
 A.Sign(board,'PALACE 0'..plot:GetAttribute('PlotId')..' / AVAILABLE',c.Gold,Enum.NormalId.Top)
 plot.ClaimPad.ClaimPrompt.ObjectText='Empty plot · build your palace'
 require(script.Parent.ResortDetails).Shell(plot,A,C)
 L.Rotate(plot,plot)
end
local function remember(p)
 if p:GetAttribute('ConstructionOriginal')==nil then
  p:SetAttribute('ConstructionOriginal',p.Transparency);p:SetAttribute('ConstructionCollision',p.CanCollide);p:SetAttribute('ConstructionQuery',p.CanQuery);p:SetAttribute('ConstructionColor',p.Color);p:SetAttribute('ConstructionMaterial',p.Material.Name)
 end
end
function M.Apply(plot,owned,decorations,prestige,count)
 local vacant=plot:GetAttribute('OwnerId')==0
 plot.ClaimPad.Transparency=vacant and 0 or 1;plot.ClaimPad.CanCollide=false;plot.ClaimPad.CanQuery=vacant
 for _,o in ipairs(plot.ClaimPad:GetDescendants()) do if o:IsA('SurfaceGui') or o:IsA('ProximityPrompt') or o:IsA('Light') then o.Enabled=vacant end end
 local tier=C.Luxury(prestige);plot:SetAttribute('LuxuryTier',tier)
 plot:SetAttribute('FoundationBuilt',owned.foundation==true)
 local trim=({Color3.fromRGB(160,152,132),Color3.fromRGB(244,196,85),Color3.fromRGB(211,231,245),Color3.fromRGB(255,220,137)})[tier]
 for _,p in ipairs(plot:GetDescendants()) do
  if p:IsA('BasePart') and p:GetAttribute('BuildStage') then
   remember(p);local visible=owned[p:GetAttribute('BuildStage')]==true and tier>=(p:GetAttribute('LuxuryLevel') or 1) and not (p:GetAttribute('RemovedBy') and owned[p:GetAttribute('RemovedBy')])
   p.Transparency=visible and p:GetAttribute('ConstructionOriginal') or 1;p.CanCollide=visible and p:GetAttribute('ConstructionCollision');p.CanQuery=visible and p:GetAttribute('ConstructionQuery')~=false
   local mat=p:GetAttribute('ConstructionMaterial');local original=p:GetAttribute('ConstructionColor')
   if mat=='Metal' then p.Color=original:Lerp(trim,original.R>.45 and .8 or .08)
   elseif mat=='Marble' or mat=='Concrete' then p.Color=original:Lerp(tier==4 and Color3.fromRGB(247,238,219) or Color3.fromRGB(221,231,239),(tier-1)*.17)
   elseif mat=='Fabric' then p.Color=original:Lerp(tier==4 and c.Violet or tier==3 and c.Teal or c.Pink,(tier-1)*.16) end
   for _,o in ipairs(p:GetDescendants()) do if o:IsA('SurfaceGui') or o:IsA('ProximityPrompt') or o:IsA('Light') then o.Enabled=visible end end
  end
 end
 for _,def in ipairs(D.All) do
  local site=plot.DevelopmentSites[def.id];local have=def.kind and decorations[def.id] or owned[def.id]
  local available=not have and (not def.requires or owned[def.requires]) and count>=(def.count or 0) and plot:GetAttribute('OwnerId')~=0
  site:SetAttribute('Available',available==true);site.Anchor.Transparency=available and .25 or 1;site.Anchor.DevelopPrompt.Enabled=available==true
 end
end
function M.Furnish(plot,def,prestige)
 if plot.Decorations:FindFirstChild(def.id) then return end
 local model=Instance.new('Model');model.Name=def.id;model.Parent=plot.Decorations
 local base=plot:GetAttribute('Origin')+def.pos;local tier=C.Luxury(prestige);local hue=C.StyleColors[(def.floor+tier)%4+1]
 local function p(name,size,offset,color,mat) return A.Part(model,name,size,CFrame.new(base+offset),color,mat) end
 local function cyl(name,r,h,offset,color,mat) return A.Cylinder(model,name,r,h,base+offset,color,mat) end
 if def.kind=='suite' then
  p('Salon inlaid rug',Vector3.new(13,.035,12),Vector3.new(0,.025,0),hue:Lerp(c.Dark,.55),Enum.Material.Fabric)
  for _,z in ipairs({-4,4}) do
   for _,x in ipairs({-4,4}) do for _,dz in ipairs({-.9,.9}) do p('Salon sofa foot',Vector3.new(.28,.45,.28),Vector3.new(x,.225,z+dz),c.Gold,Enum.Material.Metal) end end
   p('Salon sofa base',Vector3.new(10,.5,2.8),Vector3.new(0,.7,z),c.Gold,Enum.Material.Metal)
   p('Salon sofa cushion',Vector3.new(9.6,.6,2.7),Vector3.new(0,1.25,z),hue,Enum.Material.Fabric)
   p('Salon sofa back',Vector3.new(10,2.2,.4),Vector3.new(0,2,z+math.sign(z)*1.25),hue,Enum.Material.Fabric)
   for _,x in ipairs({-3,3}) do p('Salon accent pillow',Vector3.new(1.6,1.3,.5),Vector3.new(x,2.1,z+math.sign(z)*.9),c.Gold,Enum.Material.Fabric) end
  end
  cyl('Salon marble table',2.1,.25,Vector3.new(0,1.6,0),c.Cream,Enum.Material.Marble);cyl('Salon table pedestal',.5,1.4,Vector3.new(0,.7,0),c.Gold,Enum.Material.Metal)
  cyl('Salon flower vase',.45,.9,Vector3.new(0,2.1,0),c.Cream,Enum.Material.Marble)
  for i=1,5 do A.Ball(model,'Salon flowers',.45,base+Vector3.new(math.sin(i)*.4,2.7,math.cos(i)*.4),i%2==0 and c.Pink or c.Cream) end
  A.Palm(model,base+Vector3.new(5,0,-4),.38)
 elseif def.kind=='seating' then
  for _,x in ipairs({-2,2}) do
   for _,dx in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do p('Chair foot',Vector3.new(.18,1,.18),Vector3.new(x+dx,.5,z),c.Gold,Enum.Material.Metal) end end
   p('Velvet armchair',Vector3.new(2.7,.6,2.7),Vector3.new(x,1.3,0),hue,Enum.Material.Fabric)
   p('Curved back',Vector3.new(2.7,2.2,.5),Vector3.new(x,2.2,-1.15),hue,Enum.Material.Fabric)
   for _,dx in ipairs({-1.15,1.15}) do p('Chair brass arm',Vector3.new(.2,1.4,2.7),Vector3.new(x+dx,1.5,0),c.Gold,Enum.Material.Metal) end
  end
  cyl('Cocktail table',1,.2,Vector3.new(0,1.8,2.5),c.Cream,Enum.Material.Marble);cyl('Table stem',.15,1.7,Vector3.new(0,.85,2.5),c.Gold,Enum.Material.Metal)
 elseif def.kind=='planter' then A.Palm(model,base,.45+tier*.035)
 elseif def.kind=='orchids' then
  cyl('Porcelain planter',1.1,1.5,Vector3.new(0,.75,0),c.Cream,Enum.Material.Marble)
  for i=1,7 do local a=i*math.pi*2/7;local v=Vector3.new(math.sin(a)*.8,2+i%3*.35,math.cos(a)*.8);p('Flower stem',Vector3.new(.07,v.Y,.07),Vector3.new(v.X,v.Y/2,v.Z),Color3.fromRGB(56,123,76));A.Ball(model,'Orchid blossom',.55,base+v,i%2==0 and hue or c.Cream) end
 elseif def.kind=='art' then
  p('Gallery plinth',Vector3.new(5,.5,2),Vector3.new(0,.25,0),c.Dark,Enum.Material.Marble)
  p('Art brass frame',Vector3.new(5,6,.3),Vector3.new(0,3.5,0),c.Gold,Enum.Material.Metal)
  p('Art canvas',Vector3.new(4.6,5.6,.35),Vector3.new(0,3.5,0),c.Dark)
  for i=1,3 do local tile=p('Abstract prism',Vector3.new(1.1,1.1,.4),Vector3.new((i-2)*1.1,2+i,0),C.StyleColors[(i+def.floor)%4+1],Enum.Material.Neon);tile.CFrame*=CFrame.Angles(0,0,math.pi/4) end
 else
  cyl('Sculpture marble base',1.7,.6,Vector3.new(0,.3,0),c.Dark,Enum.Material.Marble)
  cyl('Sculpture brass pedestal',.4,2.3,Vector3.new(0,1.6,0),c.Gold,Enum.Material.Metal)
  for i=1,3+tier do local crystal=p('Faceted jewel',Vector3.new(1.2,1.9,1.2),Vector3.new(math.sin(i*2)*.8,2.4+i*.5,math.cos(i*2)*.8),i%2==0 and hue or c.Gold,def.kind=='lamp' and Enum.Material.Neon or Enum.Material.Glass);crystal.CFrame*=CFrame.Angles(.3,i,.6);crystal.Transparency=def.kind=='lamp' and 0 or .2 end
 end
 require(script.Parent.ResortDetails).Furnishing(model,def,base,A,C)
 stage(model,def.requires);L.Rotate(plot,model)
 return model
end
return M
