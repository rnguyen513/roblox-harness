if not game:GetService("RunService"):IsStudio() then return end
local test=game:GetService("StudioTestService")
if test:GetTestArgs()~="DeadlightCoop" then return end
local deadline=os.clock()+60
while os.clock()<deadline do
    local players=game.Players:GetPlayers()
    if #players==2 and workspace:GetAttribute("Phase")=="Active" then
        local ok=true
        for _,p in players do
            if not p:GetAttribute("Ready") or (p:GetAttribute("Shots") or 0)<1 or p:GetAttribute("Ammo")~=23 then ok=false end
        end
        if ok then test:EndTest({passed=true,players=2,enemies=#workspace.Zombies:GetChildren(),wave=workspace:GetAttribute("Wave")});return end
    end
    task.wait(0.1)
end
test:EndTest({passed=false,error="Both clients must deploy and independently fire"})
