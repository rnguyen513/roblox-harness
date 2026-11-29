local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local F=require(game.ServerScriptService.EpicBossBattleServer.Production)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local p=game.Players:GetPlayers()[1];local plot=workspace.Battlefield.Factories['Factory'..p:GetAttribute('Plot')]
local q=game.ServerScriptService.EpicBossBattleServer.StudioQA
local saved=q:Invoke('snapshot',p);local checks={}
local function check(n,v) assert(v,n);table.insert(checks,n) end
q:Invoke('leaveGatling',p);q:Invoke('removeArmy',p)
local machines={intake=true}
W.RenderFactory(plot,{machines=machines,bestBoss=15})
check('fresh factory has only core landing tray',plot.Conveyors:FindFirstChild('CoreDropJunction') and not plot.Conveyors:FindFirstChild('CentralDeploymentBelt') and not plot.Conveyors:FindFirstChild('CoreSupplyBelt'))
for _,u in ipairs(C.Units) do
 machines[u.machine]=true;W.RenderFactory(plot,{machines=machines,bestBoss=15})
 for _,other in ipairs(C.Units) do
  check(u.id..': branches match ownership for '..other.id,(plot.Conveyors:FindFirstChild('Input_'..other.machine)~=nil)==(machines[other.machine]==true) and (plot.Conveyors:FindFirstChild('Output_'..other.machine)~=nil)==(machines[other.machine]==true))
 end
 local cf=W.PlotFrame(plot:GetAttribute('Index'));local minZ={};local maxZ=-52;local boxes={}
 for _,other in ipairs(C.Units) do if machines[other.machine] then local def=C.ById[other.machine];local side=math.sign(def.x);minZ[side]=math.min(minZ[side] or 35,def.z);maxZ=math.max(maxZ,def.z+11) end end
 local supplies=0
 for _,part in ipairs(plot.Conveyors:GetChildren()) do
  if part.Name=='CoreSupplyBelt' then supplies+=1;local pos=cf:PointToObjectSpace(part.Position);check(u.id..': supply ends at furthest owned machine '..supplies,math.abs(pos.Z-part.Size.Z/2-(minZ[math.sign(pos.X)]-1.5))<.01) end
  if part:GetAttribute('Conveyor') then
   local lo=Vector2.new(math.huge,math.huge);local hi=Vector2.new(-math.huge,-math.huge)
   for _,x in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do local v=cf:PointToObjectSpace(part.CFrame:PointToWorldSpace(Vector3.new(x*part.Size.X/2,0,z*part.Size.Z/2)));lo=Vector2.new(math.min(lo.X,v.X),math.min(lo.Y,v.Z));hi=Vector2.new(math.max(hi.X,v.X),math.max(hi.Y,v.Z)) end end
   for _,b in ipairs(boxes) do assert(math.min(hi.X,b.hi.X)-math.max(lo.X,b.lo.X)<.025 or math.min(hi.Y,b.hi.Y)-math.max(lo.Y,b.lo.Y)<.025,'overlapping '..part.Name..' / '..b.name) end
   table.insert(boxes,{lo=lo,hi=hi,name=part.Name})
  end
 end
 check(u.id..': only occupied sides supplied',supplies==((minZ[-1] and 1 or 0)+(minZ[1] and 1 or 0)))
 check(u.id..': no overlapping conveyor beds',#boxes>1)
 local first=plot.Conveyors:GetChildren()[1];W.RenderFactory(plot,{machines=machines,bestBoss=15});check(u.id..': unchanged layout retained',first.Parent==plot.Conveyors)
end
local d=P.Normalize({pendingCores=100});local flights={};local dropped=F.DeliverCores(d,flights,1,0)
check('dense delivery exceeds previous 16-flight limit',dropped>16 and #flights==dropped)
F.DeliverCores(d,flights,0,C.CoreDropSeconds+.01)
check('dense drops preserve exact earned-core accounting',d.materials.cores==dropped and d.pendingCores+d.materials.cores==100)
W.RenderFactory(plot,saved)
check('restoring profile removes unowned branches',not plot.Conveyors:FindFirstChild('Input_mech') or saved.machines.mech==true)
return {passed=true,count=#checks,checks=checks,version=C.Version}
