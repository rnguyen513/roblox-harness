-- Cosmetic movement only. Rewards and game outcomes never depend on these effects.
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local C=require(RS.Prism.Config)
local L=require(RS.Prism.Layout)
local W={}
function W.Start(settings)
 local world=workspace:WaitForChild("PrismWorld")
 local screens={};local wheels={};local lights={}
 local function discover()
  screens={};wheels={};lights={}
  for _,plot in ipairs(world.Plots:GetChildren()) do
   for _,model in ipairs(plot.Built:GetChildren()) do
    for _,part in ipairs(model:GetDescendants()) do
     if part:IsA("PointLight") and part:GetAttribute("PulseBase") then table.insert(lights,{part=part,base=part:GetAttribute("PulseBase"),phase=#lights*.7}) end
     if part:IsA("GuiObject") and part:GetAttribute("MotionKind") then table.insert(screens,{part=part,kind=part:GetAttribute("MotionKind"),offset=part:GetAttribute("TileIndex") or 1}) end
    end
    if model.Name=="roulette" then
     local pivot=L.Frame(plot)*CFrame.new(C.ById.roulette.x-2,4.4,C.ById.roulette.z)
     local parts={}
     for _,part in ipairs(model:GetChildren()) do
      if part:IsA("BasePart") and (part.Name=="Number pocket" or part.Name=="Wheel separator" or part.Name=="Wheel sector" or part.Name=="Spindle cross") then table.insert(parts,{part=part,relative=pivot:ToObjectSpace(part.CFrame)});part.CanCollide=false end
     end
     table.insert(wheels,{pivot=pivot,parts=parts,angle=0})
    end
   end
  end
 end
 task.spawn(function() while world.Parent do discover();task.wait(4) end end)
 local accum=0
 Run.RenderStepped:Connect(function(dt)
  if settings.reduceMotion then return end
  accum+=dt;if accum<.08 then return end;local step=accum;accum=0
  local now=os.clock()
  for _,entry in ipairs(lights) do if entry.part.Parent then entry.part.Brightness=entry.base*(.9+.1*math.sin(now*1.2+entry.phase)) end end
  for _,screen in ipairs(screens) do
   local part=screen.part
   if part.Parent then
    if screen.kind=="Precision" then part.Position=UDim2.fromScale(.05+(.5-.5*math.cos(now*.9))*.87,-.6)
    elseif screen.kind=="Memory" then part.BackgroundTransparency=(math.floor(now/.8)%4+1)==screen.offset and 0 or .58
    else part.BackgroundTransparency=.15+(.5+.5*math.sin(now*2-screen.offset))*.4 end
   end
  end
  for _,wheel in ipairs(wheels) do
   wheel.angle+=step*.14
   local cf=wheel.pivot*CFrame.Angles(0,wheel.angle,0)
   for _,entry in ipairs(wheel.parts) do if entry.part.Parent then entry.part.CFrame=cf*entry.relative end end
  end
 end)
end
return W
