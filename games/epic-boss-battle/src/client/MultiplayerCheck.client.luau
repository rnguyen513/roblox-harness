if not game:GetService("RunService"):IsStudio() then return end
if game:GetService("StudioTestService"):GetTestArgs()~="FoundryCooperation" then return end
local p=game.Players.LocalPlayer
local net=game.ReplicatedStorage:WaitForChild("EpicBossBattle"):WaitForChild("Network")
local configured=false;local deadline=os.clock()+100
while os.clock()<deadline do
 local stage=p:GetAttribute("TestStage")
 if stage=="configure" and not configured then
  configured=true
  net.Action:FireServer("setting",{id="sound",value=false})
  net.Action:FireServer("production","rifle")
 elseif stage=="fire" then
  local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local backpack=p:FindFirstChild("Backpack")
  local rifle=backpack and backpack:FindFirstChild("Service Rifle")
  if h and rifle then h:EquipTool(rifle) end
  net.Action:FireServer("fire")
 elseif stage=="done" then return end
 task.wait(.4)
end
