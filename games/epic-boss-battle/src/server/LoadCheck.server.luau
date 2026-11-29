-- Full-capacity integration fixture. Absent from normal and published sessions.
if not game:GetService("RunService"):IsStudio() then return end
local Test=game:GetService("StudioTestService")
if Test:GetTestArgs()~="FoundryLoad" then return end
local Players=game:GetService("Players")
local function waitFor(fn,seconds)
 local deadline=os.clock()+seconds
 repeat if fn() then return true end;task.wait(.25) until os.clock()>deadline
 return false
end
local ok,result=pcall(function()
 assert(workspace:GetAttribute("FoundryCloudQA")==nil,"cloud fixture must be cleared")
 assert(waitFor(function()
  local ps=Players:GetPlayers();if #ps~=4 then return false end
  for _,p in ipairs(ps) do if not p:GetAttribute("ProfileReady") or not p.Character then return false end end
  return true
 end,90),"Four ready clients required")
 local qa=script.Parent:WaitForChild("StudioQA",15);local ps=Players:GetPlayers();local plots={}
 for index,p in ipairs(ps) do
  local plot=p:GetAttribute("Plot");assert(not plots[plot],"duplicate plot");plots[plot]=true
  qa:Invoke("fixture",p,{schema=3,bestBoss=15,credits=1000*index,materials={cores=1000},machines={command=true},upgrades={armor=4,production=6},tutorialSeen=true,settings={sound=false}})
 end
 qa:Invoke("spawnBoss",ps[1]);qa:Invoke("configureBoss",ps[1],{kind=1,health=1000000000,delay=900})
 local reports={}
 local remote=Instance.new("RemoteEvent");remote.Name="FoundryLoadReport";remote.Parent=game.ReplicatedStorage
 remote.OnServerEvent:Connect(function(p,data) if type(data)=="table" then reports[p.UserId]=data end end)
 assert(waitFor(function() return #workspace.Battlefield.Units:GetChildren()==80 end,100),"All four factories must fill twenty field slots")
 task.wait(12)
 task.delay(4,function() for _,p in ipairs(ps) do for _,id in ipairs({"turret","missiles","ion","air"}) do assert(qa:Invoke("support",p,id),"support activation during load") end end end)
 for _,p in ipairs(ps) do p:SetAttribute("LoadTestStage","measure") end
 assert(waitFor(function() for _,p in ipairs(ps) do if not reports[p.UserId] then return false end end;return true end,45),"Every client must report its replicated scene")
 local players={}
 for _,p in ipairs(ps) do
  local d=qa:Invoke("snapshot",p);local r=reports[p.UserId]
  assert(d.damage>0,"every army must contribute to the shared boss")
  assert(r.units==80 and r.visuals==80 and r.factories==4 and r.machines==32 and r.geometryValid,"incomplete client scene")
  table.insert(players,{userId=p.UserId,plot=p:GetAttribute("Plot"),damage=d.damage,army=qa:Invoke("inspect",p).army,client=r})
  p:SetAttribute("LoadTestStage","done")
 end
 return {passed=true,players=players,units=#workspace.Battlefield.Units:GetChildren(),factories=4}
end)
Test:EndTest(ok and result or {passed=false,error=tostring(result)})
