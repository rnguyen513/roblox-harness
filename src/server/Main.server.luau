local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local goal = workspace:WaitForChild("Goal")

workspace:SetAttribute("DemoRevision", Config.Revision)
goal.Color = Config.GoalColor

local function setupPlayer(player)
    player:SetAttribute("ReachedGoal", false)
    local function setupCharacter(character)
        character:WaitForChild("Humanoid").WalkSpeed = Config.WalkSpeed
    end
    player.CharacterAdded:Connect(setupCharacter)
    if player.Character then
        setupCharacter(player.Character)
    end
end
Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do
    setupPlayer(player)
end

goal.Touched:Connect(function(hit)
    local character = hit:FindFirstAncestorOfClass("Model")
    local player = character and Players:GetPlayerFromCharacter(character)
    if not player or player:GetAttribute("ReachedGoal") then
        return
    end
    player:SetAttribute("ReachedGoal", true)
    goal.Color = Color3.fromRGB(55, 230, 130)
    print("[SmokeDemo] GOAL_REACHED", player.Name, Config.Revision)
end)

print("[SmokeDemo] READY", Config.Revision)
