-- Use the safe GUI rectangle; touch controls keep real pixel-sized targets.
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Responsive={}
function Responsive.Attach(hud)
 local original={}
 local function set(object,key,value)
  if not object then return end
  original[object]=original[object] or {};if original[object][key]==nil then original[object][key]=object[key] end
  object[key]=value
 end
 local guide=Instance.new("TextButton");guide.Name="MobileGuide";guide.Text="?";guide.TextSize=22;guide.Font=Enum.Font.GothamBold;guide.TextColor3=Color3.fromRGB(160,223,255);guide.BackgroundColor3=Color3.fromRGB(28,45,66);guide.BorderSizePixel=0;guide.Visible=false;guide.Parent=hud.layout;Instance.new("UICorner",guide)
 guide.Activated:Connect(function() hud:TogglePanel(hud.guide) end)
 local function apply()
  for object,properties in pairs(original) do if object.Parent then for key,value in pairs(properties) do object[key]=value end end end
  local v=hud.gui.AbsoluteSize;local compact=Input.TouchEnabled or v.X<1000 or v.Y<500;hud.compact=compact
  local factor=compact and 1 or math.min(1,v.X/1200,v.Y/720)
  hud.scale.Scale=factor;hud.layout.Size=UDim2.fromScale(1/factor,1/factor)
  guide.Visible=compact
  if not compact then return end
  local w,h=v.X,v.Y;local l=hud.layout
  set(l.Orders,"Visible",false)
  set(l.BossPanel,"Size",UDim2.fromOffset(math.max(200,math.min(620,w-270)),52));set(l.BossPanel,"Position",UDim2.new(.5,0,0,2))
  set(l.BossPanel.BossName,"TextSize",16);set(l.BossPanel.BossName,"TextScaled",true);set(l.BossPanel.BossName,"Size",UDim2.new(1,-12,0,24));set(l.BossPanel.BossName,"Position",UDim2.fromOffset(6,0))
  set(l.BossPanel.HealthTrack,"Position",UDim2.fromOffset(6,30));set(l.BossPanel.HealthTrack,"Size",UDim2.new(1,-12,0,12))
  set(l.Resources,"Size",UDim2.fromOffset(128,52));set(l.Resources,"Position",UDim2.fromOffset(6,0))
  set(l.Resources.Credits,"Position",UDim2.fromOffset(4,2));set(l.Resources.Credits,"Size",UDim2.fromOffset(120,24));set(l.Resources.Credits,"TextSize",18)
  set(l.Resources.BossCount,"Position",UDim2.fromOffset(4,28));set(l.Resources.BossCount,"Size",UDim2.fromOffset(124,16));set(l.Resources.BossCount,"TextSize",10)
  set(l.Dock,"Size",UDim2.fromOffset(274,50));set(l.Dock,"Position",UDim2.new(.5,0,1,-58))
  for i,name in ipairs({"Home","Armory","Production","Rifle"}) do
   local b=l.Dock[name];set(b,"Size",UDim2.fromOffset(64,50));set(b,"Position",UDim2.fromOffset((i-1)*70,0));set(b,"TextSize",11)
   set(b,"Text",({Home="Bosses",Armory="Upgrades",Production="Factory",Rifle="Equip"})[name])
   set(b:FindFirstChild("Illustration"),"Size",UDim2.fromOffset(28,28));set(b:FindFirstChild("Illustration"),"Position",UDim2.new(.5,-14,0,1))
   set(b:FindFirstChild("Caption"),"Size",UDim2.new(1,0,0,18));set(b:FindFirstChild("Caption"),"Position",UDim2.fromOffset(0,30))
  end
  set(l.CommanderHealth,"Size",UDim2.fromOffset(164,23));set(l.CommanderHealth,"Position",UDim2.new(.5,-82,0,52))
  set(l.CommanderHealth:FindFirstChildOfClass("TextLabel"),"Position",UDim2.fromOffset(4,0));set(l.CommanderHealth:FindFirstChildOfClass("TextLabel"),"TextSize",10)
  set(l.CommanderHealth:FindFirstChildOfClass("Frame"),"Position",UDim2.fromOffset(12,20));set(l.CommanderHealth:FindFirstChildOfClass("Frame"),"Size",UDim2.new(1,-24,0,3))
  set(l.TouchFire,"Size",UDim2.fromOffset(68,68));set(l.TouchFire,"Position",UDim2.new(1,-88,1,-182))
  local touch=game.Players.LocalPlayer.PlayerGui:FindFirstChild("TouchGui")
  local jump=touch and touch:FindFirstChild("JumpButton",true)
  if jump and jump.AbsoluteSize.X>0 then
   local pos=jump.AbsolutePosition+Vector2.new(jump.AbsoluteSize.X/2,0)-l.AbsolutePosition
   set(l.TouchFire,"Position",UDim2.fromOffset(math.clamp(pos.X-34,0,w-74),math.clamp(pos.Y-80,60,math.max(60,h-80))))
  end
  guide.Size=UDim2.fromOffset(44,44);guide.Position=UDim2.new(1,-102,0,2)
  local cinema=l:FindFirstChild("CinematicToggle");set(cinema,"Text","▶");set(cinema,"Size",UDim2.fromOffset(44,44));set(cinema,"Position",UDim2.new(1,-52,0,2));set(cinema,"TextSize",20)
  set(l.Notice,"Size",UDim2.fromOffset(math.min(440,w-32),44));set(l.Notice,"Position",UDim2.new(.5,0,0,80));set(l.Notice.Text,"TextWrapped",true);set(l.Notice.Text,"TextSize",12)
  for _,panel in ipairs({hud.guide,hud.production.frame,hud.intel.frame}) do set(panel,"Size",UDim2.fromOffset(math.min(original[panel] and original[panel].Size.X.Offset or panel.Size.X.Offset,w-24),h-20)) end
  for _,panel in ipairs({hud.guide,hud.production.frame,hud.intel.frame}) do
   for _,item in ipairs(panel:GetChildren()) do if item:IsA("TextLabel") then set(item,"Size",UDim2.new(1,-76,0,item.Size.Y.Offset));if item.TextSize>20 then set(item,"TextSize",20) end end end
   local close=panel:FindFirstChild("Close");set(close,"Size",UDim2.fromOffset(44,44));set(close,"Position",UDim2.new(1,-52,0,6))
  end
  local manual=hud.guide.ManualContents
  set(manual.Instructions,"Size",UDim2.new(1,-40,0,280));set(manual.Instructions,"TextSize",12);set(manual.Instructions,"TextWrapped",true)
  for i,name in ipairs({"Sound","ReducedMotion"}) do set(manual[name],"Size",UDim2.new(.5,-28,0,44));set(manual[name],"Position",UDim2.new((i-1)*.5,20,0,292));set(manual[name],"TextSize",11) end
  set(manual.Footer,"Size",UDim2.new(1,-40,0,28));set(manual.Footer,"TextWrapped",true);set(manual.Footer,"Position",UDim2.fromOffset(20,344));set(manual,"CanvasSize",UDim2.fromOffset(0,380))
 end
 hud.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(apply) end)
 Input:GetPropertyChangedSignal("TouchEnabled"):Connect(function() task.defer(apply) end)
 game.Players.LocalPlayer.PlayerGui.DescendantAdded:Connect(function(o) if o.Name=="JumpButton" then task.defer(apply) end end)
 local elapsed=0;local lastMenu;local chatWasEnabled=true
 Run.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.1 then return end;elapsed=0
  local menu=hud.cinematic or hud.briefing.frame.Visible or hud.armory.Visible or hud.guide.Visible or hud.production.frame.Visible or hud.intel.frame.Visible
  local panelMenu=hud.armory.Visible or hud.guide.Visible or hud.production.frame.Visible or hud.intel.frame.Visible
  if not hud.cinematic and not hud.briefing.frame.Visible and panelMenu~=lastMenu then
   local starter=game:GetService("StarterGui")
   pcall(function()
    if panelMenu then chatWasEnabled=starter:GetCoreGuiEnabled(Enum.CoreGuiType.Chat);starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false)
    else starter:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,chatWasEnabled);if hud.compact then starter:SetCore("ChatActive",false) end end
   end)
   lastMenu=panelMenu
  end
  hud.layout.BossPanel.Visible=not menu;hud.layout.Resources.Visible=not menu;hud.layout.Orders.Visible=not hud.compact and not menu
  hud.layout.Dock.Visible=not menu;guide.Visible=hud.compact and not menu
 end)
 task.defer(apply);return apply
end
return Responsive
