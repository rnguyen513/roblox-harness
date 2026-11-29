-- A single contextual interaction card, driven by actual Roblox proximity prompts.
local Players=game:GetService('Players')
local PPS=game:GetService('ProximityPromptService')
local Run=game:GetService('RunService')
local U=require(script.Parent.UI)
local C=require(game.ReplicatedStorage.Prism.Config)
local M={}
function M.Start(canvas,settings)
 local player=Players.LocalPlayer;local shown={};local selected;local holdingAt;local heldByPointer
 local dock=U.Frame(canvas,'InteractionDock',894,516,362,81,U.Colors.Panel);dock.Visible=false;U.Stroke(dock,U.Colors.Teal,.25,1.5)
 local key=U.Button(dock,'Interact','E',12,12,55,55,U.Colors.Teal);key.TextSize=22
 local title=U.Text(dock,'Title','',80,12,267,22,15,U.Colors.White,Enum.Font.GothamBold);title.TextTruncate=Enum.TextTruncate.AtEnd
 local action=U.Text(dock,'Action','',80,39,267,22,12,U.Colors.Teal);action.TextTruncate=Enum.TextTruncate.AtEnd
 local track=U.Frame(dock,'HoldTrack',80,67,267,3,U.Colors.Raised);local fill=U.Frame(track,'Fill',0,0,0,3,U.Colors.Teal)
 local function style(o) if o:IsA('ProximityPrompt') then o.Style=Enum.ProximityPromptStyle.Custom end end
 local world=workspace:WaitForChild('PrismWorld');for _,o in ipairs(world:GetDescendants()) do style(o) end;world.DescendantAdded:Connect(style)
 PPS.PromptShown:Connect(function(prompt) shown[prompt]=true end)
 PPS.PromptHidden:Connect(function(prompt) shown[prompt]=nil;if prompt==selected then holdingAt=nil end end)
 PPS.PromptButtonHoldBegan:Connect(function(prompt) if prompt==selected then holdingAt=os.clock() end end)
 PPS.PromptButtonHoldEnded:Connect(function(prompt) if prompt==selected then holdingAt=nil end end)
 local function release()
  if heldByPointer then pcall(function() heldByPointer:InputHoldEnd() end);heldByPointer=nil end
 end
 key.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   if selected then heldByPointer=selected;selected:InputHoldBegin() end
  end
 end)
 game:GetService('UserInputService').InputEnded:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then release() end
 end)
 local function ownPrompt(prompt)
  if prompt.Name=="SecretPrompt" then return true end
  local current=prompt.Parent
  while current and current~=world do
   if current:GetAttribute('PlotId') then
    return prompt.Name=='ClaimPrompt' and (player:GetAttribute('PlotId') or 0)==0 and current:GetAttribute('OwnerId')==0 or current:GetAttribute('OwnerId')==player.UserId
   end
   current=current.Parent
  end
  return false
 end
 Run.RenderStepped:Connect(function()
  local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');local best,distance
  local blocked=settings.tourOpen or settings.activityOpen or canvas.MenuShade.Visible or canvas.OfflineWelcome.Visible
  if root and not blocked then
   for prompt in pairs(shown) do
    if prompt.Parent and prompt.Enabled and ownPrompt(prompt) then
     local parent=prompt.Parent;local pos=parent:IsA('Attachment') and parent.WorldPosition or parent:IsA('BasePart') and parent.Position
     if pos then local d=(root.Position-pos).Magnitude;if d<=prompt.MaxActivationDistance and (not distance or d<distance) then best=prompt;distance=d end end
    end
   end
  end
  if best~=selected then release();selected=best;holdingAt=nil end
  dock.Visible=selected~=nil
  if not selected then return end
  dock:SetAttribute('PromptName',selected.Name)
  key.Text=selected.KeyboardKeyCode.Name
  title.Text=selected.ObjectText;action.Text=selected.ActionText
  local host=selected.Name=='HostPrompt';local remain=host and math.max(0,(player:GetAttribute('HostReadyAt') or 0)-workspace:GetServerTimeNow()) or 0
  if remain>0 then action.Text='Next guest in '..math.ceil(remain)..'s';key.BackgroundColor3=U.Colors.Raised;key.TextColor3=U.Colors.Muted
  else key.BackgroundColor3=U.Colors.Teal;key.TextColor3=U.Colors.Ink
   if selected.HoldDuration>0 then action.Text='Hold '..key.Text..' · '..selected.ActionText end
  end
  if host and remain==0 then action.Text='Hold F · Welcome  +' ..C.Money(player:GetAttribute('HostReward') or 35) end
  local ratio=remain>0 and 1-remain/C.HostCooldown or holdingAt and selected.HoldDuration>0 and math.clamp((os.clock()-holdingAt)/selected.HoldDuration,0,1) or 0
  fill.Size=UDim2.fromOffset(267*ratio,3);track.Visible=selected.HoldDuration>0 or remain>0
 end)
 return dock
end
return M
