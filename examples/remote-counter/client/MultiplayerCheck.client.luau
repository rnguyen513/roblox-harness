if not game:GetService("RunService"):IsStudio() then return end
if game:GetService("StudioTestService"):GetTestArgs() ~= "RemoteCounterMultiplayer" then return end
local player = game.Players.LocalPlayer
repeat task.wait() until player:GetAttribute("Count") ~= nil
game.ReplicatedStorage:WaitForChild("CounterRequest"):FireServer()
