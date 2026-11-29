-- The same geometry drives visible warnings and authoritative hit checks.
local A={}
function A.Contains(zone,position)
 local delta=Vector3.new(position.X-zone.position.X,0,position.Z-zone.position.Z)
 if zone.shape=="lane" then
  local forward=Vector3.new(math.sin(zone.angle),0,math.cos(zone.angle))
  local right=Vector3.new(forward.Z,0,-forward.X)
  return math.abs(delta:Dot(right))<=zone.width/2 and math.abs(delta:Dot(forward))<=zone.length/2
 end
 return delta.Magnitude<=zone.radius and delta.Magnitude>=(zone.innerRadius or 0)
end
function A.Plan(kind,sequence,candidates,enraged)
 local zones={};local duration=2.1;local message
 if kind=="shockwave" and sequence%3==0 then kind="barrage" end
 if kind=="shockwave" then
  zones={{position=Vector3.zero,radius=94,jumpable=true}}
  message="SEISMIC SLAM — JUMP AT IMPACT OR CLEAR THE ARENA"
 elseif kind=="barrage" then
  local count=enraged and 4 or 3
  for i=1,count do
   local target=candidates[(sequence+i-2)%math.max(1,#candidates)+1]
   local angle=(sequence*.73+i*math.pi*2/count)
   local position=target and Vector3.new(target.X,0,target.Z) or Vector3.new(math.sin(angle)*54,0,math.cos(angle)*54)
   local duplicate=false
   for _,zone in ipairs(zones) do if (zone.position-position).Magnitude<24 then duplicate=true end end
   if duplicate then position=Vector3.new(math.sin(angle)*60,0,math.cos(angle)*60) end
   table.insert(zones,{position=position,radius=18})
  end
  message="MISSILE BARRAGE — LEAVE THE MARKED IMPACT ZONES"
 elseif kind=="pulse" then
  duration=2.5
  if sequence%2==1 then
   zones={{position=Vector3.zero,radius=92,innerRadius=44}}
   message="ION SURGE — MOVE INSIDE THE INNER SAFE RING"
  else
   zones={{position=Vector3.zero,radius=55}}
   message="REACTOR DISCHARGE — MOVE AWAY FROM THE CORE"
  end
 else
  duration=2.4
  local angle=sequence*math.pi/7
  for i=0,1 do table.insert(zones,{position=Vector3.zero,shape="lane",angle=angle+i*math.pi/2,width=enraged and 16 or 12,length=184}) end
  message="VOID LANCES — CLEAR THE CROSSED FIRING LANES"
 end
 return {kind=kind,zones=zones,duration=duration,message=message,position=Vector3.zero}
end
function A.Phase(kind,stage,sequence,candidates)
 local attack
 if kind=="shockwave" then
  attack=A.Plan(stage==2 and "lance" or "barrage",sequence,candidates,true)
  attack.phaseName=stage==2 and "SEISMIC RUPTURE" or "WARHEAD STORM"
 elseif kind=="barrage" then
  attack=A.Plan(stage==2 and "barrage" or "lance",sequence,candidates,true)
  attack.phaseName=stage==2 and "SATURATION BARRAGE" or "SIEGE CROSSFIRE"
 elseif kind=="pulse" then
  attack=A.Plan(stage==2 and "pulse" or "barrage",1,candidates,true)
  attack.phaseName=stage==2 and "REACTOR OVERDRIVE" or "ION BOMBARDMENT"
 else
  attack=A.Plan("lance",sequence+stage,candidates,true)
  attack.phaseName=stage==2 and "CROSS CLEAVE" or "EXECUTION CROSS"
  attack.damageMultiplier=stage==2 and 3.5 or 4
  for _,zone in ipairs(attack.zones) do zone.width=stage==2 and 16 or 14 end
 end
 if attack.kind=="barrage" then
  for i=1,2 do local a=sequence+i*2.1;table.insert(attack.zones,{position=Vector3.new(math.sin(a)*65,0,math.cos(a)*65),radius=16}) end
 end
 attack.duration=3;attack.phase=stage
 return attack
end
return A
