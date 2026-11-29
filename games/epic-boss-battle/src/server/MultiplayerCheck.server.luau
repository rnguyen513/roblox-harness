-- Runs only when explicitly invoked by the local integration manifest.
local RunService=game:GetService("RunService")
if not RunService:IsStudio() then return end
local Test=game:GetService("StudioTestService")
if Test:GetTestArgs()~="FoundryCooperation" then return end
local Players=game:GetService("Players")
local function waitFor(condition,seconds)
 local untilTime=os.clock()+seconds
 repeat if condition() then return true end;task.wait(.15) until os.clock()>untilTime
 return false
end
local ok,result=pcall(function()
 assert(waitFor(function()
  local ps=Players:GetPlayers();if #ps~=2 then return false end
  for _,p in ipairs(ps) do if not p:GetAttribute("ProfileReady") or not p.Character or not p.Character:FindFirstChild("HumanoidRootPart") then return false end end
  return true
 end,60),"Two ready players required: "..game.HttpService:JSONEncode((function()
  local result={};for _,p in ipairs(Players:GetPlayers()) do table.insert(result,{name=p.Name,ready=p:GetAttribute("ProfileReady"),plot=p:GetAttribute("Plot"),character=p.Character~=nil}) end;return result
 end)()))
 local qa=script.Parent:WaitForChild("StudioQA",15);assert(qa)
 local ps=Players:GetPlayers();assert(ps[1]:GetAttribute("Plot")~=ps[2]:GetAttribute("Plot"),"Factories must be independent")
 for i,p in ipairs(ps) do
  qa:Invoke("fixture",p,{credits=1000*i,ore=100,machines={barracks=true},tutorialSeen=true})
  local plot=workspace.Battlefield.Factories["Factory"..p:GetAttribute("Plot")]
  p.Character:PivotTo(plot.UpgradeTerminal.CFrame*CFrame.new(0,4,5))
  p:SetAttribute("TestStage","configure");p:SetAttribute("TestIndex",i)
 end
 assert(waitFor(function()
  for _,p in ipairs(ps) do local d=qa:Invoke("snapshot",p);if d.settings.sound~=false or d.productionEnabled.rifle~=false then return false end end
  return true
 end,20),"Both clients must configure their own production through remotes")
 assert(qa:Invoke("snapshot",ps[1]).credits==1000 and qa:Invoke("snapshot",ps[2]).credits==2000,"Balances remain isolated")
 local foreign=ps[2]:GetAttribute("Plot")
 assert(not qa:Invoke("purchase",ps[1],{id="smelter",plot=foreign}),"Foreign purchases rejected")
 for i,p in ipairs(ps) do
  p.Character:PivotTo(CFrame.new((i==1 and -1 or 1)*52,5,0));p:SetAttribute("TestStage","fire")
 end
 assert(waitFor(function()
  for _,p in ipairs(ps) do if (p:GetAttribute("ShotsFired") or 0)<3 then return false end end;return true
 end,25),"Both clients must fire real equipped rifles")
 local a=qa:Invoke("snapshot",ps[1]);local b=qa:Invoke("snapshot",ps[2])
 assert(a.damage>0 and b.damage>0 and a.credits>1000 and b.credits>2000,"Each player's damage earns their own credits")
 for _,p in ipairs(ps) do p:SetAttribute("TestStage","done") end
 return {passed=true,players=2,plots={ps[1]:GetAttribute("Plot"),ps[2]:GetAttribute("Plot")},damage={a.damage,b.damage},shots={ps[1]:GetAttribute("ShotsFired"),ps[2]:GetAttribute("ShotsFired")},balances={a.credits,b.credits}}
end)
if ok then Test:EndTest(result) else Test:EndTest({passed=false,error=tostring(result)}) end
