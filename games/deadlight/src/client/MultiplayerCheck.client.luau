if not game:GetService("RunService"):IsStudio() then return end
if game:GetService("StudioTestService"):GetTestArgs()~="DeadlightCoop" then return end
local p=game.Players.LocalPlayer
local combat=game.ReplicatedStorage:WaitForChild("Combat")
repeat task.wait() until p.Character and p.Character:FindFirstChild("Outpost Rifle") and p:GetAttribute("Ammo")==24
combat:FireServer("Ready")
repeat task.wait() until workspace:GetAttribute("Phase")=="Active"
combat:FireServer("Fire",p.Character.Head.Position+Vector3.new(0,100,0))
