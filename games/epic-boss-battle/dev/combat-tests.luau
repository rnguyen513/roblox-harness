local A=require(game.ReplicatedStorage.EpicBossBattle.Attacks)
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local count=0
local function check(name,value) assert(value,name);count+=1 end
local slam=A.Plan("shockwave",1,{},false)
check("slam explicitly jumpable",slam.zones[1].jumpable)
check("slam reaches infantry",A.Contains(slam.zones[1],Vector3.new(21,1,0)))
check("slam cannot reach factory",not A.Contains(slam.zones[1],Vector3.new(0,1,105)))
local ion=A.Plan("pulse",1,{},false).zones[1]
check("ion inner ring safe",not A.Contains(ion,Vector3.new(10,1,0)))
check("ion annulus dangerous",A.Contains(ion,Vector3.new(40,1,0)))
check("ion outer area safe",not A.Contains(ion,Vector3.new(62,1,0)))
local core=A.Plan("pulse",2,{},false).zones[1]
check("next ion attack reverses safe area",A.Contains(core,Vector3.zero) and not A.Contains(core,Vector3.new(40,1,0)))
local lane={shape="lane",position=Vector3.zero,angle=math.pi/2,width=12,length=116}
check("rotated lance follows its visible lane",A.Contains(lane,Vector3.new(45,1,0)) and not A.Contains(lane,Vector3.new(0,1,45)))
check("lance has finite length",not A.Contains(lane,Vector3.new(65,1,0)))
local barrage=A.Plan("barrage",3,{Vector3.new(20,1,0),Vector3.new(-20,1,0)},true)
check("enraged barrage contains four targets",#barrage.zones==4)
for _,def in ipairs(C.Bosses) do
 local plan=A.Plan(def.attack,2,{Vector3.new(30,1,0)},false)
 for _,zone in ipairs(plan.zones) do
  for i=1,4 do local a=(i-1)*math.pi/2
   check(def.name.." protects foundry "..i,not A.Contains(zone,Vector3.new(math.sin(a)*105,1,math.cos(a)*105)))
  end
 end
end
print("Attack geometry checks passed: "..count)
return true
