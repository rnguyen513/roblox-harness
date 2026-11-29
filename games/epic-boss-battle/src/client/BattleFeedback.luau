local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local Tween=game:GetService("TweenService")
local F={}
local colors={STATION=Color3.fromRGB(90,230,255),ABILITY=Color3.fromRGB(193,132,255),WEAPON=Color3.fromRGB(255,193,73)}
local function text(parent,name,value,y,size,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Size=UDim2.new(1,-30,0,32);t.Position=UDim2.fromOffset(15,y);t.BackgroundTransparency=1;t.Text=value;t.TextColor3=color;t.TextSize=size;t.Font=Enum.Font.GothamBold;t.TextWrapped=true;t.Parent=parent;return t
end
local function card(parent,name,width,height,y,color)
 local f=Instance.new("Frame");f.Name=name;f.AnchorPoint=Vector2.new(.5,.5);f.Size=UDim2.fromOffset(width,height);f.Position=UDim2.fromScale(.5,y);f.BackgroundColor3=Color3.fromRGB(21,32,55);f.BackgroundTransparency=.08;f.BorderSizePixel=0;f.Visible=false;f.ZIndex=15;f.Parent=parent
 local corner=Instance.new("UICorner",f);corner.CornerRadius=UDim.new(0,14)
 local stroke=Instance.new("UIStroke",f);stroke.Color=color;stroke.Thickness=2
 local gradient=Instance.new("UIGradient",f);gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(131,108,174));gradient.Rotation=25
 return f
end
function F.new(hud,net)
 local victory=card(hud.layout,"VictoryReport",330,92,.3,colors.WEAPON)
 text(victory,"Title","BOSS DEFEATED",8,21,Color3.fromRGB(245,247,255))
 local reward=text(victory,"Reward","",43,28,colors.WEAPON)
 local unlock=card(hud.layout,"UnlockCelebration",390,96,.55,colors.ABILITY)
 text(unlock,"Header","NEW UNLOCKS",7,14,colors.ABILITY)
 local rows=Instance.new("ScrollingFrame");rows.Name="Unlocks";rows.BackgroundTransparency=1;rows.BorderSizePixel=0;rows.ScrollBarThickness=3;rows.ScrollBarImageColor3=colors.ABILITY;rows.Position=UDim2.fromOffset(10,43);rows.Size=UDim2.new(1,-20,1,-50);rows.Parent=unlock
 local scale=Instance.new("UIScale",unlock);local serial=0
 net.Effects.OnClientEvent:Connect(function(kind,data)
  if kind=="bossPhase" then hud:Notice("PHASE "..data.stage.."  •  "..data.name);return end
  if kind~="reward" and kind~="prestigeUnlock" then return end
  serial+=1;local current=serial;reward.Text="+"..C.Format(data.credits).." CR";victory.Visible=kind=="reward" and not hud.briefing.frame.Visible
  rows:ClearAllChildren();unlock.Visible=false
  local list=data.unlocks or {}
  if #list>0 then
   unlock.Size=UDim2.fromOffset(390,54+math.min(3,#list)*34);rows.CanvasSize=UDim2.fromOffset(0,#list*34);rows.CanvasPosition=Vector2.zero
   for i,item in ipairs(list) do
    local label=text(rows,item.kind,item.name,(i-1)*34,15,colors[item.kind] or colors.ABILITY);label.Size=UDim2.new(1,-30,0,30)
   end
   task.delay(.55,function()
    if current~=serial or hud.briefing.frame.Visible then return end
    unlock.Visible=true;local reduced=hud.data and hud.data.profile.settings.reducedMotion
    scale.Scale=reduced and 1 or .7
    if not reduced then
     Tween:Create(scale,TweenInfo.new(.5,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
     for i=1,16 do
      local spark=Instance.new("Frame");spark.Name="UnlockSpark";spark.Size=UDim2.fromOffset(5,10);spark.Position=UDim2.fromScale(.5,.5);spark.BackgroundColor3=({colors.STATION,colors.ABILITY,colors.WEAPON})[(i-1)%3+1];spark.BorderSizePixel=0;spark.Parent=unlock
      Tween:Create(spark,TweenInfo.new(.8),{Position=UDim2.new(.5,math.cos(i)*230,.5,math.sin(i)*120),Rotation=i*43,BackgroundTransparency=1}):Play();game.Debris:AddItem(spark,.9)
     end
    end
   end)
  end
  task.delay(2.7,function() if current==serial then victory.Visible=false end end)
  task.delay(6,function() if current==serial then unlock.Visible=false end end)
 end)
 return victory
end
return F
