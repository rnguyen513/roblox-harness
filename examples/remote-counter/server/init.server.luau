local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local settings = require(ReplicatedStorage.Shared.Settings)
local request = Instance.new("RemoteEvent")
request.Name = "CounterRequest"
request.Parent = ReplicatedStorage

local function setup(player)
    player:SetAttribute("Count", 0)
end
Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do
    setup(player)
end
request.OnServerEvent:Connect(function(player)
    player:SetAttribute("Count", (player:GetAttribute("Count") or 0) + settings.Increment)
end)
print("[RemoteCounter] ready; increment", settings.Increment)
