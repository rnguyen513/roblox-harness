local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local Players=game:GetService('Players')
local Input=game:GetService('UserInputService')
local Run=game:GetService('RunService')
local Starter=game:GetService('StarterGui')
local Prompts=game:GetService('ProximityPromptService')
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local Cinema={}
function Cinema.Attach(hud,net,presentation)
 local player=Players.LocalPlayer
 local button=Instance.new('TextButton');button.Name='CinematicToggle';button.Text='CINEMA [C]';button.Size=UDim2.fromOffset(132,30);button.Position=UDim2.new(.5,-66,0,88);button.BackgroundColor3=Color3.fromRGB(26,43,65);button.TextColor3=Color3.fromRGB(137,220,255);button.Font=Enum.Font.GothamBold;button.TextSize=12;button.BorderSizePixel=0;button.Parent=hud.layout;Instance.new('UICorner',button)
 local overlay=Instance.new('ScreenGui');overlay.Name='CinematicView';overlay.IgnoreGuiInset=true;overlay.ResetOnSpawn=false;overlay.DisplayOrder=20;overlay.Enabled=false;overlay.Parent=player.PlayerGui
 for _,bottom in ipairs({false,true}) do local bar=Instance.new('Frame');bar.Name=bottom and 'BottomBar' or 'TopBar';bar.Size=UDim2.new(1,0,.065,0);bar.Position=UDim2.fromScale(0,bottom and .935 or 0);bar.BackgroundColor3=Color3.new(0,0,0);bar.BorderSizePixel=0;bar.Parent=overlay end
 local hint=Instance.new('TextLabel');hint.Size=UDim2.new(1,0,0,24);hint.Position=UDim2.new(0,0,1,-26);hint.BackgroundTransparency=1;hint.Text='CLICK / TAP OR PRESS C TO EXIT';hint.Font=Enum.Font.Gotham;hint.TextSize=12;hint.TextColor3=Color3.fromRGB(175,195,216);hint.Parent=overlay
 local active=false;local started=0;local saved;local hidden={};local guiConnections={};local core={};local highlights={};local focus;local lastScan=-10;local controls
 pcall(function() controls=require(player.PlayerScripts:WaitForChild('PlayerModule')):GetControls() end)
 local function hideGui(gui)
  if gui~=overlay and (gui:IsA('ScreenGui') or gui:IsA('BillboardGui')) and hidden[gui]==nil then
   hidden[gui]=gui.Enabled;gui.Enabled=false
   guiConnections[gui]=gui:GetPropertyChangedSignal('Enabled'):Connect(function() if active and gui.Enabled then gui.Enabled=false end end)
  end
 end
 local function clearHighlights() for _,h in ipairs(highlights) do h:Destroy() end;table.clear(highlights) end
 local function setActive(value)
  if active==value then return end
  local camera=workspace.CurrentCamera;local humanoid=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
  if value and (not humanoid or humanoid.Health<=0 or hud.briefing.frame.Visible) then return end
  active=value;hud.cinematic=value;overlay.Enabled=value;player:SetAttribute('CinematicActive',value)
  if value then
   local mounted=player:GetAttribute('ManningGatling')~=nil
   saved={kind=mounted and Enum.CameraType.Custom or camera.CameraType,subject=camera.CameraSubject,cf=camera.CFrame,fov=camera.FieldOfView,prompts=Prompts.Enabled,controls=controls and controls.controlsEnabled~=false,topbar=true}
   pcall(function() saved.topbar=Starter:GetCore('TopbarEnabled') end)
   net.Action:FireServer('gatling',{fire=false,target=workspace.Battlefield.BossAnchor.Position});if mounted then net.Action:FireServer('leaveGatling') end
   if controls then controls:Disable() end
   humanoid:UnequipTools();Prompts.Enabled=false
   for _,gui in ipairs(player.PlayerGui:GetChildren()) do hideGui(gui) end
   for _,kind in ipairs(Enum.CoreGuiType:GetEnumItems()) do if kind~=Enum.CoreGuiType.All then pcall(function() core[kind]=Starter:GetCoreGuiEnabled(kind);Starter:SetCoreGuiEnabled(kind,false) end) end end
   pcall(function() Starter:SetCore('TopbarEnabled',false) end)
   for _,gui in ipairs(workspace:GetDescendants()) do if gui:IsA('BillboardGui') then hideGui(gui) end end
   started=os.clock();lastScan=-10;focus=nil;hint.Visible=true
  else
   clearHighlights();Prompts.Enabled=saved.prompts
   for _,connection in pairs(guiConnections) do connection:Disconnect() end;table.clear(guiConnections)
   for gui,enabled in pairs(hidden) do if gui.Parent then gui.Enabled=enabled end end;table.clear(hidden)
   for kind,enabled in pairs(core) do pcall(function() Starter:SetCoreGuiEnabled(kind,enabled) end) end;table.clear(core)
   pcall(function() Starter:SetCore('TopbarEnabled',saved.topbar) end)
   if controls and saved.controls then controls:Enable() end
   camera.CameraType=saved.kind;camera.CameraSubject=humanoid or saved.subject;camera.FieldOfView=saved.fov;camera.CFrame=saved.cf
  end
 end
 button.Activated:Connect(function() setActive(not active) end)
 workspace.DescendantAdded:Connect(function(gui) if active and gui:IsA('BillboardGui') then hideGui(gui) end end)
 player.PlayerGui.ChildAdded:Connect(function(gui) if active then hideGui(gui) end end)
 player.CharacterAdded:Connect(function() if active then setActive(false) end end)
 Input.InputBegan:Connect(function(input,processed)
  if Input:GetFocusedTextBox() then return end
  if active then
   if os.clock()-started>.4 and (input.KeyCode==Enum.KeyCode.C or input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.ButtonB or input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then setActive(false) end
  elseif not processed and input.KeyCode==Enum.KeyCode.C then setActive(true) end
 end)
 Run:BindToRenderStep('FoundryCinematic',Enum.RenderPriority.Camera.Value+5,function(dt)
  if not active then button.Visible=not hud.briefing.frame.Visible and not hud.armory.Visible and not hud.guide.Visible and not hud.production.frame.Visible and not hud.intel.frame.Visible;return end
  local h=player.Character and player.Character:FindFirstChildOfClass('Humanoid');if not h or h.Health<=0 then setActive(false);return end
  local t=os.clock()-started;hint.Visible=t<4
  local anchor=workspace.Battlefield.BossAnchor;local center=anchor.Position+Vector3.new(0,25*C.BossScale(anchor:GetAttribute("Wave")),0)
  if t-lastScan>2 then
   lastScan=t;clearHighlights();local candidates={}
   for root,unit in pairs(presentation.units) do if root.Parent and (root.Position-anchor.Position).Magnitude<115 then table.insert(candidates,{root=root,model=unit.model,score=(root.Position-anchor.Position).Magnitude+(root:GetAttribute('Owner')==player.UserId and 0 or 25)}) end end
   table.sort(candidates,function(a,b) return a.score<b.score end)
   for i=1,math.min(6,#candidates) do
    local u=candidates[i];local light=Instance.new('Highlight');light.Name='CinematicAlly';light.Adornee=u.model;light.FillColor=W.PlotColors[u.root:GetAttribute('Plot') or 1];light.OutlineColor=light.FillColor;light.FillTransparency=.86;light.OutlineTransparency=.18;light.DepthMode=Enum.HighlightDepthMode.Occluded;light.Parent=u.model;table.insert(highlights,light)
   end
   if not focus or not focus.Parent then focus=candidates[1] and candidates[1].root end
  end
  local reduced=hud.data and hud.data.profile.settings.reducedMotion;local shot=reduced and 0 or math.floor(t/11)%3
  local angle=t*(reduced and .018 or .075)+.6;local position;local target=center;local fov=58
  if shot==2 and focus and focus.Parent then
   target=focus.Position+Vector3.new(0,5,0);local away=Vector3.new(target.X-anchor.Position.X,0,target.Z-anchor.Position.Z);if away.Magnitude<1 then away=Vector3.new(0,0,1) end
   position=target+away.Unit*32+Vector3.new(math.cos(angle)*8,15,math.sin(angle)*8);fov=64
  else local radius=shot==1 and 92 or 128;position=anchor.Position+Vector3.new(math.sin(angle)*radius,shot==1 and 34 or 64,math.cos(angle)*radius) end
  local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Scriptable
  camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(position,target),1-math.exp(-dt*1.8));camera.FieldOfView+=(fov-camera.FieldOfView)*(1-math.exp(-dt*2))
 end)
 return setActive
end
return Cinema
