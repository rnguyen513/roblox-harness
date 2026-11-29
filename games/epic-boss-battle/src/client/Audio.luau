local Players=game:GetService("Players")
local SoundService=game:GetService("SoundService")
local Debris=game:GetService("Debris")
local ContentProvider=game:GetService("ContentProvider")
local A={};A.__index=A
A.Sounds={roar="rbxassetid://9113980319",growl="rbxassetid://9125467848",snarl="rbxassetid://9125475724",laugh="rbxassetid://9116239118",air="rbxassetid://9125727985",metal="rbxassetid://9116673678",step="rbxassetid://9125818616",missile="rbxassetid://717392973",charge="rbxassetid://98696574760386",shot="rbxassetid://135695524548843",alarm="rbxassetid://90279464325430",blast="rbxasset://sounds/impact_explosion_03.mp3"}
function A.new(hud,world)
 local self=setmetatable({hud=hud,world=world,lastShot=0,nextBossVoice=os.clock()+20,loops={},voices={},bossVoices={}},A)
 local group=Instance.new("SoundGroup");group.Name="FoundryAudio";group.Volume=0;group.Parent=SoundService;self.group=group
 local bossGroup=Instance.new("SoundGroup");bossGroup.Name="FoundryBossAudio";bossGroup.Volume=0;bossGroup.Parent=SoundService;self.bossGroup=bossGroup
 task.spawn(function() local ids={};for _,id in pairs(A.Sounds) do table.insert(ids,id) end;pcall(function() ContentProvider:PreloadAsync(ids) end) end)
 for _,plot in ipairs(world.Factories:GetChildren()) do
  local sound=Instance.new("Sound");sound.Name="FactoryAmbience";sound.SoundId="rbxassetid://9112838943";sound.Looped=true;sound.Volume=.08
  sound.RollOffMinDistance=12;sound.RollOffMaxDistance=105;sound.RollOffMode=Enum.RollOffMode.InverseTapered;sound.SoundGroup=group;sound.Parent=plot.Deck;sound:Play()
  table.insert(self.loops,{sound=sound,plot=plot})
 end
 return self
end
function A:Step()
 local settings=self.hud.data and self.hud.data.profile.settings
 self.group.Volume=settings and settings.sound and .7 or 0
 self.bossGroup.Volume=settings and settings.sound and 1 or 0
 for _,entry in ipairs(self.loops) do entry.sound.Volume=#entry.plot.Built:GetChildren()>0 and .22 or .04 end
 local boss=self.world.BossAnchor
 if self.bossVocal and self.bossVocal.Parent and boss:GetAttribute("Alive") then self.bossVocal.Parent.Position=boss.Position+Vector3.new(0,30,0) end
 if os.clock()>self.nextBossVoice and boss:GetAttribute("Alive") and not boss:GetAttribute("LandingAt") then self:BossVoice("idle",boss.Position+Vector3.new(0,30,0)) end
end
function A:OneShot(position,id,volume,pitch,range,isBoss)
 if self.group.Volume==0 then return end
 range=isBoss and math.max(range or 360,460) or range or 165
 local c=Players.LocalPlayer.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root or (root.Position-position).Magnitude>range then return end
 local pool=isBoss and self.bossVoices or self.voices
 for i=#pool,1,-1 do if not pool[i].Parent then table.remove(pool,i) end end
 if #pool>=(isBoss and 12 or 48) then table.remove(pool,1):Destroy() end
 local anchor=Instance.new("Part");anchor.Name="SoundEmitter";anchor.Size=Vector3.one*.1;anchor.Transparency=1;anchor.Anchored=true;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.Position=position;anchor.Parent=self.world.Effects
 local sound=Instance.new("Sound");sound.Name="CombatCue";sound.SoundId=id;sound.Volume=volume;sound.PlaybackSpeed=pitch or 1;sound.RollOffMinDistance=isBoss and 140 or range>200 and 55 or 8;sound.RollOffMaxDistance=isBoss and math.max(range,460) or range;sound.RollOffMode=isBoss and Enum.RollOffMode.Linear or Enum.RollOffMode.InverseTapered;sound.SoundGroup=isBoss and self.bossGroup or self.group;sound.Parent=anchor
 sound.Ended:Once(function() if anchor.Parent then anchor:Destroy() end end);sound:Play();table.insert(pool,anchor);Debris:AddItem(anchor,10)
 return sound
end
function A:BossCue(position,id,volume,pitch,range)
 return self:OneShot(position,id,volume*1.2,pitch,range,true)
end
-- Sparse, spatial creature voices with a different register/effect for each boss.
function A:BossVoice(event,position)
 local now=os.clock();local priority=event=="landing" or event=="phase" or event=="defeat"
 if not priority and now<(self.nextBossVoice or 0) then return end
 if self.bossVocal and self.bossVocal.Parent then
  if not priority then return end
  self.bossVocal.Parent:Destroy()
 end
 local index=((self.world.BossAnchor:GetAttribute("Wave") or 1)-1)%4+1
 local pitch=({.72,.63,.87,.58})[index]
 local key=event=="landing" and "roar" or event=="defeat" and "roar" or event=="phase" and (index==4 and "laugh" or "roar") or index==3 and "snarl" or "growl"
 local sound=self:BossCue(position,A.Sounds[key],event=="idle" and .5 or .85,pitch*(event=="defeat" and .9 or 1),360)
 self.nextBossVoice=now+math.random(18,26)
 if not sound then return end
 sound.Name="BossVocal";sound:SetAttribute("VocalEvent",event);sound:SetAttribute("BossKind",index)
 local eq=Instance.new("EqualizerSoundEffect");eq.LowGain=4;eq.MidGain=-1;eq.HighGain=-5;eq.Parent=sound
 local distortion=Instance.new("DistortionSoundEffect");distortion.Level=index==1 and .16 or index==3 and .1 or .06;distortion.Parent=sound
 local reverb=Instance.new("ReverbSoundEffect");reverb.DecayTime=index==4 and 2 or 1.1;reverb.Density=.7;reverb.Diffusion=.8;reverb.DryLevel=0;reverb.WetLevel=-12;reverb.Parent=sound
 self.bossVocal=sound
 return sound
