if not game:GetService("RunService"):IsStudio() then return end
if game:GetService("StudioTestService"):GetTestArgs()~="PrismMultiplayer" then return end
local p=game.Players.LocalPlayer
local r=game.ReplicatedStorage:WaitForChild("Prism"):WaitForChild("Remotes"):WaitForChild("Action")
print("[Prism QA] client ready",p.Name)
local function untilAck(send,check)
 local deadline=os.clock()+30
 repeat send();task.wait(1) until check() or os.clock()>deadline
 return check()
end
repeat task.wait(.1) until p:GetAttribute("Cash")~=nil and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
local selected=workspace.PrismWorld.Plots:FindFirstChild("Plot"..(math.abs(p.UserId)%2+1))
p.Character:PivotTo(CFrame.new(selected.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(1)
if not untilAck(function() r:FireServer("claim") end,function() return (p:GetAttribute("PlotId") or 0)>0 end) then return end
print("[Prism QA] claimed",p.Name,p:GetAttribute("PlotId"))
local own=workspace.PrismWorld.Plots:FindFirstChild("Plot"..p:GetAttribute("PlotId"))
p.Character:PivotTo(CFrame.new(own.DevelopmentSites.foundation.Anchor.Position+Vector3.new(0,3,0)));task.wait(1)
if not untilAck(function() r:FireServer('develop','foundation') end,function() return own:GetAttribute('FoundationBuilt')==true end) then return end
p.Character:PivotTo(CFrame.new(own.HostDesk.Position+Vector3.new(0,1.5,5)));task.wait(1)
for n=1,2 do
 if not untilAck(function() r:FireServer("host") end,function() return (p:GetAttribute("GuestsHosted") or 0)>=n end) then return end
end
print("[Prism QA] hosted",p.Name,p:GetAttribute("GuestsHosted"))
p.Character:PivotTo(CFrame.new(own.Blueprints.slots.Anchor.Position+Vector3.new(0,1.5,2)));task.wait(1)
untilAck(function() r:FireServer("buy","slots") end,function() return p:GetAttribute("BuiltCount")==1 end)
-- Duplicate claim and out-of-order purchase cannot hijack a plot or skip progression.
r:FireServer("claim");task.wait(.3);r:FireServer("buy","crown")
print("[Prism QA] built",p.Name,p:GetAttribute("BuiltCount"))

untilAck(function() r:FireServer("theme",p:GetAttribute("PlotId")) end,function() return p:GetAttribute("Theme")==p:GetAttribute("PlotId") end)
local report=game.ReplicatedStorage.Prism.Remotes:WaitForChild("MultiplayerQA")
local function mark(value) report:FireServer(value) end
repeat task.wait(.1) until p:GetAttribute("QACrossOwnerPhase")==true
mark("phase-start")
local other
for _,plot in ipairs(workspace.PrismWorld.Plots:GetChildren()) do
 if plot:GetAttribute("OwnerId")~=p.UserId and plot:GetAttribute("OwnerId")~=0 then other=plot;break end
end
if not other then mark("missing-other");return end
local guestsReady=untilAck(function() end,function()
 local ownCount,otherCount=0,0
 local folder=workspace:FindFirstChild('PrismGuests');if not folder then return false end
 for _,g in ipairs(folder:GetChildren()) do if not g:GetAttribute('Staff') then
  if g:GetAttribute('PlotId')==own:GetAttribute('PlotId') then ownCount+=1 elseif g:GetAttribute('PlotId')==other:GetAttribute('PlotId') then otherCount+=1 end
 end end
 return ownCount==2 and otherCount==2 and own:GetAttribute('GuestsWelcomed')==2 and other:GetAttribute('GuestsWelcomed')==2
end)
if not guestsReady then mark('guest-counts-failed');return end
print('[Prism QA] both owners guest counts visible',p.Name)
assert(game.ReplicatedStorage.Prism.Remotes.MultiplayerPositionQA:InvokeServer(other:GetAttribute('PlotId')))
task.wait(1);r:FireServer("play","slots");task.wait(1)
if p:GetAttribute("ActivityId")~=nil then mark("foreign-started");return end
mark("foreign-denied")
assert(game.ReplicatedStorage.Prism.Remotes.MultiplayerPositionQA:InvokeServer(own:GetAttribute('PlotId')));task.wait(1)
mark("own-near")
if not untilAck(function() r:FireServer("play","slots") end,function() return p:GetAttribute("ActivityId")=="slots" end) then mark("own-play-failed");return end
mark("own-playing")
r:FireServer("cancel");task.wait(.7)
mark("passed")
