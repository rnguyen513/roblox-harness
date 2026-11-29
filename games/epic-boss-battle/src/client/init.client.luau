local Players=game:GetService("Players")
local player=Players.LocalPlayer
local shared=game:GetService("ReplicatedStorage"):WaitForChild("EpicBossBattle")
local net=shared:WaitForChild("Network")
local HUD=require(script.HUD)
local Presentation=require(script.Presentation)
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false);game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
task.spawn(function()
 for _=1,8 do
  local ok=pcall(function() game:GetService("StarterGui"):SetCore("ChatActive",false) end)
  if ok then break end;task.wait(.5)
 end
end)
local hud=HUD.new(net)
hud.onRifle=function()
 if hud.cinematic or hud.briefing.frame.Visible or player:GetAttribute("ManningGatling") then return end
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");if not h then return end
 if c:FindFirstChildOfClass("Tool") then h:UnequipTools() else
  local b=player:FindFirstChild("Backpack");local tool=b and b:FindFirstChildOfClass("Tool");if tool then h:EquipTool(tool) end
 end
end
local presentation=Presentation.new(net,hud)
require(script.CombatHUD).new(hud,net)
require(script.SupportHUD).new(hud,net)
require(script.ArsenalPanel).Attach(hud,net)
require(script.BattleFeedback).new(hud,net)
require(script.ResponsiveHUD).Attach(hud)
require(script.Theme).Attach(hud)
require(script.GatlingControl).Attach(hud,net)
require(script.Cinematic).Attach(hud,net,presentation)
local activeTool=nil;local firing=false
local function hook(tool)
 if not tool:IsA("Tool") or not tool:GetAttribute("ArsenalWeapon") or tool:GetAttribute("ClientHooked") then return end
 tool:SetAttribute("ClientHooked",true)
 tool.Equipped:Connect(function() activeTool=tool end)
 tool.Unequipped:Connect(function() activeTool=nil;firing=false end)
 tool.Activated:Connect(function() if not game:GetService("UserInputService").TouchEnabled then firing=true end end)
 tool.Deactivated:Connect(function() firing=false end)
end
local function character(c)
 firing=false;activeTool=nil
 c.ChildAdded:Connect(hook)
 for _,child in ipairs(c:GetChildren()) do hook(child) end
end
player.CharacterAdded:Connect(character);if player.Character then character(player.Character) end
local backpack=player:WaitForChild("Backpack")
backpack.ChildAdded:Connect(hook);for _,t in ipairs(backpack:GetChildren()) do hook(t) end
player.ChildAdded:Connect(function(child) if child:IsA("Backpack") then child.ChildAdded:Connect(hook);for _,t in ipairs(child:GetChildren()) do hook(t) end end end)
task.spawn(function() while true do task.wait(.05)
 if firing and activeTool and not hud.cinematic and not hud.briefing.frame.Visible and not hud.armory.Visible and not hud.guide.Visible and not hud.production.frame.Visible and not hud.intel.frame.Visible then net.Action:FireServer("fire") end
end end)
task.spawn(function()
 while not hud.data do task.wait(1);net.Action:FireServer("sync") end
end)