end
function A:Gunship(model)
 local sound=Instance.new("Sound");sound.Name="GunshipEngines";sound.SoundId=A.Sounds.air;sound.Looped=true;sound.Volume=.18;sound.PlaybackSpeed=.8;sound.RollOffMinDistance=80;sound.RollOffMaxDistance=400;sound.RollOffMode=Enum.RollOffMode.InverseTapered;sound.SoundGroup=self.group;sound.Parent=model.Fuselage;sound:Play()
end
function A:Effect(kind,data)
 local S=A.Sounds;local center=(data.position or Vector3.zero)+Vector3.new(0,12,0)
 if kind=="shot" then
  if os.clock()-self.lastShot<.14 then return end;self.lastShot=os.clock()
  self:OneShot(data.from,data.kind=="tank" and S.blast or S.shot,data.kind=="tank" and .2 or .12,data.kind=="tank" and 1.1 or data.kind=="rail" and .65 or 1)
 elseif kind=="personalShot" then
  local rocket=data.weapon=="rocket"
  self:OneShot(data.from,rocket and S.missile or S.shot,rocket and .45 or .24,data.weapon=="ion" and .7 or 1)
  if rocket then task.delay(data.travel,function() self:OneShot(data.to,S.blast,.5,.9,240) end) end
 elseif kind=="warning" then
  if math.random()<.35 then self:BossVoice("attack",center) end
  self:BossCue(center,S.alarm,.3,data.kind=="barrage" and .85 or 1.1,340)
  if data.kind=="shockwave" then self:BossCue(center,S.metal,.45,.55,320)
  elseif data.kind=="barrage" then
   for i=1,#data.zones do task.delay(math.max(0,data.duration-.7)+(i-1)*.045,function() self:BossCue(center+Vector3.new(0,28,0),S.missile,.48,.9+i*.035,350) end) end
  else self:BossCue(center,S.charge,.6,data.kind=="pulse" and .85 or 1.15,350) end
 elseif kind=="impact" then
  if data.kind=="shockwave" then
   self:BossCue(center,S.blast,.9,.5,360);self:BossCue(center,S.metal,.75,.65,340)
   task.delay(.18,function() self:BossCue(center,S.blast,.32,.75,320) end)
  elseif data.kind=="barrage" then
   for i,zone in ipairs(data.zones) do task.delay((i-1)*.065,function() self:BossCue(zone.position,S.blast,.65,.82+i*.06,330) end) end
  else
   self:BossCue(center,S.shot,.65,data.kind=="pulse" and .45 or .7,350);self:BossCue(center,S.blast,.45,1.35,330)
  end
 elseif kind=="bossPhase" then self:BossVoice("phase",center);self:BossCue(center,S.charge,.65,.65,350);self:BossCue(center,S.alarm,.35,.8,350)
 elseif kind=="bossStep" then self:BossCue(data.position,S.step,.42,.65,285)
 elseif kind=="supportCharge" then
  if data.id=="ion" then self:OneShot(data.from,S.charge,.6,.9,340) elseif data.id=="nuke" then self:BossCue(data.target or center,S.air,.75,.65,500);self:BossCue(data.target or center,S.alarm,.45,.55,500) end
 elseif kind=="supportShot" then
  if data.id=="nuke" then self:BossCue(data.to,S.missile,.5,.65,500);return end
  if data.weapon=="minigun" then self:OneShot(data.from,S.shot,.45,1.45,460);return end
  if data.weapon=="rocket" then self:OneShot(data.from,S.missile,.6,.9,460);return end
  self:OneShot(data.from,data.id=="missiles" and S.missile or data.id=="air" and S.blast or S.shot,data.id=="turret" and .26 or .6,data.id=="ion" and .5 or data.id=="air" and 1.5 or 1,350)
 elseif kind=="supportImpact" and data.id=="nuke" then self:BossCue(data.to,S.blast,1.2,.4,600);task.delay(.35,function() self:BossCue(data.to,S.metal,.6,.45,500) end)
 elseif kind=="supportImpact" and data.weapon~="minigun" and data.id~="turret" then self:OneShot(data.to,S.blast,data.id=="ion" and .8 or .5,data.id=="ion" and .65 or 1,340)
 elseif kind=="bossLanding" then
  self:BossVoice("landing",center)
  self:BossCue(center,S.blast,.95,.5,380);self:BossCue(center,S.metal,.8,.6,350)
 elseif kind=="arrival" then self:BossCue(center,S.missile,.5,.65,350)
 elseif kind=="defeat" then self:BossVoice("defeat",center);self:BossCue(center,S.blast,.8,.55,360)
 elseif kind=="build" then self:OneShot(data.position,"rbxasset://sounds/action_get_up.mp3",.25,.8) end
end
return A
