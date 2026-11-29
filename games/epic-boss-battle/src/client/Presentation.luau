local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local Audio=require(script.Parent.Audio)
local Hazards=require(script.Parent.Hazards)
local Cargo=require(game.ReplicatedStorage.EpicBossBattle.FactoryCargo)
local CombatFX=require(script.Parent.CombatFX)
local V={};V.__index=V
function V.new(net,hud)
 local self=setmetatable({net=net,hud=hud,units={},machines={},cargo={},aircraft={},roofs={},t=0,boss=nil,bossWave=0,seenHints={}},V)
 self.world=workspace:WaitForChild("Battlefield");self.audio=Audio.new(hud,self.world);self.visual=Instance.new("Folder");self.visual.Name="LocalPresentation";self.visual.Parent=workspace;self.combatFX=CombatFX.new(self.visual,hud);self.treads={}
 local aircraft=require(game.ReplicatedStorage.EpicBossBattle.SupportWorld).Gunship(self.visual);self.audio:Gunship(aircraft);local props={}
 for _,part in ipairs(aircraft:GetChildren()) do if part:GetAttribute("Propeller") then props[part]=part.CFrame end end
 table.insert(self.aircraft,{model=aircraft,plot=1,started=self.world:GetAttribute("AirSupportEpoch") or workspace:GetServerTimeNow(),props=props})
 self.net.Effects.OnClientEvent:Connect(function(kind,data) self:Effect(kind,data) end)
 for _,root in ipairs(self.world.Units:GetChildren()) do self:AddUnit(root) end
 self.world.Units.ChildAdded:Connect(function(root) self:AddUnit(root) end)
 self.world.Units.ChildRemoved:Connect(function(root) local u=self.units[root];if u then u.model:Destroy();self.units[root]=nil end end)
 local function scan(model)
  if not model:IsA("Model") or not model:GetAttribute("Machine") then return end
  local animated={}
  local workpiece=model:FindFirstChild("AssemblyWorkpiece")
  local assembly={}
  if workpiece then
   local box,size=workpiece:GetBoundingBox();local bottom=box.Y-size.Y/2
   for _,part in ipairs(workpiece:GetDescendants()) do if part:IsA("BasePart") and part.Transparency<1 then
    table.insert(assembly,{part=part,stage=math.clamp((part.Position.Y-bottom)/math.max(1,size.Y),.08,.92)})
   end end
  end
  local function status()
   local screen=model:FindFirstChild("ProductionDisplay")
   if screen and screen:FindFirstChild("Sign") then
    local progress=math.floor((model:GetAttribute("Progress") or 0)*100)
    local state=model:GetAttribute("Status") or "ONLINE"
    screen.Sign.TextLabel.Text=state.."  "..progress.."%"
    screen.Sign.TextLabel.TextColor3=string.find(state,"NEEDS") and M.Palette.gold or state=="FORMATION READY" and Color3.fromRGB(117,239,170) or M.Palette.cyan
    for _,piece in ipairs(assembly) do
     piece.part.LocalTransparencyModifier=(state=="FORMATION READY" or progress/100>=piece.stage) and 0 or .8
    end
    for _,effect in ipairs(model:GetDescendants()) do
     if effect:IsA("ParticleEmitter") and (effect.Name=="Welding" or effect.Name=="ProcessSparks") then effect.Enabled=state=="PROCESSING" or state=="ASSEMBLING" end
    end
   end
  end
  model.AttributeChanged:Connect(status);status()
  for _,p in ipairs(model:GetChildren()) do
   if p:IsA("BasePart") and (p.Name=="PressHead" or p.Name=="Ram" or p.Name=="Radar" or p.Name=="Hoist") then table.insert(animated,{part=p,cf=p.CFrame}) end
  end
  self.machines[model]=animated
 end
 for _,plot in ipairs(self.world.Factories:GetChildren()) do
  local function prompts()
   local owned=plot:GetAttribute("Owner")==Players.LocalPlayer.UserId
   plot.UpgradeTerminal.ProximityPrompt.Enabled=owned;plot.UpgradeTerminal.Label.Enabled=owned
   for _,pad in ipairs(plot.Pads:GetChildren()) do
    local enabled=owned and pad:GetAttribute("Available")==true
    pad.ProximityPrompt.Enabled=enabled;pad.Label.Enabled=owned and pad:GetAttribute("ShowLabel")==true
   end
  end
  plot:GetAttributeChangedSignal("Owner"):Connect(prompts)
  for _,pad in ipairs(plot.Pads:GetChildren()) do pad.AttributeChanged:Connect(function() task.defer(prompts) end) end
  plot.Pads.ChildAdded:Connect(function(pad) task.defer(function() if pad.Parent then pad.AttributeChanged:Connect(function() task.defer(prompts) end);prompts() end end) end)
  task.defer(prompts)
  local function treadAdded(part)
   if part.Name=="MovingTread" then task.defer(function()
    if part.Parent then self.treads[part]={part=part,cf=part:GetAttribute("Origin") or part.CFrame,direction=part:GetAttribute("Direction"),plot=plot} end
   end) end
  end
  for _,part in ipairs(plot:GetDescendants()) do treadAdded(part) end
  plot.DescendantAdded:Connect(treadAdded)
  plot.DescendantRemoving:Connect(function(part) self.treads[part]=nil end)
  local roof={parts={},cf=W.PlotFrame(plot:GetAttribute("Index")),faded=false}
  for _,part in ipairs(plot.Infrastructure:GetChildren()) do
   if part:IsA("BasePart") and (part.Name=="RoofChord" or part.Name=="TrussWeb" or part.Name=="RoofRail") then table.insert(roof.parts,part) end
  end
  table.insert(self.roofs,roof)
  for _,model in ipairs(plot.Built:GetChildren()) do scan(model) end
  plot.Built.ChildAdded:Connect(function(m) task.defer(function() task.wait(.2);if m.Parent then scan(m) end end) end)
 end
 self.anchor=self.world.BossAnchor
 local function refresh()
  local wave=self.anchor:GetAttribute("Wave") or 0;local alive=self.anchor:GetAttribute("Alive")
  if alive and (wave~=self.bossWave or not self.boss) then self:CreateBoss(wave) elseif not alive and self.boss then self:CollapseBoss() end
 end
 self.anchor.AttributeChanged:Connect(refresh);refresh()
 RunService.RenderStepped:Connect(function(dt) self:Step(dt) end)
 return self
