local Players=game:GetService("Players")
local Assets=require(game.ReplicatedStorage.EpicBossBattle.Assets)
local B={};B.__index=B
function B.new(gui,net)
 local self=setmetatable({shown=false,net=net},B)
 local f=Instance.new("Frame");f.Name="Briefing";f.Size=UDim2.fromScale(1,1);f.BackgroundColor3=Color3.fromRGB(10,15,20);f.Visible=false;f.Active=true;f.ZIndex=20;f.Parent=gui;self.frame=f
 local art=Instance.new("ImageLabel");art.Name="KeyArt";art.Size=UDim2.fromScale(1,1);art.BackgroundTransparency=1;art.Image=Assets.Briefing;art.ScaleType=Enum.ScaleType.Crop;art.ZIndex=21;art.Parent=f
 local shade=Instance.new("Frame");shade.Size=UDim2.fromScale(.7,1);shade.BackgroundColor3=Color3.fromRGB(8,15,21);shade.BorderSizePixel=0;shade.ZIndex=22;shade.Parent=f
 local gradient=Instance.new("UIGradient");gradient.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.04),NumberSequenceKeypoint.new(.6,.16),NumberSequenceKeypoint.new(1,1)});gradient.Parent=shade
 local function text(name,str,x,y,w,h,size,color)
  local t=Instance.new("TextLabel");t.Name=name;t.Text=str;t.Position=UDim2.fromScale(x,y);t.Size=UDim2.fromScale(w,h);t.TextColor3=color or Color3.fromRGB(231,239,241);t.BackgroundTransparency=1;t.TextSize=size;t.Font=Enum.Font.Gotham;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextWrapped=true;t.ZIndex=23;t.Parent=f;return t
 end
 local eyebrow=text("Eyebrow","UNITED FOUNDRIES  /  COMMAND BRIEFING",.06,.19,.6,.05,12,Color3.fromRGB(95,216,226))
 local title=text("Title","BUILD THE\nWAR MACHINE.",.06,.28,.6,.2,46);title.Font=Enum.Font.GothamBlack
 local description=text("Description","Your factory is the front line. Every hit earns credits and drops a fusion core. Feed your assemblers, deploy an army, and bring down colossal war engines together.",.06,.52,.4,.17,16)
 local button=Instance.new("TextButton");button.Name="EnterFoundry";button.Text="ENTER YOUR FOUNDRY   →";button.Position=UDim2.fromScale(.06,.76);button.Size=UDim2.fromScale(.31,.075);button.BackgroundColor3=Color3.fromRGB(226,166,73);button.TextColor3=Color3.fromRGB(15,23,30);button.Font=Enum.Font.GothamBold;button.TextSize=14;button.BorderSizePixel=0;button.ZIndex=23;button.Parent=f
 local footer=text("Footer","COOPERATIVE COMBAT  •  PERSISTENT FACTORIES  •  NO OFFLINE PRODUCTION",.06,.87,.65,.04,10,Color3.fromRGB(147,167,178))
 local function resize()
  local v=f.AbsoluteSize;local factor=math.min(1,v.X/1100,v.Y/660)
  title.TextSize=math.max(24,46*factor);description.TextSize=math.max(12,16*factor);eyebrow.TextSize=math.max(10,12*factor)
  button.TextSize=math.max(12,14*factor);button.Size=UDim2.new(.4,0,0,math.clamp(v.Y*.075,44,60))
  footer.Visible=v.Y>=500
  if v.Y<500 then
   eyebrow.Position=UDim2.fromScale(.06,.06);eyebrow.Size=UDim2.fromScale(.85,.07)
   title.Position=UDim2.fromScale(.06,.16);title.Size=UDim2.fromScale(.65,.28)
   description.Position=UDim2.fromScale(.06,.47);description.Size=UDim2.fromScale(.64,.23);description.Text="Hit the boss. Build your army. Defeat bigger war machines."
   button.Position=UDim2.new(.06,0,1,-56);button.Size=UDim2.new(.55,0,0,44);shade.Size=UDim2.fromScale(.85,1)
  elseif v.X<v.Y then
   title.Position=UDim2.fromScale(.06,.24);title.Size=UDim2.fromScale(.88,.2)
   description.Position=UDim2.fromScale(.06,.46);description.Size=UDim2.fromScale(.85,.22)
   button.Size=UDim2.new(.8,0,0,48);eyebrow.Size=UDim2.fromScale(.88,.06);footer.Size=UDim2.fromScale(.88,.08);shade.Size=UDim2.fromScale(1,1)
  else
   eyebrow.Position=UDim2.fromScale(.06,.19);button.Position=UDim2.fromScale(.06,.76)
   title.Position=UDim2.fromScale(.06,.28);title.Size=UDim2.fromScale(.6,.2)
   description.Position=UDim2.fromScale(.06,.52);description.Size=UDim2.fromScale(.45,.17)
   eyebrow.Size=UDim2.fromScale(.75,.06);footer.Size=UDim2.fromScale(.85,.08);shade.Size=UDim2.fromScale(.7,1)
  end
 end
 f:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);resize()
 button.Activated:Connect(function() self:Close() end)
 return self
end
function B:Show()
 if self.shown then return end;self.shown=true;self.frame.Visible=true
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,false) end)
 local player=Players.LocalPlayer
 local ok,controls=pcall(function() return require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls() end)
 if ok then
  self.controls=controls
  task.spawn(function()
   local character=player.Character or player.CharacterAdded:Wait()
   local humanoid=character:WaitForChild("Humanoid",10)
   if humanoid and self.frame.Visible then controls:Disable() end
  end)
 end
end
function B:Close()
 self.frame.Visible=false;if self.controls then self.controls:Enable() end
 pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,true) end)
 self.net.Action:FireServer("tutorial")
end
return B
