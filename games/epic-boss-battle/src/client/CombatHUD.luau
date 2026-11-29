local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local H={}
local cyan=Color3.fromRGB(92,215,229);local red=Color3.fromRGB(234,100,77)
local function label(parent,text,size,pos,fontSize)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Size=size;t.Position=pos;t.Text=text;t.Font=Enum.Font.GothamBold;t.TextSize=fontSize;t.TextColor3=cyan;t.Parent=parent;return t
end
function H.new(hud,net)
 local player=Players.LocalPlayer
 local gui=Instance.new("ScreenGui");gui.Name="CombatOverlay";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.DisplayOrder=1;gui.Parent=player.PlayerGui
 local target=Instance.new("Frame");target.Name="TargetLock";target.Size=UDim2.fromOffset(44,44);target.AnchorPoint=Vector2.new(.5,.5);target.BackgroundTransparency=1;target.Visible=false;target.Parent=gui
 for _,side in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do
  local corner=Instance.new("Frame");corner.Size=UDim2.fromOffset(12,2);corner.Position=UDim2.fromOffset(22+side*22-(side>0 and 12 or 0),22+y*22);corner.BackgroundColor3=cyan;corner.BorderSizePixel=0;corner.Parent=target
  local vertical=corner:Clone();vertical.Size=UDim2.fromOffset(2,12);vertical.Position=UDim2.fromOffset(22+side*22,22+y*22-(y>0 and 10 or 0));vertical.Parent=target
 end end
 local lock=label(target,"TARGET LOCK",UDim2.fromOffset(230,22),UDim2.fromOffset(-93,48),11)
 local health=Instance.new("Frame");health.Name="CommanderHealth";health.Size=UDim2.fromOffset(240,48);health.Position=UDim2.new(1,-260,1,-62);health.BackgroundColor3=Color3.fromRGB(15,22,29);health.BorderSizePixel=0;health.Parent=hud.layout
 local caption=label(health,"COMMANDER  /  100 HP",UDim2.new(1,-24,0,22),UDim2.fromOffset(12,5),11);caption.TextXAlignment=Enum.TextXAlignment.Left
 local track=Instance.new("Frame");track.Size=UDim2.new(1,-24,0,5);track.Position=UDim2.fromOffset(12,32);track.BackgroundColor3=Color3.fromRGB(44,57,66);track.BorderSizePixel=0;track.Parent=health
 local bar=track:Clone();bar.Size=UDim2.fromScale(1,1);bar.Position=UDim2.fromOffset(0,0);bar.BackgroundColor3=cyan;bar.Parent=track
 local fire=Instance.new("TextButton");fire.Name="TouchFire";fire.Text="FIRE";fire.Size=UDim2.fromOffset(90,64);fire.Position=UDim2.new(1,-124,1,-156);fire.BackgroundColor3=Color3.fromRGB(38,68,78);fire.TextColor3=cyan;fire.Font=Enum.Font.GothamBold;fire.TextSize=18;fire.Visible=false;fire.Parent=hud.layout
 local held=false;local last=0
 local hold=require(script.Parent.TouchHold).Bind(fire,function(value) held=value end)
 local elapsed=0
 RunService.RenderStepped:Connect(function(dt)
  elapsed+=dt;if elapsed<.05 then return end;elapsed=0
  local c=player.Character;local humanoid=c and c:FindFirstChildOfClass("Humanoid");local root=c and c:FindFirstChild("HumanoidRootPart")
  local equipped=c and c:FindFirstChildOfClass("Tool")~=nil
  local menu=hud.cinematic or hud.briefing.frame.Visible or hud.armory.Visible or hud.guide.Visible or hud.production.frame.Visible or hud.intel.frame.Visible
  health.Visible=not menu
  if humanoid then
   local fraction=math.clamp(humanoid.Health/humanoid.MaxHealth,0,1);bar.Size=UDim2.fromScale(fraction,1);bar.BackgroundColor3=fraction<.35 and red or cyan
   caption.Text="COMMANDER  /  "..math.ceil(humanoid.Health).." HP";caption.TextColor3=bar.BackgroundColor3
  end
  local active=hud.data and hud.data.boss~=nil and not hud.data.boss.landing and equipped and root and humanoid and humanoid.Health>0 and not menu
  target.Visible=false;fire.Visible=Input.TouchEnabled and active or false
  if active then
   local weapon=C.WeaponById[hud.data.profile.weapon or "rifle"];local range=weapon.range
   local bossPosition=workspace.Battlefield.BossAnchor.Position
   local distance=(root.Position-bossPosition-Vector3.new(0,2,0)).Magnitude
   local point,visible=workspace.CurrentCamera:WorldToViewportPoint(bossPosition+Vector3.new(0,31*C.BossScale(workspace.Battlefield.BossAnchor:GetAttribute("Wave")),0))
   target.Visible=visible and (not hud.compact or point.Y>130);lock.Visible=not hud.compact;fire.Text=distance<=range and "FIRE" or "MOVE\nCLOSER";fire.TextSize=distance<=range and 18 or 13;target.Position=UDim2.fromOffset(point.X,point.Y)
   lock.Text=distance<=range and "AUTO-LOCK  /  "..math.floor(distance).."m" or "OUT OF RANGE"
   lock.TextColor3=distance<=range and cyan or red
   hud.hint.Text=distance<=range and "TARGET LOCKED  •  HOLD FIRE  •  DODGE THE GROUND WARNINGS" or "ADVANCE "..math.ceil(distance-range).."m TO ENTER WEAPON RANGE"
   if held and os.clock()-last>=weapon.interval then last=os.clock();net.Action:FireServer("fire") end
  else
   hold:Cancel();held=false;hud.hint.Text=equipped and "AWAITING TARGET  •  1 TO HOLSTER" or "1  EQUIP WEAPON     •     CLICK / HOLD FIRE NEAR THE BOSS"
  end
 end)
 return gui
end
return H
