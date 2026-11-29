-- One spatial contract for architecture, prompts, guidance, NPCs and tests.
local L={}
L.Floor=1.1
L.Upper=19
L.Origins={Vector3.new(-110,0,-110),Vector3.new(110,0,-110),Vector3.new(-110,0,135),Vector3.new(110,0,135)}
L.Office=Vector3.new(-75,0,15)
L.Vault=Vector3.new(-75,0,-18)
L.Entry=Vector3.new(0,0,51)
L.Lift=Vector3.new(0,0,-63)
L.LiftLanding=Vector3.new(0,0,-56)
L.Concierge=Vector3.new(-17,0,39)
L.Stairs={bottom=Vector3.new(52,0,20),landing=Vector3.new(52,19,-21)}
-- Walkable footprint: a central hall, entrance pavilion and two unequal wings.
L.Zones={
 {name="Grand Hall",x1=-62,x2=62,z1=-70,z2=30},
 {name="Arrival Pavilion",x1=-30,x2=30,z1=30,z2=58},
 {name="Owner's Wing",x1=-88,x2=-62,z1=-70,z2=30},
 {name="Starlight Salon",x1=62,x2=88,z1=-70,z2=12},
}
L.Places={
 slots={x=-28,z=10,zone="Aurora Salon"},velvet={x=-28,z=-12,zone="Aurora Salon"},
 blackjack={x=28,z=10,zone="Card Salon"},roulette={x=28,z=-12,zone="Card Salon"},
 carpet={x=0,z=12,zone="Grand Atrium",px=8,pz=19},poker={x=-28,z=-36,zone="Card Club"},
 craps={x=28,z=-36,zone="Emerald Salon"},bar={x=74,z=-17,zone="Starlight Salon"},
 baccarat={x=-51,z=-48,y=19,zone="Upper Card Gallery"},lounge={x=51,z=-48,y=19,zone="Upper Lounge"},
 diamond={x=-51,z=-19,y=19,zone="Upper Gallery"},columns={x=0,z=-54,zone="Grand Atrium",px=-10,pz=-49},
 fountain={x=0,z=-18,zone="Grand Atrium",px=10,pz=-13},stage={x=74,z=-49,zone="Starlight Salon"},
 vip={x=23,z=-56,y=43,zone="Third-floor Sky Salon"},chandelier={x=0,z=-18,zone="Grand Atrium",px=-10,pz=-13},
 garden={x=-75,z=-53,zone="Conservatory"},penthouse={x=-23,z=-56,y=63,zone="Fourth-floor Private Reserve"},
 marquee={x=0,z=53,zone="Arrival Pavilion",px=12,pz=48},crown={x=0,z=-53,zone="Fourth-floor Crown Gallery",py=63,px=0,pz=-40},
}
function L.Contains(v)
 for _,r in ipairs(L.Zones) do if v.X>=r.x1 and v.X<=r.x2 and v.Z>=r.z1 and v.Z<=r.z2 and v.Y>=-3 and v.Y<88 then return true end end
 return false
end
function L.ItemPosition(item) return Vector3.new(item.x,L.Floor+(item.y or 0),item.z) end
function L.Interaction(item)
 local r=L.Places[item.id]
 return Vector3.new(r.px or r.x,(r.py or r.y or 0)+2.8,r.pz or r.z+8)
end
function L.FloorAt(item) return L.Floor+(L.Places[item.id].py or item.y or 0) end
function L.Frame(plot) return CFrame.new(plot:GetAttribute("Origin"))*CFrame.Angles(0,plot:GetAttribute("Yaw") or 0,0) end
function L.World(plot,v) return L.Frame(plot):PointToWorldSpace(v) end
function L.Local(plot,v) return L.Frame(plot):PointToObjectSpace(v) end
function L.Rotate(plot,root)
 local transform=L.Frame(plot)*CFrame.new(-plot:GetAttribute("Origin"))
 for _,o in ipairs(root:GetDescendants()) do if o:IsA("BasePart") then o.CFrame=transform*o.CFrame end end
