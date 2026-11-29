local G=require(game.ServerScriptService.Game.Runtime)
local p=game.Players:GetPlayers()[1]
local before=p:GetAttribute("Ammo")
for _,v in {"not a vector",Vector3.new(0/0,0,0),Vector3.new(math.huge,0,0),Vector3.new(1e9,0,0)} do G.request(p,"Fire",v) end
assert(p:GetAttribute("Ammo")==before,"Invalid targets spent ammo")
local e=G.spawnZombie(Vector3.new(0,2.8,-8),true);e.speed=0
local wall=Instance.new("Part");wall.Anchored=true;wall.Size=Vector3.new(12,10,1);wall.Position=Vector3.new(0,5,0);wall.Parent=workspace
G.request(p,"Fire",e.model.Head.Position)
assert(e.hp==170,"Shot passed through cover")
assert(p:GetAttribute("Ammo")==before-1,"Valid blocked shot did not consume ammo")
wall:Destroy()
task.wait(0.16)
local after=p:GetAttribute("Ammo")
for _=1,30 do G.request(p,"Fire",e.model.Torso.Position) end
assert(p:GetAttribute("Ammo")==after-1,"Rate limit accepted a burst")
assert(e.hp==136,"Body damage incorrect")
task.wait(0.16);G.request(p,"Fire",e.model.Head.Position)
assert(e.hp==68,"Headshot damage incorrect")
task.wait(0.16);G.request(p,"Fire",e.model.Head.Position)
assert(not e.model.Parent,"Brute did not die")
return true
