local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Config = require(RS.Shared.Config)
local Game = {enemies={}, state="Waiting", wave=0, timer=0, kills=0}
local remote, effects, folder
local state = {}
local elapsed, attackClock = 0, 0
local function status()
    workspace:SetAttribute("Phase",Game.state);workspace:SetAttribute("Wave",Game.wave)
    workspace:SetAttribute("Countdown",math.max(0,math.ceil(Game.timer)))
    workspace:SetAttribute("Enemies",#Game.enemies);workspace:SetAttribute("TeamKills",Game.kills)
end
local function living()
    local list={}
    for _,p in Players:GetPlayers() do
        local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
        if p:GetAttribute("Ready") and h and h.Health>0 and c:FindFirstChild("HumanoidRootPart") then table.insert(list,p) end
    end
    return list
end
local function body(model,name,size,offset,color)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(offset);p.Color=color
    p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false;p.Parent=model
    return p
end
function Game.spawnZombie(position, brute)
    local m=Instance.new("Model");m.Name=brute and "Brute" or "Walker"
    local green=brute and Color3.fromRGB(120,163,77) or Color3.fromRGB(105,182,136)
    local root=body(m,"Core",Vector3.new(2,2,1),Vector3.new(0,0,0),Color3.fromRGB(51,64,58));root.Transparency=1;root.CanQuery=false;m.PrimaryPart=root
    body(m,"Torso",Vector3.new(2.1,2.2,1.2),Vector3.new(0,0,0),brute and Color3.fromRGB(113,62,55) or Color3.fromRGB(52,80,76))
    body(m,"Head",Vector3.new(1.6,1.5,1.5),Vector3.new(0,1.85,0),green)
    body(m,"LeftLeg",Vector3.new(0.85,1.7,1),Vector3.new(-0.56,-1.9,0),Color3.fromRGB(35,43,49))
    body(m,"RightLeg",Vector3.new(0.85,1.7,1),Vector3.new(0.56,-1.9,0),Color3.fromRGB(35,43,49))
    body(m,"LeftArm",Vector3.new(0.7,0.8,2.1),Vector3.new(-1.5,0.5,-0.65),green)
    body(m,"RightArm",Vector3.new(0.7,0.8,2.1),Vector3.new(1.5,0.5,-0.65),green)
    for _,x in {-0.4,0.4} do local eye=body(m,"Eye",Vector3.new(0.3,0.24,0.1),Vector3.new(x,2.03,-0.78),Color3.fromRGB(255,194,65));eye.Material=Enum.Material.Neon end
    local hp=brute and 170 or 68
    m:SetAttribute("Health",hp);m:SetAttribute("MaxHealth",hp)
    local gui=Instance.new("BillboardGui");gui.Name="HealthBar";gui.Size=UDim2.fromOffset(64,10);gui.StudsOffset=Vector3.new(0,3.2,0);gui.AlwaysOnTop=true;gui.MaxDistance=100;gui.Adornee=root;gui.Parent=m
    local bg=Instance.new("Frame");bg.Size=UDim2.fromScale(1,1);bg.BackgroundColor3=Color3.fromRGB(28,34,40);bg.BorderSizePixel=0;bg.Parent=gui
    local bar=Instance.new("Frame");bar.Name="Fill";bar.Size=UDim2.fromScale(1,1);bar.BackgroundColor3=green;bar.BorderSizePixel=0;bar.Parent=bg
    m:PivotTo(CFrame.new(position));m.Parent=folder
    local enemy={model=m,pos=position,hp=hp,max=hp,brute=brute,speed=brute and 7 or 9+math.min(Game.wave,5)*0.6,attack=0,seed=math.random()*6}
    table.insert(Game.enemies,enemy);status();return enemy
end
local function clear()
    for _,e in Game.enemies do e.model:Destroy() end
    table.clear(Game.enemies)
    for _,p in workspace.Pickups:GetChildren() do p:Destroy() end
end
local function gun(player,character)
    local h=character:WaitForChild("Humanoid")
    h.WalkSpeed=20
    local s=state[player];if not s then return end
    s.ammo=Config.Magazine;s.reloading=false;s.generation+=1
    player:SetAttribute("Ammo",s.ammo);player:SetAttribute("Reloading",false)
    local tool=Instance.new("Tool");tool.Name="Outpost Rifle";tool.CanBeDropped=false;tool.ToolTip="Hold click to fire · R to reload"
    local handle=Instance.new("Part");handle.Name="Handle";handle.Size=Vector3.new(0.45,0.65,2.7);handle.Color=Color3.fromRGB(40,48,56);handle.Material=Enum.Material.Metal;handle.CanCollide=false;handle.Massless=true;handle.Parent=tool
    local tip=Instance.new("Part");tip.Name="Muzzle";tip.Size=Vector3.new(0.3,0.3,0.7);tip.Color=Color3.fromRGB(63,232,204);tip.Material=Enum.Material.Neon;tip.CanCollide=false;tip.Massless=true;tip.CFrame=handle.CFrame*CFrame.new(0,0,-1.5);tip.Parent=tool
    local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=tip;weld.Parent=tip
    tool.Grip=CFrame.new(0,-0.15,0)
    tool.Parent=player:WaitForChild("Backpack");h:EquipTool(tool)
end
local function reload(player,s)
    if s.reloading or s.ammo==Config.Magazine then return end
    s.reloading=true;player:SetAttribute("Reloading",true)
    local generation=s.generation
    task.delay(Config.ReloadTime,function()
        if state[player]~=s or s.generation~=generation then return end
        s.ammo=Config.Magazine;s.reloading=false
        player:SetAttribute("Ammo",s.ammo);player:SetAttribute("Reloading",false)
    end)
end
local function finite(v)
    return typeof(v)=="Vector3" and v.X==v.X and v.Y==v.Y and v.Z==v.Z and math.abs(v.X)<1e6 and math.abs(v.Y)<1e6 and math.abs(v.Z)<1e6
end
function Game.request(player,action,target)
    local s=state[player];if not s then return end
    if action=="Ready" then player:SetAttribute("Ready",true);return end
    local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local root=c and c:FindFirstChild("HumanoidRootPart")
    if not h or h.Health<=0 or not root or not player:GetAttribute("Ready") then return end
    if action=="Reload" then reload(player,s);return end
    if action~="Fire" or not finite(target) or not c:FindFirstChild("Outpost Rifle") then return end
    local now=os.clock()
    if s.reloading or now-s.lastShot<Config.FireInterval*0.93 then return end
    if s.ammo<=0 then reload(player,s);return end
    local origin=c.Head.Position
    local delta=target-origin
    if delta.Magnitude<0.1 then return end
    s.lastShot=now;s.ammo-=1;player:SetAttribute("Ammo",s.ammo)
    player:SetAttribute("Shots",(player:GetAttribute("Shots") or 0)+1)
    local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c,workspace.Pickups}
    local hit=workspace:Raycast(origin,delta.Unit*Config.Range,params)
    local endpoint=hit and hit.Position or origin+delta.Unit*Config.Range
    local killed,headshot=false,false
    if hit then
        for i,e in Game.enemies do
            if hit.Instance:IsDescendantOf(e.model) and e.hp>0 then
                headshot=hit.Instance.Name=="Head"
                e.hp-=Config.Damage*(headshot and 2 or 1)
                e.model:SetAttribute("Health",math.max(0,e.hp))
                e.model.HealthBar.Frame.Fill.Size=UDim2.fromScale(math.max(0,e.hp/e.max),1)
                if e.hp<=0 then
                    killed=true;table.remove(Game.enemies,i);Game.kills+=1
                    player.leaderstats.Kills.Value+=1
                    effects:FireAllClients("Pop",e.pos)
                    e.model:Destroy();status()
                end
                effects:FireClient(player,"Hit",headshot,killed)
                break
            end
        end
    end
    effects:FireAllClients("Shot",origin,endpoint,player.UserId)
