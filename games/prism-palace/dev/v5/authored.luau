local world=workspace:FindFirstChild('PrismWorld');assert(world)
local D=require(game.ReplicatedStorage.Prism.Development)
assert(workspace:GetAttribute('PrismVersion')=='prism-5.0')
assert(#world.Plots:GetChildren()==4 and #D.Decorations==64 and #D.Structures==12)
local parts,windows=0,0
for _,plot in ipairs(world.Plots:GetChildren()) do
 assert(plot:GetAttribute('OwnerId')==0 and #plot.Built:GetChildren()==0 and #plot.Decorations:GetChildren()==0)
 assert(#plot.DevelopmentSites:GetChildren()==76)
 for _,o in ipairs(plot:GetDescendants()) do
  if o:IsA('BasePart') then
   parts+=1
   if o:GetAttribute('BuildStage') then assert(o.Transparency==1 and not o.CanCollide,o:GetFullName()) end
   if o.Name=='Clear resort window' or o.Name=='Sky clear window' then windows+=1 end
  end
 end
end
assert(windows==624)
assert(#world.DistrictSecrets:GetChildren()==5)
assert(#game.ReplicatedStorage.PrismAssets:GetChildren()==2)
for _,key in ipairs({'PrismCloudQA','PrismCloudQAKey','PrismCloudQAOffset','PrismQAReleaseDelay'}) do assert(workspace:GetAttribute(key)==nil) end
return game.HttpService:JSONEncode({version='prism-5.0',plots=4,structures=12,decorations=64,secrets=5,windows=windows,plotParts=parts,templates=2})
