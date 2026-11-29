local C=require(script.Parent.Config)
local M=require(script.Parent.Models)
local P=M.Palette
local Detail=require(script.Parent.IndustrialDetail)
local W={}
W.PlotColors={Color3.fromRGB(76,193,220),Color3.fromRGB(238,173,70),Color3.fromRGB(124,192,126),Color3.fromRGB(172,138,220)}
function W.PlotFrame(index)
 local a=(index-1)*math.pi/2
 local pos=Vector3.new(math.sin(a)*C.PlotRadius,0,math.cos(a)*C.PlotRadius)
 return CFrame.lookAt(pos,Vector3.new(0,0,0))
end
local function folder(parent,name) local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f end
local function strip(parent,cf,length,color)
 M.Glow(parent,"GuideLight",Vector3.new(.25,.08,length),cf,color)
end
function W.AtCommandTerminal(plot,position,radius)
 if (plot.UpgradeTerminal.Position-position).Magnitude<=radius then return true end
 return false
end
function W.Build()
 local old=workspace:FindFirstChild("Battlefield");if old then old:Destroy() end
 for _,name in ipairs({"Baseplate","Spawn"}) do local o=workspace:FindFirstChild(name);if o then o:Destroy() end end
 local world=M.Model(workspace,"Battlefield");world:SetAttribute("Version",C.Version);world:SetAttribute("CycleEpoch",workspace:GetServerTimeNow());world:SetAttribute("AirSupportEpoch",workspace:GetServerTimeNow())
 local terrain=folder(world,"Landscape");local arena=folder(world,"Arena");local plots=folder(world,"Factories");local wild=folder(world,"SalvageFields")
 M.Part(terrain,"Ground",Vector3.new(760,4,760),CFrame.new(0,-3,0),Color3.fromRGB(73,76,71),Enum.Material.Slate)
 -- Segmented containment arena, with four unobstructed deployment roads.
 M.Cylinder(arena,"BattleDeck",Vector3.new(2,C.ArenaRadius*2,C.ArenaRadius*2),CFrame.new(0,0,0)*CFrame.Angles(0,0,math.pi/2),P.dark,Enum.Material.Concrete)
 M.Cylinder(arena,"InnerDeck",Vector3.new(.15,164,164),CFrame.new(0,1.1,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(57,61,64),Enum.Material.DiamondPlate)
 for i=0,47 do
  local a=i*math.pi/24;local cf=CFrame.new(math.sin(a)*(C.ArenaRadius-2),1.3,math.cos(a)*(C.ArenaRadius-2))*CFrame.Angles(0,a,0)
  M.Glow(arena,"ContainmentArc",Vector3.new(10,.25,.7),cf,P.hot)
  if i%12>1 and i%12<11 then
   M.Part(arena,"BlastBarrier",Vector3.new(10,4,2),cf*CFrame.new(0,1.8,3),P.concrete,Enum.Material.Concrete)
   M.Glow(arena,"BarrierBeacon",Vector3.new(.8,.2,1),cf*CFrame.new(0,4,3),P.gold)
  end
 end
 for i=1,4 do
  local cf=W.PlotFrame(i);local color=W.PlotColors[i]
  local plot=M.Model(plots,"Factory"..i);plot:SetAttribute("Index",i);plot:SetAttribute("Owner",0)
  M.Part(plot,"Deck",Vector3.new(92,1.5,102),cf*CFrame.new(0,0,0),P.concrete,Enum.Material.Concrete)
  M.Part(plot,"InsetDeck",Vector3.new(86,.15,96),cf*CFrame.new(0,.84,0),Color3.fromRGB(75,87,94),Enum.Material.DiamondPlate)
  for _,x in ipairs({-45,45}) do
   M.Part(plot,"FoundationRim",Vector3.new(1,1,103),cf*CFrame.new(x,1,0),P.edge)
   strip(plot,cf*CFrame.new(x,1.6,0),100,color)
   for z=-45,45,15 do
    M.Part(plot,"Bollard",Vector3.new(1.4,3,1.4),cf*CFrame.new(x,2.5,z),P.gold)
   end
  end
  local rear=M.Part(plot,"FactorySign",Vector3.new(46,6,1),cf*CFrame.new(0,14,49),P.dark)
  M.Surface(rear,"FOUNDRY 0"..i.."  /  AWAITING COMMANDER",color)
  for _,x in ipairs({-24,24}) do M.Part(plot,"SignSupport",Vector3.new(1.5,17,1.5),cf*CFrame.new(x,8.5,49),P.steel) end
  local spawn=Instance.new("SpawnLocation");spawn.Name="HomeSpawn";spawn.Size=Vector3.new(7,.4,7);spawn.CFrame=cf*CFrame.new(31,1.3,-48)
  spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.Transparency=1;spawn.CanCollide=false;spawn.Parent=plot
  local terminal=M.Part(plot,"UpgradeTerminal",Vector3.new(17,4,5),cf*CFrame.new(28,3,-42),P.steel)
  M.Label(terminal,"MASTER TERMINAL",color);M.Prompt(terminal,"Open command","All factory upgrades",0)
  local details=M.Model(plot,"MasterTerminalDetails")
  for _,x in ipairs({21,35}) do
   M.Part(details,"ConsolePillar",Vector3.new(1.3,8,2),cf*CFrame.new(x,4,-41),P.steel)
   M.Glow(details,"ConsoleBeacon",Vector3.new(.3,5,.4),cf*CFrame.new(x,5,-42.2),color)
  end
  local screen=M.Part(details,"PrestigePlaque",Vector3.new(15,5,.4),cf*CFrame.new(28,7,-41),P.dark)
  M.Surface(screen,"FOUNDRY COMMAND",color)
  for i=-1,1 do M.Glow(details,"ControlScreen",Vector3.new(4.2,.2,2),cf*CFrame.new(28+i*4.7,5.15,-42)*CFrame.Angles(.18,0,0),color) end
  local deploy=M.Part(plot,"DeploymentArch",Vector3.new(23,3,3),cf*CFrame.new(0,13,-48),P.steel)
  for _,x in ipairs({-12,12}) do
   M.Part(plot,"GatePillar",Vector3.new(2,13,3),cf*CFrame.new(x,6.5,-48),P.steel)
   M.Glow(plot,"GateStrip",Vector3.new(.25,10,.25),cf*CFrame.new(x,6.5,-46.3),color)
  end
  local roadCF=cf*CFrame.new(0,.02,-74)
  M.Part(plot,"DeploymentRoad",Vector3.new(25,.4,54),roadCF,P.dark,Enum.Material.Asphalt)
  for _,x in ipairs({-11,11}) do strip(plot,roadCF*CFrame.new(x,.3,0),54,color) end
  for _,side in ipairs({-1,1}) do
   local lightCF=cf*CFrame.new(side*18,0,-82)
   M.Part(plot,"ApproachLampMast",Vector3.new(.7,15,.7),lightCF*CFrame.new(0,7,0),P.steel)
   M.Part(plot,"ApproachLampArm",Vector3.new(4,.5,.7),lightCF*CFrame.new(-side*1.5,14,0),P.edge)
   local lamp=M.Glow(plot,"ApproachFloodlight",Vector3.new(3,.35,2),lightCF*CFrame.new(-side*3,13.7,0),Color3.fromRGB(196,222,255))
   local light=Instance.new("PointLight");light.Color=lamp.Color;light.Range=38;light.Brightness=.6;light.Shadows=false;light.Parent=lamp
  end
  for z=-99,-50,6 do M.Part(plot,"RoadMarking",Vector3.new(.3,.08,3),cf*CFrame.new(0,.3,z),P.gold) end
  folder(plot,"Conveyors")
  M.Part(plot,"SpawnerApron",Vector3.new(20,1.5,4),cf*CFrame.new(0,0,53),P.concrete,Enum.Material.Concrete)
  M.Part(plot,"CommandAnnex",Vector3.new(19,1.5,34),cf*CFrame.new(55.5,0,-26),P.concrete,Enum.Material.Concrete)
  Detail.Factory(plot,cf,color,i)
  require(script.Parent.CommandCenter).Build(plot,cf,color)
  folder(plot,"Built");local pads=folder(plot,"Pads")
  for _,def in ipairs(C.Machines) do
   local pos=Vector3.new(def.x,1.1,def.id=="command" and -13 or def.z+12)
   local pad=M.Part(pads,def.id,Vector3.new(12,.35,5),cf*CFrame.new(pos),color,Enum.Material.Neon)
   pad:SetAttribute("Machine",def.id);pad:SetAttribute("Plot",i)
   pad:SetAttribute("Available",def.requires==nil)
   M.Label(pad,def.name.."\n"..(def.cost==0 and "FREE" or C.Format(def.cost).." CR"),P.white,240)
   M.Prompt(pad,"Construct",def.name,.45)
   pad.Label.Enabled=def.requires==nil;pad.ProximityPrompt.Enabled=def.requires==nil;pad.Transparency=def.requires and .75 or .15
   for _,x in ipairs({-8,8}) do
    local line=M.Part(plot,"Blueprint",Vector3.new(.12,.08,13),cf*CFrame.new(def.x+x,1,def.z),Color3.fromRGB(65,84,95),Enum.Material.Neon);line.CanCollide=false
   end
  end
 end
 require(script.Parent.ArenaRuins).Build(arena)
 Detail.Arena(arena)
 -- Outer service ring and paths into mineral-rich wasteland.
 for i=0,63 do
  local a=i*math.pi/32
  M.Part(terrain,"Perimeter",Vector3.new(26,1,19),CFrame.new(math.sin(a)*277,-.2,math.cos(a)*277)*CFrame.Angles(0,a,0),P.dark,Enum.Material.Asphalt)
  if i%4==0 then
   local cf=CFrame.new(math.sin(a)*288,0,math.cos(a)*288)*CFrame.Angles(0,a,0)
   M.Part(terrain,"FloodlightMast",Vector3.new(1,24,1),cf*CFrame.new(0,12,0),P.steel)
   local lamp=M.Glow(terrain,"Floodlight",Vector3.new(6,1,2),cf*CFrame.new(0,24,-2),P.white)
   local l=Instance.new("PointLight");l.Color=Color3.fromRGB(183,213,225);l.Range=45;l.Brightness=.8;l.Shadows=false;l.Parent=lamp
  end
 end
 require(script.Parent.SalvageSites).Build(wild)
 require(script.Parent.Wasteland).Build(terrain)
 local fx=folder(world,"Effects");folder(world,"Units")
 local boss=M.Part(world,"BossAnchor",Vector3.new(1,1,1),CFrame.new(0,1,0),P.dark);boss.Transparency=1;boss.CanCollide=false;boss.CanQuery=false
 local spawn=Instance.new("SpawnLocation");spawn.Name="Arrival";spawn.CFrame=CFrame.new(0,2,274);spawn.Size=Vector3.new(10,1,10);spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=0;spawn.Transparency=1;spawn.CanCollide=false;spawn.Parent=world
 local lighting=game:GetService("Lighting");lighting.ClockTime=17.2;lighting.Brightness=2.2;lighting.ExposureCompensation=.2;lighting.Ambient=Color3.fromRGB(122,135,155);lighting.OutdoorAmbient=Color3.fromRGB(140,152,170)
 lighting.EnvironmentDiffuseScale=.55;lighting.EnvironmentSpecularScale=.7
 local sky=lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky",lighting);sky.Name="FoundrySky";sky.SunAngularSize=14;sky.MoonAngularSize=8
 local atmosphere=lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere",lighting)
 atmosphere.Density=.26;atmosphere.Offset=.1;atmosphere.Color=Color3.fromRGB(183,187,196);atmosphere.Decay=Color3.fromRGB(143,117,99);atmosphere.Glare=.15;atmosphere.Haze=2.1
 local bloom=lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect",lighting);bloom.Intensity=.38;bloom.Size=30;bloom.Threshold=1.3
 local grade=lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect",lighting);grade.Contrast=.07;grade.Saturation=.08;grade.TintColor=Color3.fromRGB(239,245,253)
 require(script.Parent.Leaderboard).Build(world)
 require(script.Parent.DayNight).Apply(0)
 return world
end
function W.RenderFactory(plot,d)
 local built=plot.Built;local cf=W.PlotFrame(plot:GetAttribute("Index"))
 for _,model in ipairs(built:GetChildren()) do if not d.machines[model.Name] then model:Destroy() end end
 for _,def in ipairs(C.Machines) do
  if d.machines[def.id] and not built:FindFirstChild(def.id) then M.Machine(built,def,cf*CFrame.new(def.x,1,def.z)) end
  local pad=plot.Pads:FindFirstChild(def.id);local owned=d.machines[def.id];local prerequisite=not def.requires or d.machines[def.requires];local unlocked=d.bestBoss>=(def.boss or 0);local available=prerequisite and unlocked
  pad:SetAttribute("Available",not owned and available or false)
  pad.Transparency=owned and 1 or available and .15 or .75;pad.CanCollide=not owned
  pad.ProximityPrompt.Enabled=not owned and available;pad.Label.Enabled=not owned and prerequisite
  pad.Label.Text.Text=def.name.."\n"..(not unlocked and "DEFEAT BOSS "..def.boss or C.Format(def.cost).." CR")
  pad:SetAttribute("ShowLabel",not owned and prerequisite or false)
  pad.Color=available and W.PlotColors[plot:GetAttribute("Index")] or Color3.fromRGB(60,67,73)
 end
 require(script.Parent.PrestigeFoundry).Render(M,plot,d,cf)
 require(script.Parent.FactoryBelts).Render(plot,d,cf,W.PlotColors[plot:GetAttribute("Index")])
 require(script.Parent.SupportWorld).Render(plot,d,cf)
 require(script.Parent.PrestigeAppearance).Factory(plot,d)
 W.UpdateRecord(plot,d)
 local signature=tostring(d.prestige or 0);for _,def in ipairs(C.MachinesFor(d)) do if d.machines[def.id] then signature..=def.id.."," end end
 if plot:GetAttribute("GeometrySignature")~=signature then require(script.Parent.Geometry).Separate(plot);plot:SetAttribute("GeometrySignature",signature) end
end
function W.UpdateRecord(plot,d)
 local count=math.floor((d.bestBoss or 0)/5);local record=plot.Infrastructure:FindFirstChild("ServiceRecord")
 if record then record.Sign.TextLabel.Text=count>0 and "SECTOR "..string.format("%02d",d.bestBoss).." VETERAN\n+"..(count*5).."% ARMY DAMAGE" or "SERVICE RECORD\nFIRST DEPLOYMENT" end
 for i=1,5 do local stripe=plot.Infrastructure:FindFirstChild("ServiceStripe"..i)
  if stripe then stripe.Color=i<=count and P.gold or P.edge;stripe.Material=i<=count and Enum.Material.Neon or Enum.Material.Metal end
 end
end
return W
