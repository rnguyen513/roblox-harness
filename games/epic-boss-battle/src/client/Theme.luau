local T={}
function T.Attach(hud)
 local palette={Color3.fromRGB(75,221,255),Color3.fromRGB(199,139,255),Color3.fromRGB(255,197,77),Color3.fromRGB(108,244,182)}
 local function rounded(object,radius)
  if not object:FindFirstChildOfClass("UICorner") then local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,radius);c.Parent=object end
 end
 local function style(object,color)
  rounded(object,8)
  local stroke=object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",object);stroke.Color=color;stroke.Thickness=1.3;stroke.Transparency=.35;stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
  local gradient=object:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient",object);gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(145,164,207));gradient.Rotation=80
 end
 for _,object in ipairs(hud.gui:GetDescendants()) do
  if object:IsA("TextButton") and object.Name~="Close" then
   style(object,palette[1]);object.BackgroundColor3=Color3.fromRGB(42,66,94)
  end
 end
 for _,name in ipairs({"BossPanel","Resources","Orders","Dock","FireSupport","CommanderHealth"}) do
  local object=hud.layout:FindFirstChild(name);if object then object.BackgroundTransparency=1
   local stroke=object:FindFirstChildOfClass("UIStroke");if stroke then stroke.Transparency=1 end
   for _,text in ipairs(object:GetDescendants()) do if text:IsA("TextLabel") then text.TextStrokeColor3=Color3.fromRGB(8,14,23);text.TextStrokeTransparency=.25 end end end
 end
 for i,name in ipairs({"Home","Armory","Production","Rifle"}) do
  local b=hud.layout.Dock[name];style(b,palette[i]);b.TextColor3=palette[i];b.BackgroundColor3=palette[i]:Lerp(Color3.fromRGB(15,25,44),.77)
 end
 local support=hud.layout:FindFirstChild("FireSupport")
 if support then for i,name in ipairs({"turret","missiles","ion","air","nuke"}) do
  local b=support[name];local color=({palette[3],Color3.fromRGB(255,127,97),palette[1],palette[4],Color3.fromRGB(255,151,77)})[i]
  style(b,color);b.TextColor3=color;b.BackgroundColor3=color:Lerp(Color3.fromRGB(15,25,44),.82)
  local accent=Instance.new("Frame");accent.Name="Accent";accent.Size=UDim2.new(0,3,1,-14);accent.Position=UDim2.fromOffset(3,7);accent.BackgroundColor3=color;accent.BorderSizePixel=0;accent.Parent=b;rounded(accent,3)
 end end
 require(script.Parent.ButtonIllustrations).Attach(hud)
 rounded(hud.health,6);rounded(hud.health.Parent,6)
 hud.healthGradient=Instance.new("UIGradient");hud.healthGradient.Parent=hud.health
 local function fill(data)
  local color=data and data.boss and data.boss.color or palette[3]
  hud.health.BackgroundColor3=Color3.new(1,1,1);hud.healthGradient.Color=ColorSequence.new(color:Lerp(Color3.new(1,1,1),.4),color)
 end
 hud.net.State.OnClientEvent:Connect(fill);fill(hud.data)
end
return T
