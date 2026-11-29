local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local F=require(game.ServerScriptService.EpicBossBattleServer.Production)
local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
local player=game.Players:GetPlayers()[1]
local checks={};local function check(name,v) assert(v,name);table.insert(checks,name) end
local d=P.Normalize(nil)
check('new reset namespace',C.ProfileStoreName=='EpicBossBattle_FusionReset_20261008')
check('fresh profile starts from zero',d.credits==0 and d.bossKills==0 and d.bestBoss==0 and d.materials.cores==0 and d.pendingCores==0 and not d.machines.barracks and d.machines.intake)
check('no resource refineries or passive recipes',#C.Recipes==0 and not C.ById.smelter and #C.Materials==1)
local flights={};F.DeliverCores(d,flights,10,0);check('no passive core generation',d.materials.cores==0 and #flights==0)
d.pendingCores=3
local dropped=F.DeliverCores(d,flights,.4,0)
check('one physical drop per queued core',dropped==3 and #flights==3 and d.materials.cores==0 and d.pendingCores==3)
F.DeliverCores(d,flights,0,1.3)
check('landing credits cores exactly once',d.materials.cores==3 and d.pendingCores==0)
F.DeliverCores(d,flights,2,10);check('delivered cores are not duplicated',d.materials.cores==3)
d=P.Normalize({schema=3,pendingCores=7,materials={cores=3},hintsSeen={shockwave=true},bossKills=4})
local roundtrip=P.Normalize(P.Pack(d,99999));check('pending cores, hints and kill count persist',roundtrip.pendingCores==7 and roundtrip.materials.cores==3 and roundtrip.hintsSeen.shockwave and roundtrip.bossKills==4)
local done,began=F.Advance(d,'heavy',{cores=2},1,8)
check('assembler consumes core input once',began and not done and d.materials.cores==1 and d.jobs.heavy)
d=P.Normalize(P.Pack(d,500));done,began=F.Advance(d,'heavy',{cores=2},7,8)
check('paid assembly resumes without paying twice',done and not began and d.materials.cores==1)
check('empty assembler cannot run',not F.Advance(P.Normalize(nil),'rifle',{cores=1},100,5))
-- Detect geometric intersections rather than checking construction names alone.
for _,plot in ipairs(workspace.Battlefield.Factories:GetChildren()) do
 local machines={};for _,def in ipairs(C.Machines) do machines[def.id]=true end
 W.RenderFactory(plot,{machines=machines,bestBoss=15})
 local cf=W.PlotFrame(plot:GetAttribute('Index'));local boxes={}
 for _,part in ipairs(plot.Conveyors:GetChildren()) do if part:GetAttribute('Conveyor') then
  local lo=Vector2.new(math.huge,math.huge);local hi=Vector2.new(-math.huge,-math.huge)
  for _,x in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
   local v=cf:PointToObjectSpace(part.CFrame:PointToWorldSpace(Vector3.new(x*part.Size.X/2,0,z*part.Size.Z/2)))
   lo=Vector2.new(math.min(lo.X,v.X),math.min(lo.Y,v.Z));hi=Vector2.new(math.max(hi.X,v.X),math.max(hi.Y,v.Z))
  end end
  for _,b in ipairs(boxes) do assert(math.min(hi.X,b.hi.X)-math.max(lo.X,b.lo.X)<.025 or math.min(hi.Y,b.hi.Y)-math.max(lo.Y,b.lo.Y)<.025,plot.Name..' overlapping belts: '..part.Name..' / '..b.name) end
  table.insert(boxes,{lo=lo,hi=hi,name=part.Name})
 end end
 check(plot.Name..' conveyor footprints do not overlap',#boxes>10)
end
qa:Invoke('removeArmy',player);qa:Invoke('fixture',player,{schema=3,tutorialSeen=true})
qa:Invoke('configureBoss',player,{kind=1,health=1000000,delay=120})
local rate=C.HitCredits(qa:Invoke('inspect',player).wave)
for i=1,10 do qa:Invoke('typedDamage',player,{amount=20,kind='kinetic'}) end
local snap=qa:Invoke('snapshot',player)
check('ten paid hits earn scaled credits and matching cores',snap.credits==10*rate and snap.pendingCores+snap.materials.cores==rate)
qa:Invoke('typedDamage',player,{amount=10,kind='thermal',tick=true})
snap=qa:Invoke('snapshot',player);check('burn ticks do not mint extra cores',snap.credits==10*rate and snap.pendingCores+snap.materials.cores==rate)
local c=player.Character;local root=c.HumanoidRootPart;root.Anchored=true
local cache=workspace.Battlefield.SalvageFields.Deposit1;c:PivotTo(cache.CreditCore.CFrame+Vector3.new(0,3,0))
check('cache can be collected',qa:Invoke('harvest',player,cache.Name))
snap=qa:Invoke('snapshot',player);check('cache credits do not spawn cores',snap.credits==10*rate+C.CacheCredits(qa:Invoke('inspect',player).wave) and snap.pendingCores+snap.materials.cores==rate)
-- Allow every queued physical core to land before purchasing an assembler.
task.wait(3)
snap=qa:Invoke('snapshot',player);check('ten hits yield exact scaled delivered cores',snap.pendingCores==0 and snap.materials.cores==rate)
qa:Invoke('typedDamage',player,{amount=20,kind='kinetic'});qa:Invoke('typedDamage',player,{amount=20,kind='kinetic'});qa:Invoke('typedDamage',player,{amount=20,kind='kinetic'})
local plot=workspace.Battlefield.Factories['Factory'..player:GetAttribute('Plot')]
c:PivotTo(plot.Pads.barracks.CFrame+Vector3.new(0,4,0))
check('starter assembler funded by gameplay',qa:Invoke('purchase',player,{id='barracks',plot=player:GetAttribute('Plot')}))
task.wait(8)
snap=qa:Invoke('snapshot',player)
check('production consumes hit-earned cores and deploys a soldier',qa:Invoke('inspect',player).army>=1 and snap.materials.cores<math.floor(13*rate/10))
qa:Invoke("removeArmy",player)
local additional=math.floor((snap.coreCreditRemainder+rate)/10)
local total=snap.pendingCores+snap.materials.cores
qa:Invoke('configureBoss',player,{kind=1,health=1,delay=120});qa:Invoke('typedDamage',player,{amount=100,kind='kinetic'})
snap=qa:Invoke('snapshot',player)
check('boss defeat increments persistent counter',snap.bossKills==1 and snap.bestBoss>=1)
check('victory bonus creates no extra cores',snap.pendingCores+snap.materials.cores==total+additional)
return {passed=true,count=#checks,checks=checks,version=C.Version}