end
local function pickup(pos)
    local box=Instance.new("Part");box.Name="Medkit";box.Size=Vector3.new(2,1.5,2);box.Position=pos+Vector3.new(0,1.4,0);box.Anchored=true;box.CanCollide=false;box.Color=Color3.fromRGB(62,228,180);box.Material=Enum.Material.Neon;box.Parent=workspace.Pickups
    local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(60,40);gui.AlwaysOnTop=true;gui.StudsOffset=Vector3.new(0,2,0);gui.Parent=box
    local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text="+ HEALTH";t.Font=Enum.Font.GothamBold;t.TextColor3=box.Color;t.TextSize=13;t.Parent=gui
    local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Heal +40";prompt.ObjectText="Medkit";prompt.HoldDuration=0;prompt.MaxActivationDistance=8;prompt.Parent=box
    prompt.Triggered:Connect(function(p)
        local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if box.Parent and h and h.Health>0 and h.Health<h.MaxHealth and (p.Character.HumanoidRootPart.Position-box.Position).Magnitude<10 then
            h.Health=math.min(h.MaxHealth,h.Health+40);box:Destroy()
        end
    end)
end
local function prepareWave()
    Game.wave+=1;Game.state="Active";Game.timer=0
    for i=1,4+Game.wave*2 do
        local angle=(i/(4+Game.wave*2))*math.pi*2
        Game.spawnZombie(Vector3.new(math.sin(angle)*57,2.8,math.cos(angle)*57),Game.wave>=3 and i%4==0)
    end
    for _,p in living() do p.leaderstats.Wave.Value=math.max(p.leaderstats.Wave.Value,Game.wave) end
    for _,pos in {Vector3.new(-32,0,-30),Vector3.new(32,0,34)} do pickup(pos) end
    effects:FireAllClients("Banner","WAVE "..Game.wave,"Hold the line. Clear every zombie.")
