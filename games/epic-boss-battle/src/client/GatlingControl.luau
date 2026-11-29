local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local G={}
function G.Attach(hud,net)
 local player=Players.LocalPlayer;local held=false;local buttonHeld=false;local elapsed=0;local oldCamera;local active=false
 local panel=Instance.new("Frame");panel.Name="GatlingControl";panel.Size=UDim2.fromOffset(380,96);panel.AnchorPoint=Vector2.new(.5,1);panel.Position=UDim2.new(.5,0,1,-118);panel.BackgroundColor3=Color3.fromRGB(18,33,51);panel.BorderSizePixel=0;panel.BackgroundTransparency=1;panel.Visible=false;panel.Parent=hud.layout
 Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
 local stroke=Instance.new("UIStroke",panel);stroke.Color=Color3.fromRGB(255,185,64);stroke.Thickness=2;stroke.Transparency=1
 local title=Instance.new("TextLabel");title.Name="HeatStatus";title.Size=UDim2.new(1,-20,0,27);title.Position=UDim2.fromOffset(10,2);title.BackgroundTransparency=1;title.Font=Enum.Font.GothamBold;title.TextStrokeTransparency=.25;title.TextSize=13;title.TextColor3=Color3.fromRGB(255,219,133);title.Parent=panel
 local track=Instance.new("Frame");track.Size=UDim2.new(1,-24,0,8);track.Position=UDim2.fromOffset(12,32);track.BackgroundColor3=Color3.fromRGB(51,63,80);track.BorderSizePixel=0;track.Parent=panel
 local fill=track:Clone();fill.Name="Heat";fill.Position=UDim2.fromOffset(0,0);fill.Size=UDim2.fromScale(0,1);fill.Parent=track
 local function button(name,text,x,w)
  local b=Instance.new("TextButton");b.Name=name;b.Text=text;b.Size=UDim2.fromOffset(w,34);b.Position=UDim2.fromOffset(x,50);b.BackgroundColor3=Color3.fromRGB(40,65,92);b.TextColor3=Color3.fromRGB(228,242,255);b.Font=Enum.Font.GothamBold;b.TextSize=12;b.Parent=panel;Instance.new("UICorner",b);return b
 end
 local fire=button("Fire","HOLD TO FIRE",12,230);local leave=button("Leave","EXIT [E]",252,116)
 leave.Activated:Connect(function() held=false;net.Action:FireServer("leaveGatling") end)
 local hold=require(script.Parent.TouchHold).Bind(fire,function(value) held=value;buttonHeld=value end)
 Input.InputBegan:Connect(function(i,processed)
  if not active or processed then return end
  if i.KeyCode==Enum.KeyCode.E or i.KeyCode==Enum.KeyCode.Space then held=false;net.Action:FireServer("leaveGatling")
  elseif i.UserInputType==Enum.UserInputType.MouseButton1 or i.KeyCode==Enum.KeyCode.ButtonR2 then held=true end
 end)
 Input.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.KeyCode==Enum.KeyCode.ButtonR2 then held=false end end)
 Input.WindowFocusReleased:Connect(function() held=false;buttonHeld=false end)
 local rotors={};for _,plot in ipairs(workspace.Battlefield.Factories:GetChildren()) do
  local t=plot.GatlingTurret;local barrels={};for _,p in ipairs(t.GunHead:GetChildren()) do if p:GetAttribute("RotorLocal") then table.insert(barrels,p) end end
  table.insert(rotors,{model=t,parts=barrels,angle=0})
 end
 Run:BindToRenderStep("GatlingCamera",Enum.RenderPriority.Camera.Value+2,function(dt)
  for _,r in ipairs(rotors) do
   local t=r.model;local firing=t:GetAttribute("Firing");local heat=t:GetAttribute("Heat") or 0
   r.angle+=(firing and 24 or 1)*dt
   for _,p in ipairs(r.parts) do p.CFrame=t.GunHead.Pivot.CFrame*CFrame.Angles(0,0,r.angle)*p:GetAttribute("RotorLocal");p.Color=Color3.fromRGB(108,124,134):Lerp(Color3.fromRGB(255,96,30),heat/100) end
   t.GunHead.Pivot.Muzzle.CoolingSteam.Enabled=(t:GetAttribute("CoolingUntil") or 0)>workspace:GetServerTimeNow()
   t.HeatDisplay.Color=Color3.fromRGB(91,217,231):Lerp(Color3.fromRGB(255,74,30),heat/100)
  end
  local index=player:GetAttribute("ManningGatling");local camera=workspace.CurrentCamera
  if index and not active then oldCamera={kind=camera.CameraType,subject=camera.CameraSubject,fov=camera.FieldOfView};held=false;hud:TogglePanel(hud.armory,false);hud.armory.Visible=false end
  if not index and active then
   camera.CameraType=oldCamera.kind;camera.CameraSubject=player.Character and player.Character:FindFirstChildOfClass("Humanoid") or oldCamera.subject;camera.FieldOfView=oldCamera.fov;held=false
  end
  active=index~=nil;panel.Visible=active
  if hud.compact then panel.Size=UDim2.fromOffset(300,100);panel.Position=UDim2.new(.5,0,1,-70);fire.Size=UDim2.fromOffset(182,44);leave.Size=UDim2.fromOffset(88,44);leave.Position=UDim2.fromOffset(200,50);leave.Text="EXIT" else panel.Size=UDim2.fromOffset(380,96);panel.Position=UDim2.new(.5,0,1,-118);fire.Size=UDim2.fromOffset(230,34);leave.Size=UDim2.fromOffset(116,34);leave.Position=UDim2.fromOffset(252,50);leave.Text="EXIT [E]" end
  if not active then hold:Cancel();return end
  local t=workspace.Battlefield.Factories["Factory"..index].GatlingTurret
  local cf=W.PlotFrame(index);local target=workspace.Battlefield.BossAnchor.Position+Vector3.new(0,31*C.BossScale(workspace.Battlefield.BossAnchor:GetAttribute("Wave")),0)
  camera.CameraType=Enum.CameraType.Scriptable;camera.FieldOfView=60;camera.CFrame=CFrame.lookAt(cf:PointToWorldSpace(Vector3.new(0,44,-36)),target)
  local menu=hud.cinematic or hud.briefing.frame.Visible or hud.armory.Visible or hud.production.frame.Visible or hud.guide.Visible or hud.intel.frame.Visible
  if menu then hold:Cancel();held=false end
  local cooling=math.max(0,(t:GetAttribute("CoolingUntil") or 0)-workspace:GetServerTimeNow());local heat=t:GetAttribute("Heat") or 0
  fill.Size=UDim2.fromScale(heat/100,1);fill.BackgroundColor3=Color3.fromRGB(255,195,66):Lerp(Color3.fromRGB(255,77,44),heat/100)
  title.Text=cooling>0 and "OVERHEATED  •  "..math.ceil(cooling).."s" or "GATLING  •  HEAT "..math.floor(heat).."%"
  fire.Text=cooling>0 and "COOLING" or "HOLD TO FIRE"
  elapsed+=dt;if elapsed>=.1 then
   elapsed=0;local aim=target
   -- Touch/gamepad and the hold button target-lock; mouse fire aims through the cursor.
   local mouse=Input:GetMouseLocation();local inset=game:GetService("GuiService"):GetGuiInset();local localMouse=mouse-inset
   local overPanel=localMouse.X>=panel.AbsolutePosition.X and localMouse.X<=panel.AbsolutePosition.X+panel.AbsoluteSize.X and localMouse.Y>=panel.AbsolutePosition.Y and localMouse.Y<=panel.AbsolutePosition.Y+panel.AbsoluteSize.Y
   if not buttonHeld and not Input.TouchEnabled and not Input.GamepadEnabled and not overPanel then local ray=camera:ScreenPointToRay(mouse.X,mouse.Y);aim=ray.Origin+ray.Direction*400 end
   net.Action:FireServer("gatling",{fire=held and not menu,target=aim})
  end
 end)
end
return G
