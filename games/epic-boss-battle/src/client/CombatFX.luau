local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local FX={};FX.__index=FX
function FX.new(parent,hud)
 local self=setmetatable({parent=parent,hud=hud,markers={},cursor=0,shake=0,lastExplosion=0},FX)
 local gui=Instance.new("ScreenGui");gui.Name="DamageHitmarkers";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=3;gui.Parent=Players.LocalPlayer.PlayerGui;self.gui=gui
 for i=1,36 do
  local marker=Instance.new("Frame");marker.Name="Hitmarker";marker.Size=UDim2.fromOffset(24,24);marker.AnchorPoint=Vector2.new(.5,.5);marker.BackgroundTransparency=1;marker.Visible=false;marker.Parent=gui
  for j=0,3 do
   local line=Instance.new("Frame");line.Name="Stroke";line.Size=UDim2.fromOffset(8,2);line.AnchorPoint=Vector2.new(.5,.5);line.Position=UDim2.fromOffset(12+math.cos(math.pi/4+j*math.pi/2)*8,12+math.sin(math.pi/4+j*math.pi/2)*8);line.Rotation=45+j*90;line.BorderSizePixel=0;line.Parent=marker
  end
  local number=Instance.new("TextLabel");number.Name="Damage";number.BackgroundTransparency=1;number.Size=UDim2.fromOffset(110,24);number.Position=UDim2.fromOffset(-43,-26);number.Font=Enum.Font.GothamBold;number.TextSize=16;number.TextStrokeTransparency=.25;number.Parent=marker
  table.insert(self.markers,{frame=marker,label=number,expires=0})
 end
 Run:BindToRenderStep("FoundryCombatFX",Enum.RenderPriority.Camera.Value+1,function(dt)
  local now=os.clock();local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
  local hidden=self.hud.briefing.frame.Visible or self.hud.armory.Visible or self.hud.guide.Visible or self.hud.production.frame.Visible or self.hud.intel.frame.Visible;local camera=workspace.CurrentCamera
  for _,m in ipairs(self.markers) do
   if now<m.expires and not hidden then
    local p,visible=camera:WorldToViewportPoint(m.position+Vector3.new(0,(now-m.started)*(reduced and 0 or 5),0));m.frame.Visible=visible;m.frame.Position=UDim2.fromOffset(p.X,p.Y)
    local alpha=math.clamp((m.expires-now)/.15,0,1);m.label.TextTransparency=1-alpha
    for _,line in ipairs(m.frame:GetChildren()) do if line:IsA("Frame") then line.BackgroundTransparency=1-alpha end end
   else m.frame.Visible=false end
  end
  self.shake=math.max(0,self.shake-dt*3)
  if not reduced and not hidden and self.shake>0 then camera.CFrame*=CFrame.Angles(math.sin(now*47)*self.shake*.003,math.cos(now*39)*self.shake*.003,0) end
 end)
 return self
end
function FX:Hit(d)
 self.cursor=self.cursor%#self.markers+1;local marker=self.markers[self.cursor]
 local color=d.critical and Color3.fromRGB(255,91,161) or (C.DamageTypes[d.damageType] or C.DamageTypes.kinetic).color
 marker.position=d.position+Vector3.new(math.random(-7,7),math.random(-5,6),math.random(-3,3));marker.started=os.clock();marker.expires=marker.started+.5
 marker.label.Text=(d.critical and "CRIT! " or "")..tostring(d.damage);marker.label.TextSize=d.critical and 20 or 16;marker.label.Size=UDim2.fromOffset(d.critical and 156 or 110,26);marker.label.Position=UDim2.fromOffset(d.critical and -66 or -43,-26);marker.label.TextColor3=color;marker.label.Visible=d.owner==Players.LocalPlayer.UserId
 for _,line in ipairs(marker.frame:GetChildren()) do if line:IsA("Frame") then line.BackgroundColor3=color end end
 self.gui:SetAttribute("HitsShown",(self.gui:GetAttribute("HitsShown") or 0)+1)
 if d.tick then self:Burst(d.position,color,4,false) end
