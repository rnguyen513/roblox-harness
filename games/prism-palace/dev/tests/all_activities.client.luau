local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage.Prism.Remotes
local C=require(game.ReplicatedStorage.Prism.Config)
local G=require(game.ReplicatedStorage.Prism.Activities)
local Http=game:GetService("HttpService")
p:SetAttribute("QAActivities","running")
task.spawn(function()
 local state;local result;local reports={}
 local connection=R.Activity.OnClientEvent:Connect(function(event,data)
  if event=="start" then state=data;state.index=1;result=nil
  elseif event=="step" and state then state.index=data.index;state.startAt=data.startAt
  elseif event=="result" then result=data
  elseif event=="close" then state=nil end
 end)
 local function untilTrue(fn,timeout)
  local deadline=os.clock()+timeout
  repeat if fn() then return end;task.wait(.025) until os.clock()>deadline
  error("Timed out waiting for activity state")
 end
 local ok,err=pcall(function()
  for _,item in ipairs(C.Items) do
   state=nil;result=nil
   R.Action:FireServer("visit",item.id);task.wait(.65)
   R.Action:FireServer("play",item.id)
   untilTrue(function() return state and state.id==item.id end,5)
   assert(p.PlayerGui.PrismHUD.Canvas.ActivityShade.Visible,"activity UI absent: "..item.id)
   local stage=p.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage
   local themed={stage="Piano",fountain="FountainBasin",marquee="MarqueeLights"}
   if themed[item.id] then assert(stage:FindFirstChild(themed[item.id]),"missing themed stage: "..item.id) end
   local length=state.challenge.mode=="memory" and #state.challenge.sequence or 3
   for i=1,length do
    untilTrue(function() return state.index==i end,5)
    local mode=state.challenge.mode
    if mode=="timing" then
     local r=state.challenge.rounds[i]
     untilTrue(function()
      local elapsed=workspace:GetServerTimeNow()-state.startAt
      return elapsed>.35 and math.abs(G.Position(elapsed,r.period)-r.target)<.018
     end,8)
     R.Action:FireServer("answer",{token=state.token,index=i,at=workspace:GetServerTimeNow()})
    elseif mode=="memory" then
     untilTrue(function() return workspace:GetServerTimeNow()>state.startAt+#state.challenge.sequence*.72+.6 end,10)
     R.Action:FireServer("answer",{token=state.token,index=i,choice=state.challenge.sequence[i]})
    else
     untilTrue(function() return workspace:GetServerTimeNow()>state.startAt+.5 end,5)
     R.Action:FireServer("answer",{token=state.token,index=i,choice=state.challenge.rounds[i].answer})
    end
    task.wait(.34)
   end
   untilTrue(function() return result~=nil end,5)
   assert(result.stars==3,"perfect play did not earn three stars: "..item.id.." score "..result.score)
   assert(result.reward>0,"no reward")
   assert(p.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage:FindFirstChild("ResultStars"),"result screen absent")
   table.insert(reports,{id=item.id,mode=state.challenge.mode,score=result.score,stars=result.stars,reward=result.reward})
   R.Action:FireServer("cancel");task.wait(1.2)
  end
 end)
 connection:Disconnect()
 print("[Prism QA] ALL_ACTIVITIES "..Http:JSONEncode(reports))
 p:SetAttribute("QAActivityReport",Http:JSONEncode(reports))
 p:SetAttribute("QAActivities",ok and "passed" or tostring(err))
end)
return true
