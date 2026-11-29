local C=require(script.Parent.Config)
local F={}
function F.Machine(M,parent,def,cf)
 local model=M.Model(parent,def.id);model:SetAttribute("Machine",def.id);model:SetAttribute("PrestigeMachine",def.prestige)
 local _,unit=C.PrestigeDefinition(def.prestige);local tint=unit.color;local P=M.Palette
 local function part(name,size,pos,color,mat) return M.Part(model,name,size,cf*CFrame.new(pos),color or P.steel,mat) end
 local function glow(name,size,pos) return part(name,size,pos,tint,Enum.Material.Neon) end
 part("Foundation",Vector3.new(19,.7,18),Vector3.new(0,.35,0),P.dark)
 for _,x in ipairs({-8.5,8.5}) do for z=-7,7,3 do part("HazardMark",Vector3.new(.8,.08,1.3),Vector3.new(x,.75,z),P.gold) end end
 local design=unit.design
 if design=="arc_strider" then
  for _,x in ipairs({-7,7}) do part("TeslaTower",Vector3.new(2,13,3),Vector3.new(x,7,0));for y=4,12,2 do glow("CoilBand",Vector3.new(2.5,.35,3.5),Vector3.new(x,y,0)) end end
  glow("IonBridge",Vector3.new(12,.3,.3),Vector3.new(0,13,0))
 elseif design=="siege_roller" then
  for _,x in ipairs({-7,7}) do part("HydraulicRam",Vector3.new(2.6,6,5),Vector3.new(x,4,0),P.edge);part("Ram",Vector3.new(2,5,7),Vector3.new(x*.6,4,0),tint) end
  part("PressureHousing",Vector3.new(15,3,5),Vector3.new(0,11,0));glow("PressureGauge",Vector3.new(8,.4,.4),Vector3.new(0,12.6,0))
 elseif design=="sun_lance" then
  for i=0,5 do local a=i*math.pi/3;local pos=Vector3.new(math.cos(a)*6,5,math.sin(a)*5)
   part("OpticalCalibrator",Vector3.new(1,8,1),pos);glow("LensEmitter",Vector3.one*1.5,pos+Vector3.new(0,4,0))
  end
  part("ReflectorCanopy",Vector3.new(15,.6,11),Vector3.new(0,12,0),tint)
 elseif design=="tempest_carrier" then
  for _,x in ipairs({-6,6}) do part("AssemblyRail",Vector3.new(1,1,16),Vector3.new(x,1,0),tint)
   for z=-5,5,5 do part("MissileFeeder",Vector3.new(2,6,2),Vector3.new(x,4,z));glow("WarheadMagazine",Vector3.new(1,3,1),Vector3.new(x,8,z)) end
  end
  part("Hoist",Vector3.new(15,2,3),Vector3.new(0,12,0),tint)
 elseif design=="gravity_warden" then
  for _,x in ipairs({-6,6}) do for _,z in ipairs({-5,5}) do
   part("ContainmentPylon",Vector3.new(2,11,2),Vector3.new(x,6,z),P.dark);glow("GravityCoil",Vector3.new(.5,8,.5),Vector3.new(x,6,z))
  end end
  part("ContainmentGlass",Vector3.new(11,10,10),Vector3.new(0,6,0),tint,Enum.Material.Glass).Transparency=.85
 else
  for _,x in ipairs({-7,7}) do part("DrydockPillar",Vector3.new(2,15,3),Vector3.new(x,8,-2));glow("DrydockSignal",Vector3.new(.4,12,.4),Vector3.new(x,8,0)) end
  part("Hoist",Vector3.new(17,2,5),Vector3.new(0,16,-2),tint)
  for _,x in ipairs({-5,5}) do M.Beam(model,"WeldingArm",cf:PointToWorldSpace(Vector3.new(x,2,5)),cf:PointToWorldSpace(Vector3.new(x/2,7,1)),.8,P.gold) end
 end
 local lamp=glow("AssemblyWorkLight",Vector3.new(4,.3,.4),Vector3.new(0,10,-6));local light=Instance.new("PointLight");light.Color=Color3.fromRGB(220,235,255);light.Brightness=1.2;light.Range=20;light.Parent=lamp
 local workpiece=M.Unit(model,unit.id,tint,def.prestige);workpiece.Name="PrestigeWorkpiece";workpiece:ScaleTo(.55);workpiece:PivotTo(cf*CFrame.new(0,1,0))
 local sign=part("Identity",Vector3.new(18,2,.3),Vector3.new(0,2,-9.2),P.dark);M.Surface(sign,def.name,tint)
 local display=part("ProductionDisplay",Vector3.new(12,1.3,.3),Vector3.new(0,4.3,-9.2),P.dark);M.Surface(display,"ELITE ASSEMBLY",tint);M.Prompt(display,"View unit",unit.name,0);display.ProximityPrompt.Name="UnitUpgradePrompt"
 model.WorldPivot=cf;require(script.Parent.Geometry).Separate(model);return model
