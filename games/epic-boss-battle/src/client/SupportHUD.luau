local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local Run=game:GetService("RunService")
local S={}
function S.new(hud,net)
 local player=game.Players.LocalPlayer
 local frame=Instance.new("Frame");frame.Name="FireSupport";frame.Size=UDim2.fromOffset(174,334);frame.Position=UDim2.new(1,-192,0,164);frame.BackgroundColor3=Color3.fromRGB(14,23,30);frame.BackgroundTransparency=.12;frame.BorderSizePixel=0;frame.Visible=false;frame.Parent=hud.layout
 local title=Instance.new("TextLabel");title.Size=UDim2.new(1,0,0,26);title.Text="FACTORY FIRE SUPPORT";title.TextColor3=Color3.fromRGB(115,207,217);title.TextSize=10;title.Font=Enum.Font.GothamBold;title.BackgroundTransparency=1;title.Parent=frame
 local buttons={}
 for i,def in ipairs(C.SupportAbilities) do
  local button=Instance.new("TextButton");button.Name=def.id;button.Size=UDim2.new(1,-16,0,55);button.Position=UDim2.fromOffset(8,28+(i-1)*60);button.BackgroundColor3=Color3.fromRGB(33,48,59);button.BorderSizePixel=0;button.TextSize=11;button.Font=Enum.Font.GothamBold;button.TextWrapped=true;button.TextColor3=C.DamageTypes[def.damageType].color;button.Parent=frame
  button.Activated:Connect(function() if button:GetAttribute("Ready") then net.Action:FireServer("support",def.id) end end)
  button.ClipsDescendants=true
  local shade=Instance.new("Frame");shade.Name="CooldownShade";shade.AnchorPoint=Vector2.new(0,1);shade.Position=UDim2.fromScale(0,1);shade.Size=UDim2.fromScale(1,0);shade.BackgroundColor3=Color3.fromRGB(93,100,115);shade.BackgroundTransparency=.35;shade.BorderSizePixel=0;shade.ZIndex=button.ZIndex+2;shade.Active=false;shade.Visible=false;shade.Parent=button
  local timer=Instance.new("TextLabel");timer.Name="CooldownTimer";timer.Size=UDim2.fromScale(1,1);timer.BackgroundTransparency=1;timer.TextColor3=Color3.fromRGB(240,245,255);timer.TextStrokeTransparency=.45;timer.Font=Enum.Font.GothamBold;timer.TextSize=19;timer.ZIndex=button.ZIndex+3;timer.Visible=false;timer.Parent=button
  buttons[def.id]=button
 end
 local elapsed=0
 Run.RenderStepped:Connect(function(dt)
  elapsed+=dt;if elapsed<.1 then return end;elapsed=0
  local data=hud.data;local c=player.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
  local menu=hud.cinematic or hud.briefing.frame.Visible or hud.armory.Visible or hud.guide.Visible or hud.production.frame.Visible or hud.intel.frame.Visible
  frame.Visible=data~=nil and root~=nil and h~=nil and h.Health>0 and not menu
  if not frame.Visible then return end
  local compact=hud.compact;local available=0
  for _,def in ipairs(C.SupportAbilities) do if data.profile.bestBoss>=def.boss and data.profile.machines[def.machine] then available+=1 end end
  title.Visible=not compact
  frame.AnchorPoint=compact and Vector2.new(.5,1) or Vector2.zero
  frame.Position=compact and UDim2.new(.5,0,1,-68) or UDim2.new(1,-192,0,164)
  frame.Size=compact and UDim2.fromOffset(math.max(1,available*58-6),52) or UDim2.fromOffset(174,334)
  if compact and (available==0 or player:GetAttribute("ManningGatling")) then frame.Visible=false;return end
  local slot=0
  local now=workspace:GetServerTimeNow()
  for index,def in ipairs(C.SupportAbilities) do
   local state=data.support and data.support[def.id] or {};local wait=math.max(0,math.ceil((state.readyAt or 0)-now));local d=data.profile
   local status=d.bestBoss<def.boss and "DEFEAT BOSS "..def.boss or not d.machines[def.machine] and "BUILD "..C.ById[def.machine].name or not data.boss and "AWAITING BOSS" or data.boss.landing and "BOSS INCOMING" or state.active and "FIRING" or wait>0 and wait.."s" or "READY"
   local button=buttons[def.id];local unlocked=d.bestBoss>=def.boss and d.machines[def.machine]
   button.Visible=not compact or unlocked==true
   if button.Visible then slot+=1 end
   button.Size=compact and UDim2.fromOffset(52,52) or UDim2.new(1,-16,0,55)
   button.Position=compact and UDim2.fromOffset((slot-1)*58,0) or UDim2.fromOffset(8,28+(index-1)*60)
   local name=({turret="TURRET",missiles="MISSILES",ion="ION",air="AC-130",nuke="NUKE"})[def.id]
   button.Text=compact and name or name.." / LV "..(d.supportLevels[def.id] or 0).."\n"..status
   button:SetAttribute("Ready",status=="READY");button.AutoButtonColor=status=="READY";button.BackgroundTransparency=status=="READY" and 0 or .45
   local cooling=wait>0 and not state.active and d.machines[def.machine] and d.bestBoss>=def.boss
   button.CooldownShade.Visible=cooling;button.CooldownTimer.Visible=cooling
   button.CooldownShade.Size=UDim2.fromScale(1,math.clamp(((state.readyAt or 0)-now)/def.cooldown,0,1));button.CooldownTimer.Text=wait.."s"
   local illustration=button:FindFirstChild("Illustration");if illustration then illustration.Size=UDim2.fromOffset(compact and 34 or 38,compact and 34 or 38);illustration.Position=compact and UDim2.new(.5,-17,0,0) or UDim2.new(0,4,.5,-19);illustration.ImageColor3=cooling and Color3.fromRGB(112,118,130) or Color3.new(1,1,1) end
   local caption=button:FindFirstChild("Caption");if caption then caption.Size=compact and UDim2.new(1,0,0,16) or UDim2.new(1,-49,1,0);caption.Position=compact and UDim2.fromOffset(0,35) or UDim2.fromOffset(45,0);caption.TextSize=compact and 9 or 10;caption.TextTransparency=cooling and .75 or 0 end
  end
 end)
 return frame
end
return S
