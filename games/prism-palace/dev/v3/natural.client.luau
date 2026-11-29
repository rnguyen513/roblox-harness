local p=game.Players.LocalPlayer
local R=game.ReplicatedStorage.Prism.Remotes
local C=require(game.ReplicatedStorage.Prism.Config)
local G=require(game.ReplicatedStorage.Prism.Activities)
local L=require(game.ReplicatedStorage.Prism.Layout)
local Http=game.HttpService
p:SetAttribute('QANatural','running')
task.spawn(function()
 local started=os.clock();local reports={};local state,result;local plot,origin
 local root=p.Character.HumanoidRootPart;local hum=p.Character:FindFirstChildOfClass('Humanoid')
 hum.JumpPower=0;hum.JumpHeight=0;hum.AutoJumpEnabled=false
 local con=R.Activity.OnClientEvent:Connect(function(event,data)
  if event=='start' then state=data;state.index=1;result=nil
  elseif event=='step' and state then state.index=data.index;state.startAt=data.startAt
  elseif event=='result' then result=data
  elseif event=='close' then state=nil end
 end)
 local function waitFor(fn,timeout,label)
  local deadline=os.clock()+timeout
  repeat if fn() then return end;task.wait(.02) until os.clock()>deadline
  error('Timed out '..(label or '')..' activity '..tostring(state and state.id)..' / '..tostring(state and state.index))
 end
 local function move(point,label)
  local deadline=os.clock()+math.max(9,(point-root.Position).Magnitude/hum.WalkSpeed*3)
  repeat
   hum:MoveTo(point+Vector3.new(0,2.9,0));task.wait(.1)
   local v=root.Position-point
   if Vector3.new(v.X,0,v.Z).Magnitude<2.5 and math.abs(v.Y)<5 then return end
  until os.clock()>deadline
  error('Blocked '..label..' from '..tostring(root.Position)..' toward '..tostring(point))
 end
 local function visit(dest,label)
  for i,node in ipairs(L.Route(root.Position-origin,dest)) do move(origin+node,label..' node '..i) end
  hum:MoveTo(root.Position);task.wait(.25)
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
 local function play(item)
  visit(L.Interaction(item)-Vector3.new(0,1.6,0),item.id)
  state=nil;result=nil
  for attempt=1,4 do
   R.Action:FireServer('play',item.id);task.wait(.6)
   if state and state.id==item.id then break end
  end
  waitFor(function() return state and state.id==item.id end,8,'start '..item.id)
  for i,r in ipairs(state.challenge.rounds) do
   waitFor(function() return state and state.index==i end,6,'step')
   waitFor(function() return workspace:GetServerTimeNow()>state.startAt+G.ReadyDelay(r)+.08 end,12,'ready')
   if r.kind=='timing' then waitFor(function() return math.abs(G.Position(workspace:GetServerTimeNow()-state.startAt,r.period)-r.target)<.018 end,9,'timing')
   elseif r.kind=='rhythm' then waitFor(function() return workspace:GetServerTimeNow()>=state.startAt+r.beat end,6,'beat') end
   R.Action:FireServer('answer',{token=state.token,index=i,choice=r.kind~='timing' and solve(r) or nil,at=workspace:GetServerTimeNow()});task.wait(.27)
  end
  waitFor(function() return result end,8,'result')
  assert(result.score>=95,'unexpected score '..result.score..' / '..item.id)
  local scored=result.score;R.Action:FireServer('cancel');task.wait(1.3)
  return scored
 end
 local ok,err=pcall(function()
  -- Walk from the central arrival plaza along the public boulevard.
  for _,point in ipairs({Vector3.new(12,1.1,19),Vector3.new(12,1.1,-43),Vector3.new(-110,1.1,-43),Vector3.new(-110,1.1,-48)}) do move(point,'arrival') end
  R.Action:FireServer('claim');waitFor(function() return (p:GetAttribute('PlotId') or 0)>0 end,10,'claim')
  plot=workspace.PrismWorld.Plots:FindFirstChild('Plot'..p:GetAttribute('PlotId'));origin=plot:GetAttribute('Origin');task.wait(1)
  for _,item in ipairs(C.Items) do
   if p:GetAttribute('Cash')<item.cost then
    visit(Vector3.new(-17,1.2,43),'guest services')
    while p:GetAttribute('Cash')<item.cost do
     if workspace:GetServerTimeNow()>=(p:GetAttribute('HostReadyAt') or 0)+.1 then R.Action:FireServer('host') end
     task.wait(.3)
    end
   end
   visit(L.Interaction(item)-Vector3.new(0,1.6,0),'install '..item.id)
   R.Action:FireServer('buy',item.id);waitFor(function() return p:GetAttribute('BuiltCount')==item.index end,10,'purchase '..item.id)
   task.wait(.6);local score=play(item)
   table.insert(reports,{id=item.id,elapsed=os.clock()-started,cash=p:GetAttribute('Cash'),income=p:GetAttribute('Income'),score=score,stars=p:GetAttribute('MasteryStars'),hosted=p:GetAttribute('GuestsHosted')})
   p:SetAttribute('QANaturalCount',#reports);p:SetAttribute('QANaturalReport',Http:JSONEncode(reports))
   print('[Prism natural milestone] '..Http:JSONEncode(reports[#reports]))
  end
  while p:GetAttribute('RoundsPlayed')<25 do play(C.Items[1]) end
  assert(p:GetAttribute('MasteryStars')>=20,'mastery requirement')
  visit(Vector3.new(-75,1.2,15),'office')
  R.Action:FireServer('prestige');waitFor(function() return p:GetAttribute('Prestige')==1 end,10,'prestige')
  assert(p:GetAttribute('BuiltCount')==0,'era should reset installations')
  p:SetAttribute('QANaturalSeconds',os.clock()-started)
 end)
 con:Disconnect();p:SetAttribute('QANatural',ok and 'passed' or tostring(err));print('[Prism natural] '..(ok and 'passed '..(os.clock()-started)..' seconds' or tostring(err)))
end)
return true
