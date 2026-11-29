-- Original code-drawn silhouettes. No external image dependencies.
local U=require(script.Parent.UI)
local I={}
function I.Draw(parent,kind,color,size)
 local root=U.Frame(parent,'Illustration',0,0,48,48);root.BackgroundTransparency=1
 U.New('UIScale',root,{Scale=(size or 48)/48})
 local function rect(name,x,y,w,h,tint,r)
  local p=U.Frame(root,name,x,y,w,h,tint or color);U.Corner(p,r or 2);return p
 end
 local function circle(name,x,y,w,tint) local p=rect(name,x,y,w,w,tint,w/2);return p end
 local function text(value,x,y,w,h,n,tint)
  local t=U.Text(root,'Symbol',value,x,y,w,h,n,tint or color,Enum.Font.GothamBold);t.TextXAlignment=Enum.TextXAlignment.Center;return t
 end
 if kind=='slots' then
  rect('Cabinet',11,6,26,34,color,4);rect('Display',14,11,20,18,U.Colors.Ink,2)
  text('◆',15,11,18,18,15);rect('Console',9,31,30,5);rect('Foot',13,40,22,3)
 elseif kind=='cards' or kind=='craps' then
  local back=rect('BackCard',9,11,19,27,color,3);back.Rotation=-14
  local front=rect('FrontCard',20,8,19,28,U.Colors.White,3);front.Rotation=10
  if kind=='craps' then text('••',20,10,19,22,19,U.Colors.Ink) else text('♠',20,11,19,22,18,U.Colors.Ink) end
 elseif kind=='roulette' or kind=='fountain' then
  circle('Rim',7,7,34,color);circle('Center',11,11,26,U.Colors.Ink)
  if kind=='roulette' then
   for i=1,8 do local a=i*math.pi/4;local tick=rect('Tick',23+math.sin(a)*11,23+math.cos(a)*11,2,5);tick.Rotation=-i*45 end
   circle('Hub',21,21,6,U.Colors.White)
  else rect('Jet',22,10,4,24);rect('Water',11,32,26,4);for _,x in ipairs({14,30}) do rect('Spray',x,18,3,12) end end
 elseif kind=='bar' then
  rect('Glass',12,8,24,21,U.Colors.White,6);rect('Juice',15,14,18,11,color,3);rect('Stem',22,28,4,10);rect('Base',15,38,18,3);circle('Citrus',30,6,10,U.Colors.Gold)
 elseif kind=='lounge' or kind=='vip' or kind=='penthouse' then
  rect('Back',9,11,30,19,color,5);rect('Seat',8,27,32,10,U.Colors.White,4)
  rect('LeftArm',6,22,6,15);rect('RightArm',36,22,6,15);rect('Foot1',11,37,3,5);rect('Foot2',34,37,3,5)
 elseif kind=='stage' then
  for i=1,5 do rect('PianoKey',8+(i-1)*7,17,6,23,U.Colors.White,1) end
  for _,x in ipairs({12,19,33}) do rect('Sharp',x,17,4,13,U.Colors.Ink,1) end
  text('♫',15,0,25,18,20)
 elseif kind=='garden' then
  rect('Pot',17,30,15,12,U.Colors.Gold,3);rect('Stem',23,15,3,18)
  for i=1,5 do local a=i*math.pi*2/5;circle('Petal',19+math.sin(a)*9,11+math.cos(a)*9,11,color) end
  circle('Core',20,13,9,U.Colors.Gold)
 elseif kind=='crown' then
  rect('Band',8,31,32,8);for i=1,3 do local t=rect('Point',10+(i-1)*11,14+(i==2 and -5 or 0),7,23);t.Rotation=(i-2)*10;circle('Gem',11+(i-1)*11,10+(i==2 and -5 or 0),5,U.Colors.White) end
 elseif kind=='columns' then
  rect('Pediment',6,9,36,6);rect('Base',6,37,36,5)
  for i=1,3 do rect('Column',10+(i-1)*12,17,5,18) end
 elseif kind=='chandelier' then
  rect('Stem',23,4,2,16);rect('Ring',8,19,32,4)
  for i=1,5 do rect('Crystal',9+(i-1)*7,23,3,9+(i%2)*7) end
 else
  local gem=rect('Prism',13,13,22,22,color,3);gem.Rotation=45
  local center=rect('Facet',18,18,12,12,U.Colors.White,2);center.Rotation=45
 end
 return root
end
return I
