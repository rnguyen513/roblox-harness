-- Long-running Studio balance probe: normal starting profile, actual purchases and income.
-- Movement is automated; no money, materials, upgrades or damage are injected.
assert(game:GetService("RunService"):IsStudio())
assert(workspace:GetAttribute("EarnedRunStatus")~="running","an earned run is already active")
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local qa=game.ServerScriptService.EpicBossBattleServer:WaitForChild("StudioQA")
local p=game.Players:GetPlayers()[1];assert(p and p:GetAttribute("ProfileReady"))
local initial=qa:Invoke("snapshot",p)
assert(next(initial.machines)==nil and initial.credits==C.StartCredits and initial.damage==0,"requires untouched starting profile")
local start=os.clock();local log={};local H=game:GetService("HttpService")
workspace:SetAttribute("EarnedRunStatus","running")
local function record(event,extra)
 local d=qa:Invoke("snapshot",p);local info=qa:Invoke("inspect",p)
 table.insert(log,{seconds=math.floor(os.clock()-start),event=event,extra=extra,credits=d.credits,ore=d.ore,bestBoss=d.bestBoss,damage=d.damage,wave=info.wave,army=info.army,materials=d.materials})
 workspace:SetAttribute("EarnedRunLog",H:JSONEncode(log))
end
task.spawn(function()
 local ok,err=pcall(function()
  local plot=workspace.Battlefield.Factories:FindFirstChild("Factory"..p:GetAttribute("Plot"))
  record("started")
  for _,machine in ipairs(C.Machines) do
   local lastReport=os.clock()
   while true do
    assert(p.Parent,"test player left")
    assert(os.clock()-start<2400,"40-minute progression limit exceeded")
    local d=qa:Invoke("snapshot",p)
    if d.credits>=machine.cost and d.ore>=machine.ore and p.Character then
     p.Character:PivotTo(plot.Pads[machine.id].CFrame*CFrame.new(0,4,3))
     if qa:Invoke("purchase",p,{id=machine.id,plot=plot:GetAttribute("Index")}) then record("purchased",machine.id);break end
    end
    if os.clock()-lastReport>30 then record("saving for",machine.id);lastReport=os.clock() end
    task.wait(1)
   end
   task.wait(1)
  end
  record("foundry complete")
  workspace:SetAttribute("EarnedRunStatus","complete")
 end)
 if not ok then record("failed",tostring(err));workspace:SetAttribute("EarnedRunStatus","failed");warn(err) end
end)
return true