end
L.Nodes={
 entry=Vector3.new(0,0,53),lobby=Vector3.new(0,0,37),hostAisle=Vector3.new(-9,0,43),host=Vector3.new(-17,0,43),cross=Vector3.new(0,0,26),
 wfront=Vector3.new(-12,0,28),w1=Vector3.new(-12,0,18),w2=Vector3.new(-12,0,-4),w3=Vector3.new(-12,0,-28),wrear=Vector3.new(-12,0,-49),
 efront=Vector3.new(12,0,28),e1=Vector3.new(12,0,18),e2=Vector3.new(12,0,-4),e3=Vector3.new(12,0,-28),erear=Vector3.new(12,0,-49),
 west=Vector3.new(-49,0,28),officeDoor=Vector3.new(-57,0,15),office=Vector3.new(-73,0,12),vault=Vector3.new(-75,0,-14),
 westBack=Vector3.new(-49,0,-50),garden=Vector3.new(-72,0,-46),east=Vector3.new(41,0,28),stairBottom=Vector3.new(52,0,23),
 eastPassage=Vector3.new(12,0,-21),eastRear=Vector3.new(60,0,-21),barAisle=Vector3.new(60,0,-8),bar=Vector3.new(74,0,-8),stageAisle=Vector3.new(60,0,-41),stage=Vector3.new(74,0,-41),
 stairTop=Vector3.new(52,19,-22),upperEast=Vector3.new(52,19,-33),upperE=Vector3.new(30,19,-41),upperCenter=Vector3.new(0,19,-41),upperW=Vector3.new(-30,19,-41),upperWest=Vector3.new(-51,19,-33),upperWestAisle=Vector3.new(-42.5,19,-30),upperArcade=Vector3.new(-42.5,19,-10),
}
L.Edges={
 {'entry','lobby'},{'lobby','hostAisle'},{'hostAisle','host'},{'lobby','cross'},{'cross','wfront'},{'cross','efront'},
 {'wfront','w1'},{'w1','w2'},{'w2','w3'},{'w3','wrear'},
 {'efront','e1'},{'e1','e2'},{'e2','e3'},{'e3','erear'},{'wrear','erear'},
 {'wfront','west'},{'west','officeDoor'},{'officeDoor','office'},{'office','vault'},
 {'west','westBack'},{'westBack','garden'},{'wrear','westBack'},
 {'efront','east'},{'east','stairBottom'},{'stairBottom','stairTop'},
 {'e3','eastPassage'},{'eastPassage','eastRear'},{'eastRear','barAisle'},{'barAisle','bar'},{'eastRear','stageAisle'},{'stageAisle','stage'},
 {'stairTop','upperEast'},{'upperEast','upperE'},{'upperE','upperCenter'},{'upperCenter','upperW'},{'upperW','upperWest'},{'upperWest','upperWestAisle'},{'upperWestAisle','upperArcade'},
}
-- Switchback stairs connect all levels; NPCs use the same physical route.
L.Nodes.upperLiftAisle=Vector3.new(0,19,-49)
L.Nodes.upperLift=Vector3.new(0,19,-56)
table.insert(L.Edges,{'upperCenter','upperLiftAisle'});table.insert(L.Edges,{'upperLiftAisle','upperLift'})
L.Nodes.thirdBottom=Vector3.new(35,19,-23)
L.Nodes.thirdTop=Vector3.new(35,43,22)
L.Nodes.thirdCross=Vector3.new(9,43,24)
L.Nodes.thirdRear=Vector3.new(9,43,-40)
L.Nodes.thirdWest=Vector3.new(-12,43,-40)
L.Nodes.fourthBottom=Vector3.new(52,43,24)
L.Nodes.fourthTop=Vector3.new(52,63,-22)
L.Nodes.fourthCross=Vector3.new(28,63,-40)
L.Nodes.fourthWest=Vector3.new(-28,63,-40)
for _,edge in ipairs({{'stairTop','thirdBottom'},{'thirdBottom','thirdTop'},{'thirdTop','thirdCross'},{'thirdCross','thirdRear'},{'thirdRear','thirdWest'},{'thirdTop','fourthBottom'},{'fourthBottom','fourthTop'},{'fourthTop','fourthCross'},{'fourthCross','fourthWest'}}) do table.insert(L.Edges,edge) end
function L.Route(from,to)
 local function nearest(v)
  local best,distance
  for name,pos in pairs(L.Nodes) do
   if math.abs(pos.Y-v.Y)<9 then local d=(Vector3.new(v.X,0,v.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude;if not distance or d<distance then best=name;distance=d end end
  end
  return best
 end
 local start,goal=nearest(from),nearest(to);if not start or not goal then return {to} end
 local distances,previous,done={[start]=0},{},{}
 while true do
  local current,cost
  for name,d in pairs(distances) do if not done[name] and (not cost or d<cost) then current=name;cost=d end end
  if not current or current==goal then break end;done[current]=true
  for _,edge in ipairs(L.Edges) do
   local other=edge[1]==current and edge[2] or edge[2]==current and edge[1]
   if other then local d=cost+(L.Nodes[current]-L.Nodes[other]).Magnitude;if not distances[other] or d<distances[other] then distances[other]=d;previous[other]=current end end
  end
 end
 local names={goal};local k=goal
 while previous[k] do k=previous[k];table.insert(names,1,k) end
 local result={};for _,name in ipairs(names) do table.insert(result,L.Nodes[name]+Vector3.new(0,1.2,0)) end
 table.insert(result,to);return result
end
return L
