local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Config = require(game:GetService("ReplicatedStorage").Shared.Config)

local gui = Instance.new("ScreenGui")
gui.Name = "SmokeDemoUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Name = "Status"
label.Size = UDim2.new(0.6, 0, 0, 72)
label.Position = UDim2.new(0.2, 0, 0, 24)
label.BackgroundColor3 = Color3.fromRGB(20, 27, 40)
label.BackgroundTransparency = 0.1
label.TextColor3 = Color3.fromRGB(245, 248, 255)
label.TextSize = 22
label.Font = Enum.Font.GothamBold
label.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = label

local function update()
    local message = player:GetAttribute("ReachedGoal") and "Goal reached!" or "Walk to the glowing orange pad"
    label.Text = message .. "  |  " .. Config.Revision
end
player:GetAttributeChangedSignal("ReachedGoal"):Connect(update)
update()
print("[SmokeDemo] CLIENT_READY", Config.Revision)
