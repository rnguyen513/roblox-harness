local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage.Prism.Remotes
local C=require(game.ReplicatedStorage.Prism.Config)
local G=require(game.ReplicatedStorage.Prism.Activities)
local Http=game:GetService('HttpService')
p:SetAttribute('QAActivities','running')
task.spawn(function()
 local state,result;local reports={};local phase='setup';local notices={}
 local noticesConnection=R.Notice.OnClientEvent:Connect(function(msg) table.insert(notices,tostring(msg)) end)
 local con=R.Activity.OnClientEvent:Connect(function(event,data)
  if event=='start' then state=data;state.index=1;result=nil
  elseif event=='step' and state then state.index=data.index;state.startAt=data.startAt
  elseif event=='result' then result=data
  elseif event=='close' then state=nil end
 end)
 local function waitFor(fn,timeout)
  local deadline=os.clock()+timeout
  repeat if fn() then return end;task.wait(.015) until os.clock()>deadline
  error('Timed out '..phase..': '..tostring(state and state.id)..' / '..tostring(state and state.index)..' root='..tostring(p.Character.HumanoidRootPart.Position)..' messages='..Http:JSONEncode(notices))
 end
 local function solve(r)
  if r.kind=='memory' then return r.sequence[r.step]
  elseif r.kind=='recipe' then return r.recipe[r.step]
  elseif r.kind=='rhythm' then return r.lane end
  for i,choice in ipairs(r.options or {}) do
   if r.kind=='twentyone' then local cards=table.clone(r.hand);table.insert(cards,choice);if G.Total21(cards)==21 then return i end
   elseif r.kind=='patterns' and choice==G.Pattern(r.hand) then return i
   elseif r.kind=='solitaire' and G.CanStack(choice,r.top) then return i
   elseif r.kind=='dice' and choice.a+choice.b==r.target then return i
   elseif r.kind=='service' and choice==math.ceil(r.party/2)*2 then return i
   elseif r.kind=='circuit' then local ports={{'N','E'},{'E','S'},{'S','W'},{'W','N'}};if ports[choice][1]==r.ports[1] and ports[choice][2]==r.ports[2] then return i end
   elseif r.kind=='blueprint' then local match=true;for row=0,2 do for col=1,3 do if choice[row*3+col]~=r.pattern[row*3+4-col] then match=false end end end;if match then return i end end
  end
  error('No visible solution for '..r.kind)
 end
 local ok,err=pcall(function()
  for _,item in ipairs(C.Items) do
   state=nil;result=nil;local started=os.clock();phase='start '..item.id;notices={}
   local plot=workspace.PrismWorld.Plots:FindFirstChild('Plot'..p:GetAttribute('PlotId'))
   local anchor=plot.Built[item.id].Interaction
   game.ReplicatedStorage:WaitForChild('V3PositionFixture'):InvokeServer(item.id)
   task.wait(.8)
   for attempt=1,4 do R.Action:FireServer('play',item.id);task.wait(.6);if state and state.id==item.id then break end end
   waitFor(function() return state and state.id==item.id end,8)
   phase='play '..item.id
   assert(p.PlayerGui.PrismHUD.Canvas.ActivityShade.Visible,'UI absent: '..item.id)
   for i,r in ipairs(state.challenge.rounds) do
    assert(r.answer==nil,'server leaked answer')
    waitFor(function() return state.index==i end,6)
    waitFor(function() return workspace:GetServerTimeNow()>state.startAt+G.ReadyDelay(r)+.08 end,12)
    if r.kind=='timing' then waitFor(function() return math.abs(G.Position(workspace:GetServerTimeNow()-state.startAt,r.period)-r.target)<.014 end,9)
    elseif r.kind=='rhythm' then waitFor(function() return workspace:GetServerTimeNow()>=state.startAt+r.beat end,6) end
    R.Action:FireServer('answer',{token=state.token,index=i,choice=r.kind~='timing' and solve(r) or nil,at=workspace:GetServerTimeNow()})
    task.wait(.27)
   end
   waitFor(function() return result~=nil end,6)
   assert(result.score>=95,'perfect solver score '..item.id..' '..result.score)
   assert(result.reward>0 and result.xp>=95 and result.best>=1,'reward/mastery missing')
   assert(p.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage:FindFirstChild('Experience'),'XP display missing')
   table.insert(reports,{id=item.id,mode=state.challenge.mode,rounds=#state.challenge.rounds,score=result.score,xp=result.xp,permanentStars=result.best,seconds=os.clock()-started,reward=result.reward})
   R.Action:FireServer('cancel');task.wait(1.2)
   assert(workspace.CurrentCamera.CameraType==Enum.CameraType.Custom and workspace.CurrentCamera.CameraSubject==p.Character.Humanoid,'exploration camera was not restored after '..item.id)
   p:SetAttribute('QAActivityCount',#reports)
  end
 end)
 if not ok then warn('[Prism v3 activity failure] '..tostring(err)) end
 con:Disconnect();noticesConnection:Disconnect();print('[Prism v3 activities] '..Http:JSONEncode(reports));p:SetAttribute('QAActivityReport',Http:JSONEncode(reports));p:SetAttribute('QAActivities',ok and 'passed' or tostring(err))
end)
return true
