local M=require(script.Parent.Models)
local P=M.Palette
local D={}
function D.Build(plot,cf,color)
 local model=M.Model(plot,"CommandCenter")
 local function part(name,size,pos,c,mat)
  return M.Part(model,name,size,cf*CFrame.new(pos+Vector3.new(0,13.5,0)),c or P.steel,mat)
 end
 -- Full upper arsenal deck; the glazed center overlooks the production line.
 for _,x in ipairs({-29.5,29.5}) do part("ArsenalDeck",Vector3.new(33,1.2,102),Vector3.new(x,17.9,0),P.dark,Enum.Material.DiamondPlate) end
 for _,z in ipairs({-45.5,45.5}) do part("ArsenalCrosswalk",Vector3.new(26,1.2,11),Vector3.new(0,17.9,z),P.dark,Enum.Material.DiamondPlate) end
 local glass=part("FactoryOverlook",Vector3.new(26,1.2,80),Vector3.new(0,17.9,0),Color3.fromRGB(117,170,182),Enum.Material.Glass);glass.Transparency=.68
 for _,x in ipairs({-44,44}) do
  for _,z in ipairs({-47,0,47}) do
   local column=part("ArsenalColumn",Vector3.new(1.5,31,1.5),Vector3.new(x,2,z),P.steel)
   part("ColumnBrace",Vector3.new(3,.7,3),Vector3.new(x,17,z),P.gold)
  end
 end
 for _,z in ipairs({-51,51}) do
  for _,y in ipairs({20,22}) do part("Guardrail",Vector3.new(92,.25,.25),Vector3.new(0,y,z),P.gold) end
  for x=-44,44,11 do part("RailingPost",Vector3.new(.35,3.5,.35),Vector3.new(x,20.3,z),P.edge) end
 end
 for _,x in ipairs({-46,46}) do
  local length=x<0 and 90 or 102;local z=x<0 and -6 or 0
  for _,y in ipairs({20,22}) do part("SideGuardrail",Vector3.new(.25,.25,length),Vector3.new(x,y+.08,z),P.gold) end
 end
 for _,z in ipairs({-35,0,32}) do
  part("CeilingBeam",Vector3.new(89,.7,1),Vector3.new(0,16.7,z),P.edge)
  for _,x in ipairs({-22,22}) do
   local lamp=part("FactoryCeilingLight",Vector3.new(12,.2,1),Vector3.new(x,16.2,z),Color3.fromRGB(210,239,255),Enum.Material.Neon)
   local light=Instance.new("PointLight",lamp);light.Color=lamp.Color;light.Range=30;light.Brightness=.7;light.Shadows=false
  end
 end
 -- A broad stairway rises outside the left wall, leaving every conveyor untouched.
 local upperPart=part
 part=function(name,size,pos,c,mat) return upperPart(name,size,pos-Vector3.new(0,13.5,0),c,mat) end
 part("StairApron",Vector3.new(12,.7,68),Vector3.new(-53,.1,13),P.concrete,Enum.Material.Concrete)
 for i=1,42 do
  local top=.5+i*.75;local z=-19+i*1.5
  part("StairTread",Vector3.new(8,.3,1.55),Vector3.new(-53,top-.15,z),P.edge,Enum.Material.DiamondPlate)
  local riser=part("StairRiser",Vector3.new(8,.75,.15),Vector3.new(-53,top-.4,z-.7),P.dark);riser.CanCollide=false
  part("StairNosing",Vector3.new(8,.07,.18),Vector3.new(-53,top+.04,z-.65),P.gold).CanCollide=false
  if i%4==0 then for _,x in ipairs({-57,-49}) do part("StairPost",Vector3.new(.25,3.5,.25),Vector3.new(x,top+1.6,z),P.edge) end end
 end
 for _,x in ipairs({-57,-49}) do
  M.Beam(model,"StairHandrail",cf:PointToWorldSpace(Vector3.new(x,4,-18)),cf:PointToWorldSpace(Vector3.new(x,35.5,45)),.35,P.gold)
  M.Beam(model,"StairStringer",cf:PointToWorldSpace(Vector3.new(x,.5,-18)),cf:PointToWorldSpace(Vector3.new(x,32,45)),.65,P.steel)
 end
 part("UpperLanding",Vector3.new(11.5,1,6.2),Vector3.new(-51.75,31.5,47.9),P.dark,Enum.Material.DiamondPlate)
 part("LandingBackRail",Vector3.new(17,.3,.3),Vector3.new(-49,35.5,51),P.gold)
 local sign=part("CommandSign",Vector3.new(14,2,.25),Vector3.new(-53,4,-19.5),P.dark)
 M.Surface(sign,"ARSENAL  ↑",color)
 part=upperPart
 local console=part("TacticalDesk",Vector3.new(17,3,5),Vector3.new(-23,20,40),P.dark)
 for i=-1,1 do
  local screen=part("ConsoleDisplay",Vector3.new(4.8,.2,2.7),Vector3.new(-23+i*5.3,21.6,39.5),color,Enum.Material.Neon);screen.CFrame*=CFrame.Angles(-.18,0,0)
  part("Keyboard",Vector3.new(3.3,.15,.75),Vector3.new(-23+i*5.3,21.65,41.3),P.edge)
 end
 local wall=part("TacticalDisplay",Vector3.new(26,7,.8),Vector3.new(-23,24,47),P.dark)
 M.Surface(wall,"FOUNDRY COMMAND\nARSENAL  /  FIRE SUPPORT",color)
 for _,x in ipairs({-39,-7}) do
  part("ServerRack",Vector3.new(3.5,7,3),Vector3.new(x,22,46),P.dark)
  for y=19.5,24.5,1 do
   part("RackVent",Vector3.new(2.9,.4,.15),Vector3.new(x,y,44.4),P.edge)
   part("StatusLED",Vector3.new(.35,.25,.2),Vector3.new(x+1,y,44.3),color,Enum.Material.Neon).CanCollide=false
  end
 end
 local deskLight=part("CommandLighting",Vector3.new(24,.2,.4),Vector3.new(-23,27.5,46.4),color,Enum.Material.Neon)
 local light=Instance.new("PointLight",deskLight);light.Color=color;light.Range=26;light.Brightness=.8
 local C=require(script.Parent.Config)
 local pads=Instance.new("Folder");pads.Name="ArsenalPads";pads.Parent=plot
 for i,def in ipairs(C.PersonalWeapons) do
  local x=(i-2)*28;local tint=({Color3.fromRGB(255,206,93),Color3.fromRGB(255,130,89),Color3.fromRGB(81,226,255)})[i]
  part("WeaponDais",Vector3.new(22,1,17),Vector3.new(x,19,-23),P.steel,Enum.Material.DiamondPlate)
  part("DisplayPlinth",Vector3.new(17,2,7),Vector3.new(x,20.5,-27),P.dark)
  local backdrop=part("WeaponBackdrop",Vector3.new(23,12,1),Vector3.new(x,25,-32),P.dark)
  local sign=part("WeaponSign",Vector3.new(22,2.2,.2),Vector3.new(x,30,-31.3),P.dark)
  M.Surface(sign,string.upper(def.name),tint,Enum.NormalId.Back)
  for _,side in ipairs({-1,1}) do part("RackLight",Vector3.new(.35,11,.35),Vector3.new(x+side*11,25,-31.3),tint,Enum.Material.Neon) end
  local display=require(script.Parent.ServiceRifle).Display(model,def.id)
  display.Name="Display_"..def.id;display:ScaleTo(2.8);display:PivotTo(cf*CFrame.new(x,38.8,-27)*CFrame.Angles(0,math.pi/2,-.08))
  local pad=M.Part(pads,def.id,Vector3.new(12,.35,6),cf*CFrame.new(x,32.25,-10),tint,Enum.Material.Neon)
  M.Prompt(pad,"Equip",def.name,0);M.Label(pad,def.name,tint)
  local light=Instance.new("PointLight",pad);light.Color=tint;light.Range=22;light.Brightness=.65
 end
 local banner=part("ArsenalBanner",Vector3.new(48,4,.5),Vector3.new(0,26,15),P.dark)
 M.Surface(banner,"PERSONAL ARSENAL",color,Enum.NormalId.Back)
 local terminals=Instance.new("Folder");terminals.Name="CommandTerminals";terminals.Parent=plot
 for i,pos in ipairs({Vector3.new(27,33.5,39),Vector3.new(-36,33.5,9),Vector3.new(36,33.5,9)}) do
  local t=M.Part(model,"CommandTerminal"..i,Vector3.new(9,3,4),cf*CFrame.new(pos),P.dark)
  M.Label(t,"TACTICAL DISPLAY",color,70)
  for _,side in ipairs({-1,1}) do
   local screen=M.Part(model,"AuxCommandScreen",Vector3.new(3.8,2.5,.3),cf*CFrame.new(pos+Vector3.new(side*2.1,2,-1.2))*CFrame.Angles(-.25,0,0),color,Enum.Material.Neon)
   M.Surface(screen,side<0 and "ARSENAL" or "FIRE SUPPORT",P.dark,Enum.NormalId.Back)
   M.Part(model,"AuxKeyboard",Vector3.new(3,.15,1.2),cf*CFrame.new(pos+Vector3.new(side*2.1,1.6,.6)),P.edge)
  end
 end
 require(script.Parent.GatlingWorld).Build(plot,cf,color)
 return model
end
return D
