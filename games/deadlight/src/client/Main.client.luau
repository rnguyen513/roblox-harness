local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local player=Players.LocalPlayer
local Config=require(RS.Shared.Config)
local combat=RS:WaitForChild("Combat")
local fx=RS:WaitForChild("CombatFX")
local mouse=player:GetMouse()
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) end)
local teal=Color3.fromRGB(73,235,202)
local amber=Color3.fromRGB(255,191,83)
local ink=Color3.fromRGB(16,25,34)
local white=Color3.fromRGB(232,242,244)
local gui=Instance.new("ScreenGui");gui.Name="DeadlightHUD";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=player:WaitForChild("PlayerGui")
local function corner(parent,r) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,r or 10);c.Parent=parent end
local function panel(name,size,pos,anchor)
    local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos;f.AnchorPoint=anchor or Vector2.zero;f.BackgroundColor3=ink;f.BackgroundTransparency=0.12;f.BorderSizePixel=0;f.Parent=gui;corner(f)
    local s=Instance.new("UIStroke");s.Color=Color3.fromRGB(65,89,101);s.Transparency=0.3;s.Parent=f
    return f
end
local function label(parent,name,text,size,pos,fontSize,color)
    local l=Instance.new("TextLabel");l.Name=name;l.Size=size;l.Position=pos;l.BackgroundTransparency=1;l.Text=text;l.TextColor3=color or white;l.Font=Enum.Font.GothamBold;l.TextSize=fontSize or 18;l.TextXAlignment=Enum.TextXAlignment.Left;l.Parent=parent;return l
end
local function button(parent,name,text,size,pos)
    local b=Instance.new("TextButton");b.Name=name;b.Size=size;b.Position=pos;b.BackgroundColor3=teal;b.TextColor3=ink;b.Font=Enum.Font.GothamBold;b.TextSize=18;b.Text=text;b.AutoButtonColor=true;b.Parent=parent;corner(b,8);return b
