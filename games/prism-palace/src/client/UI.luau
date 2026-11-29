local Tween=game:GetService("TweenService")
local U={}
local preferences={}
function U.SetSettings(settings) preferences=settings end
U.Colors={Ink=Color3.fromRGB(15,21,34),Panel=Color3.fromRGB(31,27,62),Raised=Color3.fromRGB(48,40,79),Muted=Color3.fromRGB(157,172,189),White=Color3.fromRGB(244,242,232),Gold=Color3.fromRGB(249,202,112),Teal=Color3.fromRGB(87,226,205),Pink=Color3.fromRGB(244,119,170),Line=Color3.fromRGB(72,85,103)}
function U.New(class,parent,props)
 local o=Instance.new(class);for k,v in pairs(props or {}) do o[k]=v end;o.Parent=parent;return o
end
function U.Corner(o,r) local corner=o:FindFirstChildOfClass("UICorner") or U.New("UICorner",o,{});corner.CornerRadius=UDim.new(0,r or 16);return corner end
function U.Stroke(o,color,transparency,width) return U.New("UIStroke",o,{Color=color or U.Colors.Line,Transparency=transparency or .3,Thickness=width or 1}) end
function U.Frame(parent,name,x,y,w,h,color)
 local f=U.New("Frame",parent,{Name=name,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=color or U.Colors.Panel,BorderSizePixel=0});U.Corner(f);return f
end
function U.Text(parent,name,value,x,y,w,h,size,color,font)
 return U.New("TextLabel",parent,{Name=name,Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=size or 16,TextColor3=color or U.Colors.White,Font=font or Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1})
end
function U.Button(parent,name,value,x,y,w,h,color)
 local b=U.New("TextButton",parent,{Name=name,Text=value,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),TextSize=15,TextColor3=U.Colors.Ink,Font=Enum.Font.GothamBold,BackgroundColor3=color or U.Colors.Gold,BorderSizePixel=0,AutoButtonColor=true});U.Corner(b,14)
 U.Stroke(b,Color3.new(1,1,1),.83,1)
 U.Gradient(b,Color3.new(1,1,1),Color3.fromRGB(203,211,233),90)
 local s=U.New("UIScale",b,{Scale=1})
 b.MouseEnter:Connect(function() if not preferences.reduceMotion then Tween:Create(s,TweenInfo.new(.16,Enum.EasingStyle.Quad),{Scale=1.035}):Play() end end)
 b.MouseButton1Down:Connect(function() if not preferences.reduceMotion then Tween:Create(s,TweenInfo.new(.08),{Scale=.975}):Play() end end)
 b.MouseButton1Up:Connect(function() Tween:Create(s,TweenInfo.new(.13),{Scale=1}):Play() end)
 b.MouseLeave:Connect(function() Tween:Create(s,TweenInfo.new(.12),{Scale=1}):Play() end)
 return b
end
function U.Gradient(o,a,b,rotation) return U.New("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=rotation or 90}) end
function U.Stars(n) return string.rep("★",n)..string.rep("☆",3-n) end
 -- Restrained marquee lighting: slow color travel and soft fades, never strobes.
function U.StartLighting(canvas,settings)
 local Run=game:GetService('RunService')
 local gradients={};local bulbs={};local elapsed=0
 local spectrum=ColorSequence.new({ColorSequenceKeypoint.new(0,U.Colors.Teal),ColorSequenceKeypoint.new(.34,U.Colors.Pink),ColorSequenceKeypoint.new(.68,U.Colors.Gold),ColorSequenceKeypoint.new(1,U.Colors.Teal)})
 for _,name in ipairs({'Wallet','BrandPill','Objective','Navigation','Management','Welcome'}) do
  local panel=canvas:FindFirstChild(name)
  if panel then
   panel.BackgroundColor3=Color3.new(1,1,1)
   U.Gradient(panel,Color3.fromRGB(71,41,106),Color3.fromRGB(22,48,75),25)
   local stroke=panel:FindFirstChildOfClass('UIStroke') or U.Stroke(panel)
   stroke.Name='MarqueeStroke';stroke.Color=Color3.new(1,1,1);stroke.Thickness=1.6;stroke.Transparency=.12
   local gradient=U.New('UIGradient',stroke,{Name='OrbitGradient',Color=spectrum,Rotation=0});table.insert(gradients,gradient)
  end
 end
 local brand=canvas:FindFirstChild('BrandPill')
 if brand then
  for i=1,12 do
   local light=U.Frame(brand,'MarqueeLight'..i,0,0,4,4,i%2==0 and U.Colors.Teal or U.Colors.Pink)
   light.AnchorPoint=Vector2.new(.5,.5);light.ZIndex=2;table.insert(bulbs,light)
  end
 end
 local connection
 connection=Run.RenderStepped:Connect(function(dt)
  if not canvas.Parent then connection:Disconnect();return end
  if not settings.reduceMotion then elapsed+=math.min(dt,.1) end
  for i,g in ipairs(gradients) do g.Rotation=(elapsed*18+i*38)%360;g.Parent.Transparency=settings.reduceMotion and .18 or .14+.08*math.sin(elapsed*1.3+i) end
  for i,bulb in ipairs(bulbs) do
   local phase=((i-1)/#bulbs+elapsed/24)%1
   -- Constant-speed circulation around a rounded rectangular marquee.
   local w,h=brand.Size.X.Offset-24,brand.Size.Y.Offset-14;local d=phase*2*(w+h)
   local x,y
   if d<w then x=12+d;y=7 elseif d<w+h then x=12+w;y=7+d-w elseif d<2*w+h then x=12+2*w+h-d;y=7+h else x=12;y=7+2*(w+h)-d end
   bulb.Position=UDim2.fromOffset(x,y);bulb.BackgroundTransparency=settings.reduceMotion and .2 or .12+.25*(.5+.5*math.sin(elapsed*1.4-i*.5))
  end
 end)
end

return U