end
function V:AddUnit(root)
 if self.units[root] then return end
 local kind=root:GetAttribute("Kind");if not kind then task.delay(.2,function() if root.Parent then self:AddUnit(root) end end);return end
 local model=M.Unit(self.visual,kind,W.PlotColors[root:GetAttribute("Plot") or 1],root:GetAttribute("Prestige"),root:GetAttribute("Mutated"));model:PivotTo(root.CFrame)
 local meter=Instance.new("BillboardGui");meter.Name="UnitHealth";meter.Size=UDim2.fromOffset(38,5);meter.StudsOffset=Vector3.new(0,kind=="mech" and 13 or kind=="heavy" and 8 or 7,0);if root:GetAttribute("Mutated") then meter.StudsOffset*=2;meter.Size=UDim2.fromOffset(60,7) end;local def=C.UnitById[kind];if def and def.prestige then local _,size=model:GetBoundingBox();meter.StudsOffset=Vector3.new(0,size.Y+2,0) end;meter.MaxDistance=85;meter.Parent=model.PrimaryPart
 local track=Instance.new("Frame");track.Size=UDim2.fromScale(1,1);track.BackgroundColor3=M.Palette.dark;track.BorderSizePixel=0;track.Parent=meter
 local fill=track:Clone();fill.BackgroundColor3=W.PlotColors[root:GetAttribute("Plot") or 1];fill.Parent=track
 local function health()
  local fraction=(root:GetAttribute("Health") or 1)/math.max(1,root:GetAttribute("MaxHealth") or 1)
  meter.Enabled=fraction<.99;fill.Size=UDim2.fromScale(math.clamp(fraction,0,1),1)
 end
 root:GetAttributeChangedSignal("Health"):Connect(health);health()
 local limbs={}
 for _,part in ipairs(model:GetDescendants()) do if part:IsA("BasePart") then limbs[part]=model:GetPivot():ToObjectSpace(part.CFrame) end end
 self.units[root]={model=model,cf=root.CFrame,limbs=limbs,phase=math.random()*6}
