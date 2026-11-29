local p=game.Players.LocalPlayer
local L=require(game.ReplicatedStorage.Prism.Layout)
local C=require(game.ReplicatedStorage.Prism.Config)
local plot=workspace.PrismWorld.Plots:FindFirstChild('Plot'..p:GetAttribute('PlotId'))
local origin=plot:GetAttribute('Origin')
p:SetAttribute('QAWalking','running')
task.spawn(function()
 local reports={};local hum=p.Character:FindFirstChildOfClass('Humanoid');local root=p.Character.HumanoidRootPart
 hum.JumpPower=0;hum.JumpHeight=0;hum.AutoJumpEnabled=false
 local function move(point,label)
  local initial=root.Position;local deadline=os.clock()+math.max(8,(point-root.Position).Magnitude/hum.WalkSpeed*3)
  local moved=0
  repeat
   hum:MoveTo(point+Vector3.new(0,2.9,0));task.wait(.15)
   local v=root.Position-point
   if Vector3.new(v.X,0,v.Z).Magnitude<2.8 and math.abs(v.Y)<5 then return end
  until os.clock()>deadline
  error('Blocked walking '..label..' at '..tostring(L.Local(plot,root.Position))..' toward '..tostring(L.Local(plot,point)))
 end
 local ok,err=pcall(function()
  local order={'slots','velvet','poker','carpet','fountain','columns','blackjack','roulette','craps','bar','stage','garden','diamond','baccarat','penthouse','vip','lounge','crown','chandelier','marquee'}
  for _,id in ipairs(order) do
   local dest=L.Interaction(C.ById[id]);local route=L.Route(L.Local(plot,root.Position),dest-Vector3.new(0,1.6,0))
   for i,node in ipairs(route) do move(L.World(plot,node),id..' / node '..i) end
   local distance=(root.Position-plot.Built[id].Interaction.Position).Magnitude
   assert(distance<11,id..' not reachable within prompt distance')
   table.insert(reports,{id=id,position=tostring(L.Local(plot,root.Position)),distance=distance,steps=#route})
   p:SetAttribute('QAWalkCount',#reports);task.wait(.2)
  end
 end)
 hum:MoveTo(root.Position)
 p:SetAttribute('QAWalkReport',game.HttpService:JSONEncode(reports));p:SetAttribute('QAWalking',ok and 'passed' or tostring(err));print('[Prism v3 walking] '..(ok and game.HttpService:JSONEncode(reports) or tostring(err)))
end)
return true
