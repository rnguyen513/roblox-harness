-- Local visual energy only: bounded particles, one light and short arc segments per unit.
local E={}
function E.Unit(M,model,def)
 local color=def.color;local cf,size=model:GetBoundingBox();local center=cf.Position
 local radius=math.max(size.X,size.Z)*.47;local y=math.max(1.2,size.Y*.45)
 local effects=M.Model(model,"PrestigeEnergy")
 local function line(name,a,b,width)
  local p=M.Beam(effects,name,a,b,width,color,Enum.Material.Neon);p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;return p
 end
 -- Broken energy halos leave the unit's silhouette visible, including in UI previews.
 for i=0,7 do
  local a=i*math.pi/4;local b=a+math.pi/6
  line("EnergyHalo",Vector3.new(math.cos(a)*radius,y,math.sin(a)*radius),Vector3.new(math.cos(b)*radius,y,math.sin(b)*radius),.13)
 end
 for _,side in ipairs({-1,1}) do
  local a=Vector3.new(side*radius*.6,y*.6,0);local b=Vector3.new(side*radius*.9,y+1,.3)
  local c=Vector3.new(side*radius*.55,y+1.6,-.4);local d=Vector3.new(side*radius*.72,math.min(size.Y+.5,y+3),0)
  line("ElectricArc",a,b,.12);line("ElectricArc",b,c,.12);line("ElectricArc",c,d,.12)
 end
 local core=model:FindFirstChild("Muzzle") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
 local emitter=Instance.new("ParticleEmitter");emitter.Name="PrestigeAura";emitter.Texture="rbxasset://textures/particles/sparkles_main.dds";emitter.Color=ColorSequence.new(color,color:Lerp(Color3.new(1,1,1),.6));emitter.LightEmission=1;emitter.Rate=7;emitter.Lifetime=NumberRange.new(.35,.7);emitter.Speed=NumberRange.new(.7,2);emitter.SpreadAngle=Vector2.new(180,180);emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.28),NumberSequenceKeypoint.new(.3,.5),NumberSequenceKeypoint.new(1,0)});emitter.Parent=core
 local light=Instance.new("PointLight");light.Name="PrestigeReactorLight";light.Color=color;light.Brightness=.7;light.Range=12;light.Shadows=false;light.Parent=core
 for _,side in ipairs({-1,1}) do
  local a=Instance.new("Attachment");a.Name="EnergyWake";a.Position=Vector3.new(side*.4,0,.3);a.Parent=core
  local b=Instance.new("Attachment");b.Position=a.Position+Vector3.new(0,.65,0);b.Parent=core
  local trail=Instance.new("Trail");trail.Name="ReactorTrail";trail.Attachment0=a;trail.Attachment1=b;trail.Color=ColorSequence.new(color);trail.LightEmission=1;trail.Lifetime=.22;trail.MinLength=.2;trail.Transparency=NumberSequence.new(.4,1);trail.Parent=core
 end
 model:SetAttribute("EnergyColor",color)
end
function E.Pulse(model,time,reduced,near)
 local folder=model:FindFirstChild("PrestigeEnergy");if not folder then return end
 local pulse=reduced and .15 or .12+.22*(.5+.5*math.sin(time*3))
 for _,p in ipairs(folder:GetChildren()) do if p:IsA("BasePart") then p.Transparency=p.Name=="ElectricArc" and (reduced and .2 or .1+.5*(.5+.5*math.sin(time*7+p.Position.X))) or pulse end end
 local core=model:FindFirstChild("Muzzle")
 if core then
  local aura=core:FindFirstChild("PrestigeAura");if aura then aura.Enabled=near and not reduced end
  local light=core:FindFirstChild("PrestigeReactorLight");if light then light.Enabled=near;light.Brightness=reduced and .6 or .6+.25*math.sin(time*3) end
  for _,t in ipairs(core:GetChildren()) do if t:IsA("Trail") then t.Enabled=near and not reduced end end
 end
end
return E