end
function V:UnitWreck(data)
 local source
 for root,u in pairs(self.units) do if root.Name==data.id then source=u.model;break end end
 if not source then return end
 local wreck=source:Clone();wreck.Name="FallenUnit";wreck.Parent=self.visual
 for _,item in ipairs(wreck:GetDescendants()) do if item:IsA("BillboardGui") or item:IsA("Highlight") or item:IsA("ParticleEmitter") or item:IsA("PointLight") then item:Destroy() end end
 local pivot=wreck:GetPivot();local transform=Instance.new("CFrameValue");transform.Value=pivot;transform.Parent=wreck
 transform.Changed:Connect(function(cf) if wreck.Parent then wreck:PivotTo(cf) end end)
 local vehicle=data.kind=="tank" or data.kind=="rail"
 Tween:Create(transform,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Value=pivot*CFrame.Angles(vehicle and .12 or math.pi/2,0,vehicle and .1 or 0)}):Play()
 task.delay(1.7,function()
  for _,part in ipairs(wreck:GetDescendants()) do if part:IsA("BasePart") then Tween:Create(part,TweenInfo.new(.8),{Transparency=1}):Play() end end
 end)
 Debris:AddItem(wreck,2.6)
end
function V:CollapseBoss()
 local model=self.boss;if not model then return end;self.boss=nil;self:BossLighting(nil)
 for _,item in ipairs(self.visual:GetChildren()) do if item.Name=="AttackTelegraph" then item:Destroy() end end
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<1 then
   local offset=reduced and Vector3.zero or Vector3.new(math.random(-8,8),-math.max(0,p.Position.Y-2),math.random(-8,8))
   Tween:Create(p,TweenInfo.new(1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{CFrame=p.CFrame+offset,Transparency=1}):Play()
  elseif p:IsA("PointLight") then Tween:Create(p,TweenInfo.new(.6),{Brightness=0}):Play() end
 end
 Debris:AddItem(model,1.8)
end
-- Each containment tower projects a visible tracking cone onto the moving boss.
function V:BossLighting(position,scale)
 if not self.bossLights then
  self.bossLights={}
  for _,lamp in ipairs(self.world.Arena.DefenseInfrastructure:GetChildren()) do if lamp.Name=="PylonLamp" then
   local head=M.Part(self.visual,"TowerSearchlight",Vector3.new(3,2,3),lamp.CFrame+Vector3.new(0,1.5,0),M.Palette.steel)
   head.CanCollide=false;head.CanQuery=false;head.CanTouch=false
   local source=Instance.new("Attachment",head);source.Position=Vector3.new(0,0,-1.6)
   local target=M.Part(self.visual,"SearchlightTarget",Vector3.one*.1,CFrame.new(),M.Palette.white);target.Transparency=1;target.CanCollide=false;target.CanQuery=false;target.CanTouch=false
   local endpoint=Instance.new("Attachment",target)
   local beam=Instance.new("Beam",head);beam.Name="TowerSpotlightBeam";beam.Attachment0=source;beam.Attachment1=endpoint;beam.FaceCamera=true;beam.Width0=1.7;beam.Width1=15;beam.LightEmission=1;beam.Color=ColorSequence.new(Color3.fromRGB(206,227,255));beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.91),NumberSequenceKeypoint.new(1,.98)})
   -- Roblox lights reach 60 studs; the projected light sits along the same cone near its target.
   local projector=target:Clone();projector:ClearAllChildren();projector.Name="SpotlightProjector";projector.Parent=self.visual
   local light=Instance.new("SpotLight",projector);light.Name="TowerBossSpotlight";light.Range=60;light.Angle=65;light.Face=Enum.NormalId.Front;light.Brightness=3.5;light.Color=Color3.fromRGB(210,228,255);light.Shadows=false
   table.insert(self.bossLights,{head=head,origin=head.Position,target=target,projector=projector,light=light,beam=beam})
  end end
 end
 for _,entry in ipairs(self.bossLights) do
  entry.light.Enabled=position~=nil;entry.beam.Enabled=position~=nil
  if position then
   local target=position+Vector3.new(0,31*(scale or 1),0)
   entry.head.CFrame=CFrame.lookAt(entry.origin,target);entry.target.Position=target
   entry.projector.CFrame=CFrame.lookAt(target+(entry.origin-target).Unit*35,target)
  end
 end
