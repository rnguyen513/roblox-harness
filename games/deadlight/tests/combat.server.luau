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
