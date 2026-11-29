-- Read-only navigation checks against the current authored collision geometry.
local Pathfinding=game:GetService("PathfindingService")
local plot=workspace.Battlefield.Factories.Factory1
local origin=plot.HomeSpawn.Position+Vector3.new(0,3,0)
local destinations={{name="Armory",point=(plot.UpgradeTerminal.CFrame*CFrame.new(0,1,-6)).Position},{name="Central front",point=Vector3.new(0,3,88)}}
for _,pad in ipairs(plot.Pads:GetChildren()) do table.insert(destinations,{name="Purchase "..pad.Name,point=pad.Position+Vector3.new(0,3,3)}) end
for _,node in ipairs(workspace.Battlefield.SalvageFields:GetChildren()) do table.insert(destinations,{name="Credit cache "..node.Name,point=node.CreditCore.Position+Vector3.new(0,3,6)}) end
table.insert(destinations,{name="Command mezzanine landing",point=(require(game.ReplicatedStorage.EpicBossBattle.World).PlotFrame(1)*CFrame.new(-48,35,47)).Position})
for _,pad in ipairs(plot.ArsenalPads:GetChildren()) do table.insert(destinations,{name="Weapon pad "..pad.Name,point=pad.Position+Vector3.new(0,3,0)}) end
for _,terminal in ipairs(plot.CommandTerminals:GetChildren()) do table.insert(destinations,{name=terminal.Name,point=terminal.Position+Vector3.new(0,3,5)}) end
table.insert(destinations,{name="Gatling controls",point=plot.GatlingTurret.Controls.Position+Vector3.new(0,1,3)})
local checks={};local failed={}
for _,destination in ipairs(destinations) do
 local path=Pathfinding:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=5})
 local ok,err=pcall(function() path:ComputeAsync(origin,destination.point) end)
 local passed=ok and path.Status==Enum.PathStatus.Success
 local row={name=destination.name,passed=passed,status=tostring(path.Status),waypoints=ok and #path:GetWaypoints() or 0,error=not ok and tostring(err) or nil}
 table.insert(checks,row);if not passed then table.insert(failed,destination.name) end
end
return {passed=#failed==0,checks=checks,failed=failed}
