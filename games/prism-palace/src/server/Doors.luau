local Tween=game:GetService('TweenService')
local Players=game:GetService('Players')
local L=require(game.ReplicatedStorage.Prism.Layout)
local M={}
function M.Start(world)
 local doors={}
 for _,plot in ipairs(world.Plots:GetChildren()) do
  local pair={plot=plot,parts={},open=false}
  for _,p in ipairs(plot.Architecture:GetChildren()) do if p.Name=='Sliding entrance door' then table.insert(pair.parts,{part=p,closed=p.CFrame,side=p:GetAttribute('SlideSide')}) end end
  table.insert(doors,pair)
 end
 task.spawn(function()
  while world.Parent do
   for _,pair in ipairs(doors) do
    local entry=L.World(pair.plot,Vector3.new(0,4,58));local open=false
    for _,player in ipairs(Players:GetPlayers()) do local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');if root and (root.Position-entry).Magnitude<15 then open=true;break end end
    if open~=pair.open then
     pair.open=open;pair.plot:SetAttribute('EntranceOpen',open)
     for _,door in ipairs(pair.parts) do
      door.part.CanCollide=not open and door.part.Transparency<1
      Tween:Create(door.part,TweenInfo.new(.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=door.closed*CFrame.new(open and door.side*6.2 or 0,0,0)}):Play()
     end
    end
   end
   task.wait(.2)
  end
 end)
end
return M