end
function F.Render(M,plot,d,cf)
 local count=d.prestige or 0;local ownedIds={}
 for id in pairs(d.machines) do if C.ById[id] and C.ById[id].prestige then table.insert(ownedIds,id) end end
 table.sort(ownedIds);local signature=tostring(count)..":"..table.concat(ownedIds,",")
 local old=plot:FindFirstChild("PrestigeFoundry")
 if old and old:GetAttribute("Layout")==signature then return end
 if old then old:Destroy() end
 for _,pad in ipairs(plot.Pads:GetChildren()) do if pad:GetAttribute("Prestige") then pad:Destroy() end end
 if count==0 then return end
 local model=M.Model(plot,"PrestigeFoundry");model:SetAttribute("Layout",signature);local P=M.Palette
 local function part(name,size,pos,color,mat) return M.Part(model,name,size,cf*CFrame.new(pos),color or P.steel,mat) end
 local function belt(name,a,b,width,color)
  local delta=b-a;if delta.Magnitude<.1 then return end
  local axis=CFrame.lookAt((a+b)/2,b);local base=M.Part(model,name,Vector3.new(width,.4,delta.Magnitude),cf*axis,P.dark,Enum.Material.DiamondPlate)
  base:SetAttribute("Conveyor",true);base.AssemblyLinearVelocity=cf:VectorToWorldSpace(delta.Unit)*9
  for _,side in ipairs({-1,1}) do M.Glow(model,"PrestigeFlowRail",Vector3.new(.12,.18,delta.Magnitude),cf*axis*CFrame.new(side*(width/2+.15),.35,0),color) end
  for z=-delta.Magnitude/2+1,delta.Magnitude/2-1,2 do local tread=M.Part(model,"MovingTread",Vector3.new(width-.4,.08,.3),cf*axis*CFrame.new(0,.28,z),P.edge);tread.CanCollide=false;tread:SetAttribute("Origin",tread.CFrame);tread:SetAttribute("Direction",cf:VectorToWorldSpace(delta.Unit));tread:SetAttribute("Span",2) end
 end
 local floors=math.ceil(count/6);local owned=false
 for floor=0,floors-1 do
  local y=8+floor*32;local tint=C.PrestigeTiers[(floor%6)+1].color
  part("PrestigeDeck",Vector3.new(199,1,56),Vector3.new(0,y-.8,108),P.dark,Enum.Material.DiamondPlate)
  for _,x in ipairs({-98,98}) do
   local height=floor==0 and 8 or 32;part("DeckSupport",Vector3.new(1.4,height,1.4),Vector3.new(x,y-height/2,134))
   if x<0 then part("SafetyRail",Vector3.new(.4,3,56),Vector3.new(x,y+1,108),P.gold) else part("SafetyRail",Vector3.new(.4,3,45),Vector3.new(x,y+1,113.5),P.gold) end
  end
  local station=part("PersonnelLift",Vector3.new(8,.6,8),Vector3.new(103,y,86),tint,Enum.Material.Neon)
  local up=M.Prompt(station,"Next deck","Prestige freight lift",.2);up.MaxActivationDistance=10
  up.Triggered:Connect(function(p)
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and p.UserId==plot:GetAttribute("Owner") and (root.Position-station.Position).Magnitude<12 then
    local nextFloor=(floor+1)%floors;p.Character:PivotTo(cf*CFrame.new(103,8+nextFloor*32+4,86))
   end
  end)
  M.Label(station,"PRESTIGE DECK "..(floor+1),tint)
  local floorOwned=false
  for i=floor*6+1,math.min(count,(floor+1)*6) do
   local def=C.PrestigeDefinition(i);local bought=d.machines[def.id]
   if bought then
    owned=true;floorOwned=true
    if not plot.Built:FindFirstChild(def.id) then M.Machine(plot.Built,def,cf*CFrame.new(def.x,def.y,def.z)) end
    belt("EliteInput_"..i,Vector3.new(def.x,y+.35,124),Vector3.new(def.x,y+.35,117),3,def.color)
    belt("EliteOutput_"..i,Vector3.new(def.x,y+.35,98),Vector3.new(def.x,y+.35,89),4,def.color)
   else
    local pad=M.Part(nil,def.id,Vector3.new(17,.3,5),cf*CFrame.new(def.x,y,94),def.color,Enum.Material.Neon)
    pad:SetAttribute("Machine",def.id);pad:SetAttribute("Plot",plot:GetAttribute("Index"));pad:SetAttribute("Prestige",i);pad:SetAttribute("Available",true);pad:SetAttribute("ShowLabel",true)
    M.Label(pad,def.name.."\n"..C.Format(def.cost).." CR",def.color,260);M.Prompt(pad,"Construct",def.name,.45);pad.Parent=plot.Pads
   end
  end
  if floorOwned then
   belt("PrestigeInputHeader",Vector3.new(-104,y+.35,124),Vector3.new(82,y+.35,124),3,P.cyan)
   belt("PrestigeOutputLeft",Vector3.new(-82,y+.35,86),Vector3.new(-3,y+.35,86),6,tint)
   belt("PrestigeOutputRight",Vector3.new(82,y+.35,86),Vector3.new(3,y+.35,86),6,tint)
  end
 end
 -- Stair access from the rear service apron; all decks use the visible personnel lift.
 part("RearAccessWalk",Vector3.new(64,1,10),Vector3.new(77,0,48),P.concrete)
 part("StairApproach",Vector3.new(10,1,14),Vector3.new(103,0,60),P.concrete)
 for step=1,16 do part("PrestigeStair",Vector3.new(8,.5,1.1),Vector3.new(103,step*.5,66+step),P.edge) end
 if owned then
  belt("EliteDepartureBridge",Vector3.new(0,4.5,86),Vector3.new(12,4.5,86),4,P.gold)
  belt("EliteDepartureOverpass",Vector3.new(12,4.5,84),Vector3.new(12,4.5,31),4,P.gold)
  belt("EliteMergeRamp",Vector3.new(12,4.5,31),Vector3.new(0,1.35,24),4,P.gold)
  local leftOwned=d.machines.barracks or d.machines.press or d.machines.vehicle
  belt("PrestigeCoreTransfer",Vector3.new(leftOwned and -38 or 0,1.35,35),Vector3.new(-104,1.35,35),3,P.cyan)
  belt("PrestigeCoreSupply",Vector3.new(-104,1.35,36.5),Vector3.new(-104,1.35,122.5),3,P.cyan)
  local lift=part("CoreFreightLift",Vector3.new(3,8+(floors-1)*32,3),Vector3.new(-104,(8+(floors-1)*32)/2,124),P.dark)
  M.Glow(model,"CoreLiftLight",Vector3.new(.3,lift.Size.Y,.3),lift.CFrame*CFrame.new(1.6,0,0),P.cyan)
  local drop=part("DeploymentLift",Vector3.new(6,8+(floors-1)*32,6),Vector3.new(0,(8+(floors-1)*32)/2,86),P.dark,Enum.Material.Glass);drop.Transparency=.7;drop.CanCollide=false
  M.Glow(model,"DeploymentLiftBeacon",Vector3.new(.3,drop.Size.Y,.3),drop.CFrame*CFrame.new(3.1,0,0),P.gold)
 end
end
return F