end
local top=panel("Round",UDim2.fromOffset(320,78),UDim2.new(0.5,0,0,14),Vector2.new(0.5,0))
local wave=label(top,"Wave","DEADLIGHT  /  LAST OUTPOST",UDim2.new(1,-28,0,28),UDim2.fromOffset(14,8),18,teal)
local phase=label(top,"Phase","Deploy to begin",UDim2.new(1,-28,0,24),UDim2.fromOffset(14,41),14)
local vitals=panel("Vitals",UDim2.fromOffset(240,91),UDim2.new(0,18,1,-20),Vector2.new(0,1))
local hp=label(vitals,"Health","HEALTH  100",UDim2.new(1,-24,0,25),UDim2.fromOffset(12,7),15,teal)
local track=Instance.new("Frame");track.Name="Track";track.Size=UDim2.new(1,-24,0,7);track.Position=UDim2.fromOffset(12,37);track.BackgroundColor3=Color3.fromRGB(47,60,68);track.BorderSizePixel=0;track.Parent=vitals;corner(track,4)
local fill=Instance.new("Frame");fill.Name="Fill";fill.Size=UDim2.fromScale(1,1);fill.BackgroundColor3=teal;fill.BorderSizePixel=0;fill.Parent=track;corner(fill,4)
local score=label(vitals,"Score","0 KILLS   /   SURVIVE 5 WAVES",UDim2.new(1,-24,0,22),UDim2.fromOffset(12,57),12)
local weapon=panel("Weapon",UDim2.fromOffset(210,91),UDim2.new(1,-18,1,-20),Vector2.new(1,1))
label(weapon,"Name","OUTPOST RIFLE",UDim2.new(1,-24,0,24),UDim2.fromOffset(12,7),13,teal)
local ammo=label(weapon,"Ammo","24 / 24",UDim2.new(1,-24,0,36),UDim2.fromOffset(12,29),28)
local reloadButton=button(gui,"Reload","R  RELOAD",UDim2.fromOffset(142,40),UDim2.new(1,-160,1,-165))
reloadButton.BackgroundColor3=Color3.fromRGB(45,61,72);reloadButton.TextColor3=white;reloadButton.TextSize=14
local fireButton=button(gui,"Fire","FIRE",UDim2.fromOffset(100,70),UDim2.new(1,-120,1,-250))
fireButton.Visible=UIS.TouchEnabled
local hint=label(gui,"Controls","WASD  MOVE     •     HOLD CLICK  FIRE     •     R  RELOAD     •     E  MEDKIT",UDim2.fromOffset(620,24),UDim2.new(0.5,-310,1,-28),12,Color3.fromRGB(169,192,201));hint.TextXAlignment=Enum.TextXAlignment.Center
local cross=label(gui,"Crosshair","+",UDim2.fromOffset(32,32),UDim2.new(0.5,-16,0.5,-16),28,teal);cross.TextXAlignment=Enum.TextXAlignment.Center
local hitmark=label(gui,"Hitmarker","×",UDim2.fromOffset(40,40),UDim2.new(0.5,-20,0.5,-20),34,amber);hitmark.TextXAlignment=Enum.TextXAlignment.Center;hitmark.Visible=false
local message=label(gui,"Announcement","",UDim2.new(1,-40,0,44),UDim2.new(0,20,0.24,0),28,amber);message.TextXAlignment=Enum.TextXAlignment.Center
local subtitle=label(gui,"AnnouncementDetail","",UDim2.new(1,-40,0,28),UDim2.new(0,20,0.24,43),14);subtitle.TextXAlignment=Enum.TextXAlignment.Center
local menu=panel("Briefing",UDim2.fromOffset(500,342),UDim2.new(0.5,0,0.5,0),Vector2.new(0.5,0.5));menu.ZIndex=5
for _,c in menu:GetChildren() do if c:IsA("GuiObject") then c.ZIndex=6 end end
local accent=label(menu,"Tag","CO-OP SURVIVAL  /  SECTOR 07",UDim2.new(1,-48,0,24),UDim2.fromOffset(24,20),12,teal)
local title=label(menu,"Title","DEADLIGHT",UDim2.new(1,-48,0,54),UDim2.fromOffset(24,50),42)
label(menu,"Subtitle","LAST OUTPOST",UDim2.new(1,-48,0,28),UDim2.fromOffset(24,108),18,amber)
local instructions=label(menu,"Instructions","Hold the line through five zombie waves.\nAim for heads. Reload before they get close.\nGrab a glowing medkit when health runs low.",UDim2.new(1,-48,0,84),UDim2.fromOffset(24,153),16);instructions.TextWrapped=true;instructions.TextYAlignment=Enum.TextYAlignment.Top;instructions.Font=Enum.Font.Gotham
local deploy=button(menu,"Deploy","DEPLOY  →",UDim2.new(1,-48,0,50),UDim2.fromOffset(24,260))
for _,c in menu:GetChildren() do if c:IsA("GuiObject") then c.ZIndex=6 end end
local ready=false
local held=false
local mobileAim=false
local shotClock=0
local flashClock=0
local bannerUntil=0
local function deployNow()
    if ready then return end
    ready=true;menu.Visible=false;combat:FireServer("Ready")
end
deploy.Activated:Connect(deployNow)
reloadButton.Activated:Connect(function() combat:FireServer("Reload") end)
fireButton.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then held=true;mobileAim=true end end)
fireButton.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then held=false end end)
UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.KeyCode==Enum.KeyCode.Return and not ready then deployNow() end
    if input.KeyCode==Enum.KeyCode.R or input.KeyCode==Enum.KeyCode.ButtonX then combat:FireServer("Reload") end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then held=true;mobileAim=false end
    if input.KeyCode==Enum.KeyCode.ButtonR2 then held=true;mobileAim=true end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch or i.KeyCode==Enum.KeyCode.ButtonR2 then held=false end
end)
UIS.WindowFocusReleased:Connect(function() held=false end)
local function target()
    local camera=workspace.CurrentCamera
    if mobileAim then
        local best,distance=nil,math.huge
        for _,z in workspace.Zombies:GetChildren() do
            local head=z:FindFirstChild("Head")
            if head then
                local point,onScreen=camera:WorldToViewportPoint(head.Position)
                local d=(Vector2.new(point.X,point.Y)-camera.ViewportSize/2).Magnitude
                if onScreen and d<distance then best=head.Position;distance=d end
            end
        end
        if best then return best end
        return camera.CFrame.Position+camera.CFrame.LookVector*Config.Range
    end
    return mouse.Hit.Position
