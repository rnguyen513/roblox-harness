local p=game.Players.LocalPlayer
local C=require(game.ReplicatedStorage.Prism.Config)
local action=game.ReplicatedStorage.Prism.Remotes.Action
assert(p:GetAttribute("Cash")==60 and p:GetAttribute("BuiltCount")==0 and p:GetAttribute("PlotId")>0,"Expected a newly claimed plot with normal starting funds")
_G.PrismNatural={status="running",stages={},started=os.clock()}
task.spawn(function()
 local report=_G.PrismNatural
 local ok,err=pcall(function()
  local expectedRate=0
  for i,item in ipairs(C.Items) do
   local stageStart=os.clock()
   while p:GetAttribute("Cash")<item.cost do
    assert(os.clock()-stageStart<120,"Progress stalled before "..item.name)
    action:FireServer("host")
    task.wait(.8)
   end
   task.wait(.2)
   local before=p:GetAttribute("Cash")
   action:FireServer("buy",item.id)
   local deadline=os.clock()+5
   repeat task.wait(.1) until (p:GetAttribute("BuiltCount")==i and p:GetAttribute("Income")==expectedRate+item.income) or os.clock()>deadline
   assert(p:GetAttribute("BuiltCount")==i,"Purchase failed for "..item.name)
   expectedRate+=item.income
   assert(p:GetAttribute("Income")==expectedRate,"Income mismatch after "..item.name)
   local bonus=(i%5==0 and math.floor(item.cost*.2) or 0)+(i==5 and 1200 or i==10 and 12000 or i==20 and 200000 or 0)
   local after=p:GetAttribute("Cash")
   assert(after>=before-item.cost+bonus and after<=before-item.cost+bonus+expectedRate*3,"Unexpected purchase or milestone cash for "..item.name)
   local plot=workspace.PrismWorld.Plots:FindFirstChild("Plot"..p:GetAttribute("PlotId"))
   local model=plot.Built:FindFirstChild(item.id)
   assert(model and model:FindFirstChildWhichIsA("BasePart",true),"Missing physical model for "..item.name)
   local row={index=i,name=item.name,elapsed=math.floor(os.clock()-report.started),cashBefore=before,cost=item.cost,milestone=bonus,cashAfter=after,income=expectedRate}
   table.insert(report.stages,row)
   print("[Prism Natural] "..game:GetService("HttpService"):JSONEncode(row))
   task.wait(.2)
  end
  local before=p:GetAttribute("Cash");task.wait(3.2)
  assert(p:GetAttribute("Cash")>=before+expectedRate*2,"Completed palace stopped producing passive income")
  assert(p.PlayerGui.PrismHUD.Canvas.Management.Buy.Text=="PRESTIGE  →","Completion UI did not update")
  report.status="passed";report.elapsed=math.floor(os.clock()-report.started);report.hosted=p:GetAttribute("GuestsHosted");report.finalIncome=expectedRate
 end)
 if not ok then report.status="failed";report.error=tostring(err);warn("[Prism Natural] "..report.error) end
end)
return true