end
local function beginRound()
    clear();Game.wave=0;Game.kills=0;Game.state="Intermission";Game.timer=5
    for _,p in living() do
        p.Character.Humanoid.Health=p.Character.Humanoid.MaxHealth
        local s=state[p];s.ammo=Config.Magazine;s.reloading=false;s.generation+=1
        p:SetAttribute("Ammo",s.ammo);p:SetAttribute("Reloading",false)
    end
end
function Game.start()
    require(RS.Shared.World).build()
    folder=Instance.new("Folder");folder.Name="Zombies";folder.Parent=workspace
    local pickups=Instance.new("Folder");pickups.Name="Pickups";pickups.Parent=workspace
    remote=Instance.new("RemoteEvent");remote.Name="Combat";remote.Parent=RS
    effects=Instance.new("RemoteEvent");effects.Name="CombatFX";effects.Parent=RS
    remote.OnServerEvent:Connect(Game.request)
    local function joined(p)
        state[p]={ammo=Config.Magazine,lastShot=0,reloading=false,generation=0}
        p:SetAttribute("Ammo",Config.Magazine);p:SetAttribute("Reloading",false);p:SetAttribute("Ready",false);p:SetAttribute("Shots",0)
        local ls=Instance.new("Folder");ls.Name="leaderstats";ls.Parent=p
        for _,name in {"Kills","Wave"} do local v=Instance.new("IntValue");v.Name=name;v.Parent=ls end
        p.CharacterAdded:Connect(function(c) gun(p,c) end)
        if p.Character then task.spawn(gun,p,p.Character) end
    end
    Players.PlayerAdded:Connect(joined);for _,p in Players:GetPlayers() do joined(p) end
    Players.PlayerRemoving:Connect(function(p) state[p]=nil end)
    Players.RespawnTime=4
    status()
    RunService.Heartbeat:Connect(function(dt)
        dt=math.min(dt,0.2);elapsed+=dt;attackClock+=dt
        local alive=living()
        for _,e in Game.enemies do
            local closest,distance=nil,math.huge
            for _,p in alive do local d=(p.Character.HumanoidRootPart.Position-e.pos).Magnitude;if d<distance then closest=p;distance=d end end
            if closest then
                local target=closest.Character.HumanoidRootPart.Position
                local flat=Vector3.new(target.X-e.pos.X,0,target.Z-e.pos.Z)
                if flat.Magnitude>3.1 then e.pos+=flat.Unit*math.min(flat.Magnitude-3,e.speed*dt) end
                if flat.Magnitude>0.1 then
                    e.model:PivotTo(CFrame.lookAt(e.pos+Vector3.new(0,math.sin(elapsed*7+e.seed)*0.12,0),Vector3.new(target.X,e.pos.Y,target.Z)))
                end
                if distance<4.8 and attackClock-e.attack>1 then
                    e.attack=attackClock;closest.Character.Humanoid:TakeDamage(e.brute and 22 or 12)
                end
            end
        end
        for _,p in alive do
            local root=p.Character.HumanoidRootPart
            if math.abs(root.Position.X)>72 or math.abs(root.Position.Z)>72 or root.Position.Y< -10 then p.Character:PivotTo(CFrame.new(0,4,12)) end
        end
        if Game.state=="Waiting" then if #alive>0 then beginRound() end
        elseif Game.state=="Active" then
            if #alive==0 then Game.state="Defeat";Game.timer=10;clear();effects:FireAllClients("Banner","OUTPOST LOST","Regroup. Another chance is coming.")
            elseif #Game.enemies==0 then
                if Game.wave>=Config.Waves then Game.state="Victory";Game.timer=14;effects:FireAllClients("Banner","OUTPOST SECURED","Five waves survived. You held the line!")
                else Game.state="Intermission";Game.timer=Config.Intermission
                    for _,p in alive do p.Character.Humanoid.Health=math.min(100,p.Character.Humanoid.Health+25);reload(p,state[p]) end
                end
            end
        elseif Game.state=="Intermission" then
            Game.timer-=dt
            if #alive==0 then Game.state="Waiting";clear()
            elseif Game.timer<=0 then for _,p in pickups:GetChildren() do p:Destroy() end;prepareWave() end
        elseif Game.state=="Victory" or Game.state=="Defeat" then
            Game.timer-=dt
            if Game.timer<=0 then if #alive>0 then beginRound() else Game.state="Waiting" end end
        end
        status()
    end)
end
return Game