end
local function trace(a,b)
    if (b-a).Magnitude<0.1 then return end
    local p=Instance.new("Part");p.Name="Tracer";p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Material=Enum.Material.Neon;p.Color=amber
    p.Size=Vector3.new(0.065,0.065,(b-a).Magnitude);p.CFrame=CFrame.lookAt((a+b)/2,b);p.Parent=workspace
    Tween:Create(p,TweenInfo.new(0.13),{Transparency=1}):Play();Debris:AddItem(p,0.15)
end
fx.OnClientEvent:Connect(function(kind,a,b,c)
    if kind=="Shot" then
        trace(a,b)
        if c==player.UserId then
            local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/impact_explosion_03.mp3";sound.Volume=0.12;sound.PlaybackSpeed=2; sound.Parent=game:GetService("SoundService");sound:Play();Debris:AddItem(sound,1)
        end
    elseif kind=="Hit" then flashClock=os.clock()+0.15;hitmark.TextColor3=b and teal or amber;hitmark.Visible=true
    elseif kind=="Pop" then
        for _=1,7 do
            local p=Instance.new("Part");p.Size=Vector3.new(0.3,0.3,0.3);p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.Material=Enum.Material.Neon;p.Color=teal;p.Position=a;p.Parent=workspace
            Tween:Create(p,TweenInfo.new(0.35),{Position=a+Vector3.new(math.random(-3,3),math.random(1,4),math.random(-3,3)),Transparency=1}):Play();Debris:AddItem(p,0.4)
        end
    elseif kind=="Banner" then message.Text=a;subtitle.Text=b;bannerUntil=os.clock()+3.5 end
end)
local function responsive()
    local v=workspace.CurrentCamera.ViewportSize
    local compact=v.X<850
    hint.Visible=v.X>=1250 and not UIS.TouchEnabled
    local scale=menu:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",menu);scale.Scale=math.min(1,(v.X-32)/500,(v.Y-60)/342)
    vitals.Size=UDim2.fromOffset(compact and 180 or 240,91)
    weapon.Size=UDim2.fromOffset(compact and 150 or 210,91)
    top.Size=UDim2.fromOffset(math.min(320,v.X-24),78)
end
Run.RenderStepped:Connect(function(dt)
    responsive()
    local character=player.Character;local h=character and character:FindFirstChildOfClass("Humanoid")
    local health=h and h.Health or 0
    hp.Text=health>0 and ("HEALTH  "..math.ceil(health)) or "DOWN  /  RESPAWNING"
    fill.Size=UDim2.fromScale(health/100,1);fill.BackgroundColor3=health<35 and amber or teal
    ammo.Text=player:GetAttribute("Reloading") and "RELOADING…" or string.format("%02d / %d",player:GetAttribute("Ammo") or 0,Config.Magazine)
    local ls=player:FindFirstChild("leaderstats");score.Text=(ls and ls.Kills.Value or 0).." KILLS  /  5 WAVES"
    local w=workspace:GetAttribute("Wave") or 0
    local p=workspace:GetAttribute("Phase") or "Waiting"
    wave.Text=string.format("WAVE %02d / 05   •   %s",w,p=="Active" and "HOLD THE LINE" or string.upper(p))
    if p=="Active" then phase.Text=(workspace:GetAttribute("Enemies") or 0).." zombies remaining  /  Aim for heads"
    elseif p=="Intermission" then phase.Text="Next wave in "..(workspace:GetAttribute("Countdown") or 0).."s  /  Reload & regroup"
    elseif p=="Victory" then phase.Text="Outpost secured! Next round in "..(workspace:GetAttribute("Countdown") or 0).."s"
    elseif p=="Defeat" then phase.Text="Outpost lost. Retry in "..(workspace:GetAttribute("Countdown") or 0).."s"
    else phase.Text="Deploy to begin  /  Solo or co-op" end
    if not UIS.TouchEnabled and not mobileAim then cross.Position=UDim2.fromOffset(mouse.X-16,mouse.Y-16);hitmark.Position=UDim2.fromOffset(mouse.X-20,mouse.Y-20) end
    cross.Visible=ready and health>0;hitmark.Visible=flashClock>os.clock()
    if os.clock()>bannerUntil then message.Text="";subtitle.Text="" end
    shotClock+=dt
    if held and ready and health>0 and shotClock>=Config.FireInterval then shotClock=0;combat:FireServer("Fire",target()) end
end)