end
function V:CreateBoss(wave)
 if self.boss and self.bossWave==wave then return end
 if self.boss then self.boss:Destroy() end
 self.attackStarted=nil;self.bossPosition=self.anchor.Position;self.bossYaw=self.anchor:GetAttribute("FacingYaw") or 0;self.bossWave=wave;self.boss=M.Boss(self.visual,wave,C.Bosses[(wave-1)%#C.Bosses+1]);self.bossParts={}
 for _,p in ipairs(self.boss:GetDescendants()) do if p:IsA("BasePart") then
  self.bossParts[p]=self.boss:GetPivot():ToObjectSpace(p.CFrame)
  if p.Transparency<1 then local target=p.Transparency;p.Transparency=1;Tween:Create(p,TweenInfo.new(1.2),{Transparency=target}):Play() end
 end end
end
function V:Flash(position,color,size,duration)
 local p=M.Glow(self.visual,"Flash",Vector3.new(1,1,1),CFrame.new(position),color);p.Shape=Enum.PartType.Ball;p.CanQuery=false
 Tween:Create(p,TweenInfo.new(duration or .3),{Size=Vector3.one*(size or 5),Transparency=1}):Play();Debris:AddItem(p,(duration or .3)+.1)
end
function V:Ring(position,radius,color,duration,filled)
 local ring=M.Cylinder(self.visual,"Warning",Vector3.new(.08,radius*2,radius*2),CFrame.new(position+Vector3.new(0,1.3,0))*CFrame.Angles(0,0,math.pi/2),color,Enum.Material.Neon)
 ring.CanCollide=false;ring.CanQuery=false;ring.Transparency=filled and .72 or .9
 Tween:Create(ring,TweenInfo.new(duration),{Transparency=1}):Play();Debris:AddItem(ring,duration+.1)
 for i=1,36 do
  local a=i*math.pi/18;local p=M.Glow(self.visual,"WarningEdge",Vector3.new(math.max(.5,radius*.15),.12,.2),CFrame.new(position+Vector3.new(math.sin(a)*radius,1.45,math.cos(a)*radius))*CFrame.Angles(0,a,0),color)
  p.CanQuery=false;Tween:Create(p,TweenInfo.new(duration),{Transparency=1}):Play();Debris:AddItem(p,duration+.1)
 end
end
function V:Effect(kind,d)
 self.audio:Effect(kind,d)
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 if kind=="hit" then self.combatFX:Hit(d)
 elseif kind=="feed" or kind=="coreDrop" then self:MaterialFlow(kind,d)
 elseif kind=="supportCharge" or kind=="supportShot" or kind=="supportImpact" then
  if kind=="supportCharge" and d.id=="nuke" then
   local model=require(game.ReplicatedStorage.EpicBossBattle.SupportWorld).Bomber(self.visual)
   model:PivotTo(C.BomberFrame(d.plot,workspace:GetServerTimeNow()-d.started,d.target))
   table.insert(self.aircraft,{model=model,bomber=true,target=d.target,plot=d.plot,started=d.started,duration=9,props={}})
  end
  self.combatFX:Support(kind,d)
 elseif kind=="bossStep" then self.combatFX:Burst(d.position+Vector3.new(0,1,0),M.Palette.concrete,3,false)
 elseif kind=="personalShot" then self.combatFX:PersonalShot(d)
 elseif kind=="shot" then self.combatFX:Shot(d)
 elseif kind=="repair" then
  local beam=M.Beam(self.visual,"RepairBeam",d.from,d.to,.14,Color3.fromRGB(117,239,170),Enum.Material.Neon);beam.CanCollide=false;beam.CanQuery=false
  Tween:Create(beam,TweenInfo.new(.45),{Transparency=1}):Play();Debris:AddItem(beam,.5)
  self:Flash(d.to,Color3.fromRGB(117,239,170),2,.4)
 elseif kind=="harvest" then self:Flash(d.position,d.color,7,.45)
 elseif kind=="warning" then
  self.attackStarted=os.clock();self.attackKind=d.kind;self.attackDuration=d.duration
  Hazards.Warning(self.visual,d,self.hud.data and self.hud.data.profile.settings.reducedMotion)
  self.combatFX:Charge(d)
 elseif kind=="attackHint" then
  local profile=self.hud.data and self.hud.data.profile
  if not self.hud.briefing.frame.Visible and not self.seenHints[d.kind] and not (profile and profile.hintsSeen[d.kind]) then
   self.seenHints[d.kind]=true;self.hud:Notice(d.message);self.net.Action:FireServer("hintSeen",d.kind)
  end
 elseif kind=="bossLanding" then
  self.combatFX:BossImpact({kind="shockwave",position=d.position,color=d.color,zones={{position=d.position,radius=100}}})
  self.combatFX:ShockRing(d.position+Vector3.new(0,2,0),d.color,130,1.2)
  self.combatFX:Burst(d.position+Vector3.new(0,8,0),d.color,52,true)
  local c=Players.LocalPlayer.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
  if root and not reduced then self.combatFX.shake=math.max(self.combatFX.shake,1.6*math.clamp(1-(root.Position-d.position).Magnitude/340,0,1)) end
 elseif kind=="impact" then
  Hazards.Impact(self.visual,d,self.hud.data and self.hud.data.profile.settings.reducedMotion)
  self.combatFX:BossImpact(d)
 elseif kind=="build" then self:Flash(d.position+Vector3.new(0,3,0),d.color,12,.5)
 elseif kind=="unitDown" then self:UnitWreck(d);self:Flash(d.position+Vector3.new(0,2,0),M.Palette.hot,d.kind=="tank" and 8 or 3,.4)
 elseif kind=="arrival" then
  self:CreateBoss(d.wave);self:Ring(Vector3.zero,C.ArenaRadius-4,d.color,2,false)
 elseif kind=="defeat" then
  for i=1,6 do task.delay(i*.14,function() self.combatFX:Burst((d.position or Vector3.zero)+Vector3.new(math.random(-12,12),math.random(8,48),math.random(-8,8)),d.color,25,true) end) end
  self.combatFX:ShockRing((d.position or Vector3.zero)+Vector3.new(0,2,0),d.color,85,1.4);self:Flash((d.position or Vector3.zero)+Vector3.new(0,25,0),d.color,reduced and 12 or 65,1.1);self:Ring(Vector3.zero,C.ArenaRadius,d.color,1.4,false)
 elseif kind=="deploy" then self:Flash(d.position+Vector3.new(0,2,0),M.Palette.cyan,3,.4) end
end
function V:MaterialFlow(kind,d)
 local def=C.ById[d.machine];if not def then return end
 local cf=W.PlotFrame(d.plot);if (workspace.CurrentCamera.CFrame.Position-cf.Position).Magnitude>240 then return end
 local plot=self.world.Factories:FindFirstChild("Factory"..d.plot);if not plot then return end
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 local cores=kind=="coreDrop" and (d.count or 1) or (d.inputs and d.inputs.cores or 0)
 local targets={}
 if kind=="coreDrop" then for _,unit in ipairs(C.UnitsFor({prestige=plot:GetAttribute("Prestige") or 0})) do if plot.Built:FindFirstChild(unit.machine) then table.insert(targets,C.ById[unit.machine]) end end end
 -- Each earned core showers three visual pellets; accounting stays one core per 10 CR.
 local touch=game:GetService("UserInputService").TouchEnabled
 local fragments=reduced and 1 or touch and 2 or 3
 for index=1,math.min(cores,24)*fragments do
  task.delay((index-1)*.015,function()
   if #self.cargo>=(reduced and 120 or touch and 180 or 360) or not plot.Parent then return end
   local destination=def
   if kind=="coreDrop" then destination=targets[math.random(1,math.max(1,#targets))] end
   local lane=(math.random()-.5)*1.4;local localPoints={Vector3.new(0,2.05,35)}
   if destination then
    local side=math.sign(destination.x)
    localPoints={Vector3.new(0,2.05,35+lane),Vector3.new(side*36+lane,2.05,35+lane),Vector3.new(side*36+lane,2.05,destination.z),Vector3.new(side*33,2.05,destination.z)}
    if destination.prestige then localPoints={Vector3.new(0,2.05,35),Vector3.new(-104,2.05,35),Vector3.new(-104,2.05,124),Vector3.new(-104,destination.y+1.05,124),Vector3.new(destination.x,destination.y+1.05,124),Vector3.new(destination.x,destination.y+1.05,117)} end
    if kind=="feed" then table.insert(localPoints,Vector3.new(destination.x,(destination.y or 1)+1.05,destination.z)) end
   end
   local points={};local length=0
   for i,pos in ipairs(localPoints) do points[i]=cf:PointToWorldSpace(pos);if i>1 then length+=(points[i]-points[i-1]).Magnitude end end
   local model=Cargo.Build(self.visual,"cores",M);local pellet=model.PrimaryPart
   pellet.Size=Vector3.one*(.65+math.random()*.4);pellet.Color=index%3==0 and Color3.fromRGB(174,255,119) or Color3.fromRGB(85,231,255)
   model:PivotTo(CFrame.new(kind=="coreDrop" and cf:PointToWorldSpace(Vector3.new(lane,7.2,35)) or points[1]));model:SetAttribute("Flow",kind)
   local falling=kind=="coreDrop"
   if falling then
    pellet.Anchored=false;pellet.CanCollide=true;pellet.CustomPhysicalProperties=PhysicalProperties.new(.7,.45,.5,1,1)
    pellet.AssemblyLinearVelocity=cf:VectorToWorldSpace(Vector3.new(lane*3,-5,(math.random()-.5)*2));pellet.AssemblyAngularVelocity=Vector3.new(3,5,2)
   end
   table.insert(self.cargo,{model=model,points=points,distance=length,start=self.t,dropTime=falling and .9 or 0,duration=(falling and .9 or 0)+math.max(.5,length/(kind=="feed" and 22 or 10)),consume=kind=="feed",physics=falling,color=pellet.Color,plot=plot,destination=destination and destination.id})
   if falling then self.visual:SetAttribute("CoreDropsShown",(self.visual:GetAttribute("CoreDropsShown") or 0)+1) end
  end)
 end
end
function V:Step(dt)
 self.t+=dt;local time=self.t
 if math.floor(time*4)~=self.lastSkyUpdate then self.lastSkyUpdate=math.floor(time*4);require(game.ReplicatedStorage.EpicBossBattle.DayNight).Apply(workspace:GetServerTimeNow()-(self.world:GetAttribute("CycleEpoch") or workspace:GetServerTimeNow())) end
 for i=#self.aircraft,1,-1 do
  local air=self.aircraft[i];local elapsed=workspace:GetServerTimeNow()-air.started
  if air.duration and elapsed>air.duration then air.model:Destroy();table.remove(self.aircraft,i) else
   local cf=air.bomber and C.BomberFrame(air.plot,elapsed,air.target) or C.AirSupportFrame(air.plot,elapsed);air.model:PivotTo(cf)
   for prop,base in pairs(air.props) do prop.CFrame=cf*base*CFrame.Angles(0,0,elapsed*35) end
  end
 end
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 if math.floor(time*5)~=self.lastRoofCheck then
  self.lastRoofCheck=math.floor(time*5)
  local character=Players.LocalPlayer.Character;local root=character and character:FindFirstChild("HumanoidRootPart")
  if root then for _,roof in ipairs(self.roofs) do
   local localPos=roof.cf:PointToObjectSpace(root.Position)
   local faded=math.abs(localPos.X)<50 and math.abs(localPos.Z)<54 and workspace.CurrentCamera.CFrame.Position.Y>19
   if faded~=roof.faded then roof.faded=faded;for _,part in ipairs(roof.parts) do part.LocalTransparencyModifier=faded and .72 or 0 end end
  end end
 end
 if math.floor(time)~=self.lastAudioUpdate then self.lastAudioUpdate=math.floor(time);self.audio:Step() end
 for root,u in pairs(self.units) do
  if root.Parent then
   local moving=root:GetAttribute("Moving")
   local drone=root:GetAttribute("Kind")=="drone"
   local needsPose=moving or u.wasMoving or (u.cf.Position-root.Position).Magnitude>.015 or u.cf.LookVector:Dot(root.CFrame.LookVector)<.99999 or (drone and not reduced)
   u.cf=u.cf:Lerp(root.CFrame,1-math.exp(-dt*12))
   if needsPose then
   u.model:PivotTo(u.cf*CFrame.new(0,drone and not reduced and math.sin(time*3+u.phase)*.2 or 0,0))
   local stride=moving and math.sin(time*10+u.phase)*.55 or 0
   for p,localCF in pairs(u.limbs) do
    local side=p:GetAttribute("WalkSide")
    if side then
     local hip=CFrame.new(localCF.X,p:GetAttribute("HipHeight") or 3,0)
     p.CFrame=u.cf*hip*CFrame.Angles(stride*side,0,0)*hip:Inverse()*localCF
    elseif p.Name=="LeftLeg" or p.Name=="RightLeg" then
     p.CFrame=u.cf*localCF*CFrame.Angles(stride*(p.Name=="LeftLeg" and 1 or -1),0,0)
    end
   end
   end
   if u.model:GetAttribute("PrestigeDesign") and time>=(u.nextEnergy or 0) then u.nextEnergy=time+.08;require(game.ReplicatedStorage.EpicBossBattle.PrestigeEnergy).Pulse(u.model,time+u.phase,reduced,(workspace.CurrentCamera.CFrame.Position-u.cf.Position).Magnitude<150) end
   u.wasMoving=moving
  end
 end
 if self.boss then
  local attackTime=self.attackStarted and os.clock()-self.attackStarted or 10
  local windup=self.attackDuration or 2.1
  local lift=attackTime<windup and math.sin(math.min(1,attackTime/(windup*.67))*math.pi/2)*1.65 or attackTime<windup+.3 and (1-(attackTime-windup)/.3)*1.65 or 0
  local targetYaw=(self.anchor:GetAttribute("FacingYaw") or 0)+(self.anchor:GetAttribute("PatrolYaw") or 0)
  local difference=(targetYaw-self.bossYaw+math.pi)%(2*math.pi)-math.pi
  self.bossYaw+=difference*math.min(1,dt*1.8)
  local previous=self.bossPosition or self.anchor.Position
  self.bossPosition=previous:Lerp(self.anchor.Position,1-math.exp(-dt*9))
  local moving=(self.bossPosition-previous).Magnitude>dt*.1
  local landing=math.clamp(((self.anchor:GetAttribute("LandingAt") or 0)-workspace:GetServerTimeNow())/2.8,0,1)
  local cf=CFrame.new(self.bossPosition+Vector3.new(0,landing>0 and 230*(1-(1-landing)^2) or reduced and 0 or math.sin(time*1.8)*.22,0))*CFrame.Angles(0,self.bossYaw+(reduced and 0 or math.sin(time*.12)*.08),0)
  self.boss:PivotTo(cf)
  local scale=C.BossScale(self.bossWave)
  self:BossLighting(cf.Position,scale)
  for p,base in pairs(self.bossParts) do
   if p.Name=="EyeSlit" or p.Name=="ReactorCore" then p.Transparency=reduced and .12 or .12+math.sin(time*3)*.12 end
   local leg=p:GetAttribute("BossLegSide")
   if leg then
    local hip=CFrame.new(leg*7*scale,26*scale,0)
    p.CFrame=cf*hip*CFrame.Angles(moving and math.sin(time*2.4)*.18*leg or 0,0,0)*hip:Inverse()*base
   end
   local side=p:GetAttribute("ArmSide")
   if side then
    local shoulder=CFrame.new(side*(p:GetAttribute("ShoulderWidth") or 12*scale),p:GetAttribute("ShoulderHeight") or 46*scale,0)
    local pitch,roll=lift,0
    if self.attackKind=="pulse" then pitch=lift*.25;roll=-side*lift*.65
    elseif self.attackKind=="barrage" then pitch=lift*.65;roll=-side*lift*.2
    elseif self.attackKind=="lance" then pitch=side>0 and lift*.9 or lift*.2;roll=side<0 and lift*.15 or 0 end
    p.CFrame=cf*shoulder*CFrame.Angles(pitch,0,roll+(reduced and 0 or side*math.sin(time*1.8)*.02))*shoulder:Inverse()*base
   end
  end
 end
 local decorTick=math.floor(time*(game:GetService("UserInputService").TouchEnabled and 20 or 60))
 if decorTick~=self.lastDecorTick then
 self.lastDecorTick=decorTick
 for model,parts in pairs(self.machines) do
  if not model.Parent then self.machines[model]=nil elseif (workspace.CurrentCamera.CFrame.Position-model:GetPivot().Position).Magnitude<190 then
   for _,a in ipairs(parts) do
    if a.part.Parent then
     local status=model:GetAttribute("Status")
     local active=status=="ASSEMBLING" or status=="PROCESSING" or a.part.Name=="Radar"
     if reduced or not active then a.part.CFrame=a.cf
     elseif a.part.Name=="Radar" then a.part.CFrame=a.cf*CFrame.Angles(0,time*.6,0)
     elseif a.part.Name=="Hoist" then a.part.CFrame=a.cf*CFrame.new(math.sin(time*.8)*4,0,0)
     else a.part.CFrame=a.cf*CFrame.new(0,math.sin(time*2.5)*1.2,0) end
    end
   end
  end
 end
 for _,tread in pairs(self.treads) do
  if tread.part.Parent and (workspace.CurrentCamera.CFrame.Position-tread.cf.Position).Magnitude<190 then
   local active=tread.plot.Built:FindFirstChild("intake")~=nil
   tread.part.CFrame=tread.cf+tread.direction*(not reduced and active and (time*8)%2 or 0)
  end
 end
 end -- Decorative machinery is budgeted separately from combat presentation.
 for i=#self.cargo,1,-1 do
  local c=self.cargo[i];local elapsed=time-c.start
  if elapsed>=c.duration or (c.destination and not c.plot.Built:FindFirstChild(c.destination)) then
   c.model:Destroy();table.remove(self.cargo,i)
   if c.consume then self:Flash(c.points[#c.points],c.color,2,.2) end
  elseif elapsed>=c.dropTime then
   if c.physics then c.physics=false;c.model.PrimaryPart.Anchored=true;c.model.PrimaryPart.CanCollide=false end
   local remaining=c.distance*math.clamp((elapsed-c.dropTime)/math.max(.01,c.duration-c.dropTime),0,1)
   for point=2,#c.points do
    local a,b=c.points[point-1],c.points[point];local length=(b-a).Magnitude
    if remaining<=length then c.model:PivotTo(CFrame.new(a:Lerp(b,remaining/math.max(.001,length)))*CFrame.Angles(elapsed*14,0,elapsed*9));break end
    remaining-=length
   end
  end
 end

end
return V
