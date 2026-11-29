if not game:GetService("RunService"):IsStudio() then return end
if game:GetService("StudioTestService"):GetTestArgs()~="FoundryLoad" then return end
local p=game.Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("FoundryLoadReport",180);if not remote then return end
local deadline=os.clock()+180
repeat task.wait(.25) until p:GetAttribute("LoadTestStage")=="measure" or os.clock()>deadline
if p:GetAttribute("LoadTestStage")~="measure" then return end
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
-- Measure the rendered battle, rather than the initial briefing overlay.
local hud=p.PlayerGui:WaitForChild("BattleHUD");hud.Briefing.Visible=false
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local camera=workspace.CurrentCamera
local position=W.PlotFrame(p:GetAttribute("Plot")).Position.Unit*125+Vector3.new(0,42,0)
game.RunService:BindToRenderStep("FoundryLoadCamera",Enum.RenderPriority.Camera.Value+1,function()
 camera.CameraType=Enum.CameraType.Scriptable;camera.FieldOfView=65
 camera.CFrame=CFrame.lookAt(position,Vector3.new(0,18,0))
end)
task.wait(3)
local frames={};local connection=game.RunService.RenderStepped:Connect(function(dt) table.insert(frames,dt) end)
task.wait(5);connection:Disconnect();table.sort(frames)
local sum=0;for _,dt in ipairs(frames) do sum+=dt end
local count=0;local valid=true;local presentation=workspace:FindFirstChild("LocalPresentation")
if presentation then for _,model in ipairs(presentation:GetChildren()) do if C.UnitById[model.Name] then
 count+=1
 for _,part in ipairs(model:GetDescendants()) do if part:IsA("MeshPart") and part.MeshId=="" then valid=false end end
end end end
local machines=0;for _,plot in ipairs(workspace.Battlefield.Factories:GetChildren()) do machines+=#plot.Built:GetChildren() end
remote:FireServer({units=#workspace.Battlefield.Units:GetChildren(),visuals=count,factories=#workspace.Battlefield.Factories:GetChildren(),machines=machines,geometryValid=valid,briefingVisible=hud.Briefing.Visible,camera="central battle",meanFPS=#frames/math.max(.01,sum),p95FrameMs=(frames[math.max(1,math.floor(#frames*.95))] or 0)*1000,memoryMb=game.Stats:GetTotalMemoryUsageMb()})
