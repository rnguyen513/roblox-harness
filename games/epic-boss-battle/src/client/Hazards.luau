local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local H={}
local function glow(parent,name,size,cf,color,alpha)
 local p=M.Glow(parent,name,size,cf,color);p.CanQuery=false;p.CanTouch=false;p.Transparency=alpha or 0;return p
end
local function outline(parent,position,radius,color)
 for i=1,48 do
  local a=i*math.pi/24
  glow(parent,"WarningPerimeter",Vector3.new(radius*.13,.12,.32),CFrame.new(position+Vector3.new(math.sin(a)*radius,1.4,math.cos(a)*radius))*CFrame.Angles(0,a,0),color,.1)
 end
end
function H.Warning(parent,attack,reduced)
 local model=M.Model(parent,"AttackTelegraph");local color=attack.color
 for _,zone in ipairs(attack.zones) do
  local pos=zone.position+Vector3.new(0,1.3,0)
  if zone.shape=="lane" then
   local cf=CFrame.new(pos)*CFrame.Angles(0,zone.angle,0)
   glow(model,"LaneFill",Vector3.new(zone.width,.08,zone.length),cf,color,.8)
   for _,side in ipairs({-1,1}) do glow(model,"LaneBoundary",Vector3.new(.35,.15,zone.length),cf*CFrame.new(side*zone.width/2,0,0),color,.08) end
   for z=-zone.length/2,zone.length/2,8 do glow(model,"LaneChevron",Vector3.new(zone.width*.5,.16,.3),cf*CFrame.new(0,0,z)*CFrame.Angles(0,.35,0),color,.3) end
  elseif zone.innerRadius then
   local mid=(zone.radius+zone.innerRadius)/2;local depth=zone.radius-zone.innerRadius
   for i=1,48 do
    local a=i*math.pi/24
    glow(model,"IonField",Vector3.new(mid*.133,.08,depth),CFrame.new(pos+Vector3.new(math.sin(a)*mid,0,math.cos(a)*mid))*CFrame.Angles(0,a,0),color,.82)
   end
   outline(model,zone.position,zone.radius,color);outline(model,zone.position,zone.innerRadius,M.Palette.cyan)
  else
   local disk=M.Cylinder(model,"ImpactZone",Vector3.new(.08,zone.radius*2,zone.radius*2),CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2),color,Enum.Material.Neon)
   disk.CanCollide=false;disk.CanQuery=false;disk.Transparency=.83
   outline(model,zone.position,zone.radius,color)
   for _,a in ipairs({0,math.pi/2}) do glow(model,"TargetReticle",Vector3.new(.25,.15,math.min(zone.radius,8)),CFrame.new(pos)*CFrame.Angles(0,a,0),color,.05) end
  end
 end
 if not reduced then
  for _,p in ipairs(model:GetChildren()) do if p:IsA("BasePart") and p.Transparency<.4 then
   Tween:Create(p,TweenInfo.new(.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Transparency=.6}):Play()
  end end
 end
 Debris:AddItem(model,attack.duration+.08);return model
end
function H.Impact(parent,attack,reduced)
 local model=M.Model(parent,"BossImpact");local color=attack.color
 for _,zone in ipairs(attack.zones) do
  if zone.shape=="lane" then
   local p=glow(model,"VoidLance",Vector3.new(zone.width*.65,9,zone.length),CFrame.new(zone.position+Vector3.new(0,5,0))*CFrame.Angles(0,zone.angle,0),color,.35)
   Tween:Create(p,TweenInfo.new(.45),{Transparency=1,Size=Vector3.new(.1,1,zone.length)}):Play()
  elseif attack.kind=="barrage" then
   local target=zone.position+Vector3.new(0,2,0)
   local beam=M.Beam(model,"MissileTrail",target+Vector3.new(0,80,0),target,1.1,color,Enum.Material.Neon);beam.CanCollide=false;beam.CanQuery=false
   Tween:Create(beam,TweenInfo.new(.35),{Transparency=1}):Play()
   local fire=glow(model,"Detonation",Vector3.one*3,CFrame.new(target),color,.15);fire.Shape=Enum.PartType.Ball
   Tween:Create(fire,TweenInfo.new(.6),{Size=Vector3.one*(reduced and 9 or zone.radius*1.6),Transparency=1}):Play()
  else
   local radius=zone.innerRadius or 4
   for i=1,48 do
    local a=i*math.pi/24;local direction=Vector3.new(math.sin(a),0,math.cos(a))
    local p=glow(model,"ShockFront",Vector3.new(radius*.14,1.3,.35),CFrame.new(zone.position+direction*radius+Vector3.new(0,1.5,0))*CFrame.Angles(0,a,0),color,.1)
    Tween:Create(p,TweenInfo.new(.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CFrame=CFrame.new(zone.position+direction*zone.radius+Vector3.new(0,1.5,0))*CFrame.Angles(0,a,0),Size=Vector3.new(zone.radius*.14,reduced and 1.3 or 4,.3),Transparency=1}):Play()
   end
  end
 end
 Debris:AddItem(model,.75)
end
return H
