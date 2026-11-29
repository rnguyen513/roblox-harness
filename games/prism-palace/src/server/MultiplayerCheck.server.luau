if not game:GetService("RunService"):IsStudio() then return end
local test=game:GetService("StudioTestService")
if test:GetTestArgs()~="PrismMultiplayer" then return end
local remotes=game.ReplicatedStorage:WaitForChild("Prism"):WaitForChild("Remotes")
local report=Instance.new("RemoteEvent");report.Name="MultiplayerQA";report.Parent=remotes
report.OnServerEvent:Connect(function(p,stage) if p:GetAttribute("QACrossOwnerPhase")==true then p:SetAttribute("QACrossOwnerStage",tostring(stage));if stage=="passed" then p:SetAttribute("QACrossOwnerPassed",true) end end end)
-- Test-only positioning establishes server coordinates before ownership assertions.
-- Client teleport replication can otherwise arrive after the tested remote request.
local positioning=Instance.new('RemoteFunction');positioning.Name='MultiplayerPositionQA';positioning.Parent=remotes
positioning.OnServerInvoke=function(p,plotId)
 local plot=workspace.PrismWorld.Plots:FindFirstChild('Plot'..tostring(plotId))
 local station=plot and plot.Built:FindFirstChild('slots');local anchor=station and station:FindFirstChild('Interaction')
 local char=p.Character;local root=char and char:FindFirstChild('HumanoidRootPart')
 if not root or not anchor then return false end
 char.Humanoid.Sit=false;root:SetNetworkOwner(nil)
 char:PivotTo(CFrame.new(anchor.Position+Vector3.new(0,2.8,4)))
 root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
 task.delay(3,function() if root.Parent then root:SetNetworkOwnershipAuto() end end)
 return true
end
local deadline=os.clock()+100
while os.clock()<deadline do
 local players=game.Players:GetPlayers()
 if #players==2 then
  local ready=true;local ids={}
  for _,p in ipairs(players) do
   local id=p:GetAttribute("PlotId") or 0
   if id==0 or ids[id] or p:GetAttribute("BuiltCount")~=1 or p:GetAttribute("Income")~=5 or (p:GetAttribute("GuestsHosted") or 0)~=2 or p:GetAttribute("Theme")~=id then ready=false end
   ids[id]=true
   if id>0 then
    local plot=workspace.PrismWorld.Plots:FindFirstChild("Plot"..id)
    if not plot or plot:GetAttribute("OwnerId")~=p.UserId or #plot.Built:GetChildren()~=1 or plot:GetAttribute("HouseStyle")~=id then ready=false end
   end
  end
  if ready then
   for _,p in ipairs(players) do p:SetAttribute("QACrossOwnerPhase",true) end
   local endAt=os.clock()+65
   repeat task.wait(.2) until (players[1]:GetAttribute("QACrossOwnerPassed")==true and players[2]:GetAttribute("QACrossOwnerPassed")==true) or os.clock()>endAt
   local isolated=true
   for _,p in ipairs(players) do if p:GetAttribute("QACrossOwnerPassed")~=true or p:GetAttribute("MasteryStars")~=0 or p:GetAttribute("ActivityId")~=nil then isolated=false end end
   if not isolated then local details={};for _,p in ipairs(players) do table.insert(details,{name=p.Name,stage=p:GetAttribute("QACrossOwnerStage"),activity=p:GetAttribute("ActivityId"),position=tostring(p.Character.HumanoidRootPart.Position)}) end;test:EndTest({passed=false,error="Attraction ownership isolation failed",details=details});return end
   local summary={};for _,p in ipairs(players) do table.insert(summary,{userId=p.UserId,plot=p:GetAttribute("PlotId"),built=p:GetAttribute("BuiltCount"),income=p:GetAttribute("Income"),cash=p:GetAttribute("Cash"),theme=p:GetAttribute("Theme")}) end
   print("[Prism Palace] MULTIPLAYER_PASS: two owners, two separate plots, independent incomes")
   test:EndTest({passed=true,players=2,guestCountsReplicated=true,crossOwnerDenied=true,ownActivityPlayable=true,profiles=summary});return
  end
 end
 task.wait(.2)
end
local summary={};for _,p in ipairs(game.Players:GetPlayers()) do table.insert(summary,{userId=p.UserId,plot=p:GetAttribute("PlotId"),built=p:GetAttribute("BuiltCount"),income=p:GetAttribute("Income"),cash=p:GetAttribute("Cash"),hosted=p:GetAttribute("GuestsHosted"),position=p.Character and tostring(p.Character:GetPivot().Position)}) end
test:EndTest({profiles=summary,passed=false,error="Two clients must claim distinct plots, host two guests and build independently",players=#game.Players:GetPlayers()})
