local player = game:GetService("Players").LocalPlayer
local request = game:GetService("ReplicatedStorage"):WaitForChild("CounterRequest")
local gui = Instance.new("ScreenGui")
gui.Name = "CounterUI"
gui.ResetOnSpawn = false
local button = Instance.new("TextButton")
button.Name = "Add"
button.Size = UDim2.fromOffset(300, 80)
button.Position = UDim2.new(0.5, -150, 0.3, 0)
button.TextSize = 28
button.Parent = gui
local function render()
    button.Text = "Count: " .. tostring(player:GetAttribute("Count") or 0)
end
button.Activated:Connect(function()
    request:FireServer()
end)
player:GetAttributeChangedSignal("Count"):Connect(render)
render()
gui.Parent = player:WaitForChild("PlayerGui")
