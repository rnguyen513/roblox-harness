-- Run in Edit after Rojo synchronization. This preview is rebuilt on every Play.
assert(not game:GetService("RunService"):IsRunning(),"Edit mode required")
assert(game.PlaceId==0 or game.PlaceId==82085297893780,"Wrong place")
local shared=game.ReplicatedStorage.EpicBossBattle:Clone()
shared.Name="FreshPreviewSource";shared.Parent=game.ServerStorage
local ok,result=pcall(function()
 local C=require(shared.Config)
 local W=require(shared.World)
 local M=require(shared.Models)
 for _,name in ipairs({"BossPreview","AssetShowcase","GalleryPreview"}) do
  local old=workspace:FindFirstChild(name);if old then old:Destroy() end
 end
 local world=W.Build()
 local machines={};for _,def in ipairs(C.Machines) do machines[def.id]=true end
 W.RenderFactory(world.Factories.Factory1,{machines=machines,bestBoss=15})
 world.Factories.Factory1.FactorySign.Sign.TextLabel.Text="FOUNDRY 01  /  DEVELOPMENT PREVIEW"
 local boss=M.Boss(workspace,1,C.Bosses[1]);boss.Name="BossPreview";boss:PivotTo(CFrame.Angles(0,math.pi,0))
 workspace:SetAttribute("FoundryCloudQA",nil);workspace:SetAttribute("FoundryCloudQAFrozen",nil)
 return {version=C.Version,machines=#world.Factories.Factory1.Built:GetChildren(),templates=#game.ReplicatedStorage.BattleAssets:GetChildren()}
end)
shared:Destroy()
assert(ok,result)
return result
