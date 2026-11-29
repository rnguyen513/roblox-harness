-- Server-only integration fixtures; never created in published servers.
if not game:GetService("RunService"):IsStudio() then return end
local callback=Instance.new("BindableFunction")
callback.Name="DeadlightTest"
callback.Parent=game.ServerStorage
callback.OnInvoke=function(action)
if action=="Fixture" then
local G=require(game.ServerScriptService.Game.Runtime)
local p=game.Players:GetPlayers()[1]
G.state="Testing"
for _,e in G.enemies do e.model:Destroy() end
table.clear(G.enemies)
p.Character:PivotTo(CFrame.new(0,3,12))
local protection=Instance.new("ForceField");protection.Visible=false;protection.Parent=p.Character
local e=G.spawnZombie(Vector3.new(0,2.8,-8),false);e.speed=0
workspace:SetAttribute("TestKillsBefore",p.leaderstats.Kills.Value)
return true

elseif action=="Security" then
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

elseif action=="Attacker" then
 local G=require(script.Parent.Runtime);local p=game.Players:GetPlayers()[1]
 for _,f in p.Character:GetChildren() do if f:IsA("ForceField") then f:Destroy() end end
 local e=G.spawnZombie(p.Character.HumanoidRootPart.Position+Vector3.new(0,0,-3),false);e.speed=0;return true
elseif action=="Medkit" then
 local G=require(script.Parent.Runtime);for _,e in G.enemies do e.model:Destroy() end;table.clear(G.enemies)
 local p=game.Players:GetPlayers()[1];p.Character.Humanoid.Health=50
 p.Character:PivotTo(CFrame.new(workspace.Pickups:GetChildren()[1].Position+Vector3.new(0,2,3)));return true
elseif action=="Wipe" then
 local G=require(script.Parent.Runtime);G.state="Active";game.Players:GetPlayers()[1].Character.Humanoid.Health=0;return true
end
error("Unknown test action")
end
