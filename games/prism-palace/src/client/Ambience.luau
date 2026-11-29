local Run=game:GetService('RunService')
local SoundService=game:GetService('SoundService')
local M={}
function M.Start(settings)
 local group=Instance.new('SoundGroup');group.Name='PrismAmbience';group.Volume=.55;group.Parent=SoundService
 local steps={}
 local function sound(parent,name,id,volume,maxDistance)
  local s=Instance.new('Sound');s.Name=name;s.SoundId='rbxasset://sounds/'..id;s.Volume=volume;s.Looped=true;s.RollOffMinDistance=4;s.RollOffMaxDistance=maxDistance;s.SoundGroup=group;s.Parent=parent;return s
 end
 task.spawn(function()
  while true do
   local world=workspace:FindFirstChild('PrismWorld')
   if world then
    for _,part in ipairs(world:GetDescendants()) do
     if part:IsA('BasePart') and part.Name=='Water jets' and not part:FindFirstChild('Water ambience') then
      local s=sound(part,'Water ambience','action_swim.mp3',.045,34);s.PlaybackSpeed=.68;s:Play()
     end
    end
   end
   local guests=workspace:FindFirstChild('PrismGuests')
   if guests then
    for _,guest in ipairs(guests:GetChildren()) do
     local torso=guest:FindFirstChild('Torso')
     if torso and not torso:FindFirstChild('Footsteps') then steps[guest]=sound(torso,'Footsteps','action_footsteps_plastic.mp3',.075,18) end
    end
   end
   task.wait(4)
  end
 end)
 local time=0
 Run.Heartbeat:Connect(function(dt)
  time+=dt;if time<.25 then return end;time=0;group.Volume=settings.sound and .55 or 0
  local camera=workspace.CurrentCamera
  for guest,s in pairs(steps) do
   if not guest.Parent then steps[guest]=nil
   else
    local active=not settings.reduceMotion and guest:GetAttribute('State')=='Walking' and (guest.Torso.Position-camera.CFrame.Position).Magnitude<22
    if active and not s.IsPlaying then s:Play() elseif not active and s.IsPlaying then s:Stop() end
   end
  end
 end)
end
return M
