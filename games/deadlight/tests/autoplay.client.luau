local p=game.Players.LocalPlayer
local remote=game.ReplicatedStorage.Combat
local started=os.clock()
local waves={}
while os.clock()-started<150 do
    local phase=workspace:GetAttribute("Phase")
    local wave=workspace:GetAttribute("Wave") or 0
    if phase=="Active" then waves[wave]=true end
    if phase=="Victory" then
        for i=1,5 do assert(waves[i],"Missed natural wave "..i) end
        assert(p.leaderstats.Kills.Value==50,"Expected all 50 zombies killed")
        print("DEADLIGHT_FIVE_WAVES_PASS",os.clock()-started,p.leaderstats.Kills.Value)
        return true
    end
    assert(phase~="Defeat","Autoplay died before completing waves")
    local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local root=c and c:FindFirstChild("HumanoidRootPart")
    if root and h then
        local angle=(os.clock()-started)*0.42
        h:MoveTo(Vector3.new(math.sin(angle)*27,0,math.cos(angle)*27))
        local best,distance=nil,math.huge
        for _,z in workspace.Zombies:GetChildren() do
            local head=z:FindFirstChild("Head")
            if head then local d=(head.Position-root.Position).Magnitude;if d<distance then best=head;distance=d end end
        end
        if best then remote:FireServer("Fire",best.Position) end
        if (p:GetAttribute("Ammo") or 0)==0 then remote:FireServer("Reload") end
    end
    task.wait(0.17)
end
error("Five-wave victory timed out")