end
function FX:Burst(position,color,size,heavy)
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 if heavy and os.clock()-self.lastExplosion<.07 then return end
 if heavy then self.lastExplosion=os.clock() end
 local host=M.Glow(self.parent,"CombatDetonation",Vector3.one*.5,CFrame.new(position),color);host.Shape=Enum.PartType.Ball;host.CanQuery=false;host.CanTouch=false
 Tween:Create(host,TweenInfo.new(heavy and .55 or .22),{Size=Vector3.one*size,Transparency=1}):Play()
 local spark=Instance.new("ParticleEmitter");spark.Name="ImpactSparks";spark.Texture="rbxasset://textures/particles/sparkles_main.dds";spark.Color=ColorSequence.new(color,Color3.fromRGB(255,249,215));spark.LightEmission=1;spark.Lifetime=NumberRange.new(.15,.5);spark.Speed=NumberRange.new(heavy and 18 or 8,heavy and 45 or 18);spark.SpreadAngle=Vector2.new(180,180);spark.Drag=5;spark.Rate=0;spark.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,heavy and .8 or .35),NumberSequenceKeypoint.new(1,0)});spark.Parent=host;spark:Emit(reduced and 3 or heavy and 24 or 7)
 if heavy then
  local light=Instance.new("PointLight");light.Color=color;light.Range=size*3;light.Brightness=3;light.Parent=host;Tween:Create(light,TweenInfo.new(.35),{Brightness=0}):Play()
  if not reduced then
   for i=1,7 do
    local shard=M.Glow(self.parent,"BlastFragment",Vector3.new(.4,.4,1.8),CFrame.new(position)*CFrame.Angles(math.random()*6,math.random()*6,0),color);shard.CanQuery=false
    Tween:Create(shard,TweenInfo.new(.45),{Position=position+Vector3.new(math.random(-12,12),math.random(2,15),math.random(-12,12)),Transparency=1}):Play();Debris:AddItem(shard,.5)
   end
   local smoke=Instance.new("ParticleEmitter");smoke.Texture="rbxasset://textures/particles/explosion01_smoke_main.dds";smoke.Color=ColorSequence.new(Color3.fromRGB(65,58,69));smoke.Lifetime=NumberRange.new(.6,1.2);smoke.Speed=NumberRange.new(3,9);smoke.SpreadAngle=Vector2.new(180,180);smoke.Rate=0;smoke.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.25),NumberSequenceKeypoint.new(1,size*.8)});smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,1)});smoke.Parent=host;smoke:Emit(5)
  end
  local c=Players.LocalPlayer.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
  if root then self.shake=math.max(self.shake,math.clamp(1-(root.Position-position).Magnitude/140,0,1)*(size/10)) end
 end
 Debris:AddItem(host,1.4)
end
function FX:ShockRing(position,color,radius,duration)
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 local count=reduced and 12 or 24
 for i=1,count do
  local angle=i*math.pi*2/count;local dir=Vector3.new(math.sin(angle),0,math.cos(angle))
  local p=M.Glow(self.parent,"PressureWave",Vector3.new(1,.35,.5),CFrame.new(position+dir*2)*CFrame.Angles(0,angle,0),color);p.CanQuery=false
  Tween:Create(p,TweenInfo.new(duration,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{CFrame=CFrame.new(position+dir*radius)*CFrame.Angles(0,angle,0),Size=Vector3.new(radius*6.4/count,reduced and .35 or 1.5,.2),Transparency=1}):Play();Debris:AddItem(p,duration+.1)
 end
end
function FX:Projectile(from,to,color,duration,arc,onImpact)
 local p=M.Glow(self.parent,"EnergyProjectile",Vector3.one*1.1,CFrame.new(from),color);p.Shape=Enum.PartType.Ball;p.CanQuery=false
 local a=Instance.new("Attachment",p);a.Position=Vector3.new(0,.45,0)
 local b=Instance.new("Attachment",p);b.Position=Vector3.new(0,-.45,0)
 local trail=Instance.new("Trail");trail.Attachment0=a;trail.Attachment1=b;trail.Lifetime=.22;trail.Color=ColorSequence.new(Color3.new(1,1,1),color);trail.LightEmission=1;trail.Transparency=NumberSequence.new(0,1);trail.Parent=p
 local t=Instance.new("NumberValue");t.Parent=p
 local connection=t.Changed:Connect(function(alpha) p.Position=from:Lerp(to,alpha)+Vector3.new(0,math.sin(alpha*math.pi)*(arc or 0),0) end)
 local tween=Tween:Create(t,TweenInfo.new(duration,Enum.EasingStyle.Linear),{Value=1})
 tween.Completed:Connect(function() connection:Disconnect();p.Transparency=1;if onImpact then onImpact() end;Debris:AddItem(p,.3) end);tween:Play();Debris:AddItem(p,duration+.5)
end
function FX:Charge(d)
 local color=d.color;local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 local point=(d.position or Vector3.zero)+Vector3.new(0,34,0)
 local core=M.Glow(self.parent,"BossCharge",Vector3.one*2,CFrame.new(point),color);core.Shape=Enum.PartType.Ball;core.CanQuery=false;core.Transparency=.5
 Tween:Create(core,TweenInfo.new(d.duration),{Size=Vector3.one*(reduced and 5 or 12),Transparency=.8}):Play();Debris:AddItem(core,d.duration)
 if d.kind=="barrage" then
  for _,zone in ipairs(d.zones) do
   task.delay(math.max(0,d.duration-.7),function() self:Projectile(point+Vector3.new(0,15,0),zone.position+Vector3.new(0,2,0),color,.7,35) end)
  end
 elseif not reduced then
  for i=1,8 do
   local angle=i*math.pi/4;local from=point+Vector3.new(math.sin(angle)*22,math.cos(angle)*18,math.cos(angle)*9)
   self:Projectile(from,point,color,d.duration,2)
  end
 end
end
function FX:BossImpact(d)
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 for _,zone in ipairs(d.zones) do
  local point=zone.position+Vector3.new(0,3,0)
  self:Burst(point,d.color,d.kind=="barrage" and 32 or 23,true)
  self:ShockRing(point,d.color,zone.radius or zone.width*2,.85)
 end
 if not reduced then
  local c=Players.LocalPlayer.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
  if root and root.Position.Magnitude<150 then self.shake=math.max(self.shake,1.4) end
  if d.kind=="shockwave" then
   for i=1,16 do
    local angle=i*math.pi/8;local radius=24+(i%3)*19;local point=d.position+Vector3.new(math.sin(angle)*radius,1.3,math.cos(angle)*radius)
    local rock=M.Part(self.parent,"SeismicDebris",Vector3.new(3,1.5,4),CFrame.new(point)*CFrame.Angles(0,angle,.2),Color3.fromRGB(59,65,77),Enum.Material.Slate);rock.CanCollide=false;rock.CanQuery=false
    Tween:Create(rock,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=point+Vector3.new(0,5+(i%3)*3,0),Transparency=.2}):Play()
    task.delay(.4,function() if rock.Parent then Tween:Create(rock,TweenInfo.new(.6),{Position=point,Transparency=1}):Play() end end);Debris:AddItem(rock,1.1)
   end
  end
 end
end
function FX:Shot(d)
 local unit=C.UnitById[d.kind];local kind=unit and unit.damageType or "kinetic";local color=C.DamageTypes[kind].color
 local heavy=kind=="explosive" or kind=="plasma" or kind=="ion"
 self:Burst(d.from,color,heavy and 4 or 1.5,false)
 if kind=="explosive" or kind=="plasma" then
  self:Projectile(d.from,d.to,color,kind=="explosive" and .32 or .2,kind=="explosive" and 9 or 0,function()
   self:Burst(d.to,color,kind=="explosive" and 19 or 13,true)
   if os.clock()-(self.lastRing or 0)>.3 then self.lastRing=os.clock();self:ShockRing(d.to,color,kind=="explosive" and 12 or 8,.55) end
  end)
 else
  local beam=M.Beam(self.parent,"Tracer_"..kind,d.from,d.to,kind=="ion" and .9 or kind=="thermal" and .23 or .15,color,Enum.Material.Neon);beam.CanCollide=false;beam.CanQuery=false
  Tween:Create(beam,TweenInfo.new(kind=="ion" and .32 or .14),{Transparency=1}):Play();Debris:AddItem(beam,.35)
  self:Burst(d.to,color,kind=="ion" and 10 or kind=="thermal" and 5 or 3,heavy)
  if kind=="ion" then
   for i=1,4 do
    local a=d.to+Vector3.new(math.random(-12,12),math.random(-12,12),math.random(-7,7))
    local arc=M.Beam(self.parent,"IonArc",d.to,a,.25,color,Enum.Material.Neon);arc.CanCollide=false;arc.CanQuery=false
    Tween:Create(arc,TweenInfo.new(.3),{Transparency=1}):Play();Debris:AddItem(arc,.35)
   end
  end
 end
end
function FX:NuclearImpact(position)
 local reduced=self.hud.data and self.hud.data.profile.settings.reducedMotion
 local gold=Color3.fromRGB(255,204,97)
 local fire=M.Glow(self.parent,"NuclearFireball",Vector3.one*5,CFrame.new(position),gold);fire.Shape=Enum.PartType.Ball;fire.CanQuery=false;fire.Transparency=.2
 Tween:Create(fire,TweenInfo.new(1.6),{Size=Vector3.one*(reduced and 100 or 180),Transparency=1}):Play();Debris:AddItem(fire,1.7)
 local light=Instance.new("PointLight");light.Name="NuclearGlow";light.Color=gold;light.Range=60;light.Brightness=reduced and 2 or 5;light.Shadows=false;light.Parent=fire
 Tween:Create(light,TweenInfo.new(1.5),{Brightness=0}):Play()
 self:Burst(position,gold,reduced and 32 or 95,true)
 self:ShockRing(Vector3.new(position.X,2,position.Z),gold,reduced and 125 or 165,2.2)
 if not reduced then
  for i=1,14 do
   local cap=i>5;local a=i*math.pi*2/9;local offset=cap and Vector3.new(math.sin(a)*38,90+math.random()*14,math.cos(a)*38) or Vector3.new(0,i*16,0)
   local cloud=M.Part(self.parent,"NuclearCloud",Vector3.one*(cap and 38 or 22),CFrame.new(position+offset),Color3.fromRGB(98,84,74),Enum.Material.SmoothPlastic);cloud.Shape=Enum.PartType.Ball;cloud.CanCollide=false;cloud.CanQuery=false;cloud.CanTouch=false;cloud.Transparency=.25
   Tween:Create(cloud,TweenInfo.new(6),{CFrame=cloud.CFrame+Vector3.new(0,32,0),Size=cloud.Size*1.8,Transparency=1}):Play();Debris:AddItem(cloud,6.1)
  end
  self.shake=math.max(self.shake,.8)
 end
end
function FX:Support(kind,d)
 local def=C.SupportById[d.id];if not def then return end
 local color=d.weapon=="minigun" and Color3.fromRGB(255,239,115) or C.DamageTypes[d.damageType or def.damageType].color
 if kind=="supportCharge" then
  if d.id=="ion" then
   local charge=M.Glow(self.parent,"IonCapacitorCharge",Vector3.one,CFrame.new(d.from),color);charge.Shape=Enum.PartType.Ball;charge.CanQuery=false
   Tween:Create(charge,TweenInfo.new(d.duration),{Size=Vector3.one*8,Transparency=.75}):Play();Debris:AddItem(charge,d.duration)
  end
 elseif kind=="supportShot" then
  if d.id=="nuke" then
   local bomb=M.Model(self.parent,"FallingNuke")
   local body=M.Part(bomb,"Warhead",Vector3.new(2.5,6,2.5),CFrame.new(d.from),M.Palette.gold);body.CanCollide=false;body.CanQuery=false
   local fin=M.Part(bomb,"TailFins",Vector3.new(5,1,5),CFrame.new(d.from+Vector3.new(0,2,0)),M.Palette.dark);fin.CanCollide=false;fin.CanQuery=false
   Tween:Create(body,TweenInfo.new(d.travel,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=d.to}):Play()
   Tween:Create(fin,TweenInfo.new(d.travel,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=d.to+Vector3.new(0,2,0)}):Play();Debris:AddItem(bomb,d.travel)
   return
  end
  if d.weapon=="minigun" then
   local beam=M.Beam(self.parent,"GunshipMinigunTracer",d.from,d.to,.18,color,Enum.Material.Neon);beam.CanCollide=false;beam.CanQuery=false
   Tween:Create(beam,TweenInfo.new(.12),{Transparency=1}):Play();Debris:AddItem(beam,.15);self:Burst(d.from,color,2,false);return
  end
  self:Burst(d.from,color,d.id=="ion" and 8 or 4,false)
  if d.id=="missiles" or d.id=="air" then self:Projectile(d.from,d.to,color,d.travel,d.weapon=="rocket" and 20 or d.id=="air" and 0 or 45)
  else
   local beam=M.Beam(self.parent,d.id=="ion" and "FactoryIonBeam" or "TurretTracer",d.from,d.to,d.id=="ion" and 2.6 or .24,color,Enum.Material.Neon);beam.CanCollide=false;beam.CanQuery=false
   Tween:Create(beam,TweenInfo.new(d.id=="ion" and .65 or .13),{Transparency=1}):Play();Debris:AddItem(beam,.7)
   if d.id=="ion" then self:ShockRing(d.from,color,15,.7) end
  end
 else
  if d.id=="nuke" then self:NuclearImpact(d.to);return end
  if d.weapon=="minigun" then self:Burst(d.to,color,3,false);return end
  self:Burst(d.to,color,d.id=="ion" and 34 or d.id=="missiles" and 22 or 5,d.id~="turret")
  if d.id~="turret" then self:ShockRing(d.to,color,d.id=="ion" and 32 or 16,.7) end
 end
end
function FX:PersonalShot(d)
 if d.weapon=="rocket" then
  local color=C.DamageTypes.explosive.color;self:Burst(d.from,color,4,false)
  self:Projectile(d.from,d.to,color,d.travel,8,function() self:Burst(d.to,color,20,true);self:ShockRing(d.to,color,13,.5) end)
 else self:Shot({from=d.from,to=d.to,kind=d.weapon=="ion" and "rail" or "rifle"}) end
end
return FX
