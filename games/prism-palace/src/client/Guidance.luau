local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local RS=game:GetService('ReplicatedStorage')
local L=require(RS.Prism.Layout)
local C=require(RS.Prism.Config)
local D=require(RS.Prism.Development)
local U=require(script.Parent.UI)
local M={}
function M.Start(canvas,settings)
 local player=Players.LocalPlayer
 local box=U.Frame(canvas,'Guidance',430,539,420,53,U.Colors.Panel);box.BackgroundTransparency=.12;U.Stroke(box,U.Colors.Teal,.45);box.Visible=false
 local text=U.Text(box,'Destination','',12,7,352,22,14,U.Colors.Teal,Enum.Font.GothamBold);text.TextXAlignment=Enum.TextXAlignment.Center
 local detail=U.Text(box,'Direction','',12,29,352,17,11,U.Colors.Muted);detail.TextXAlignment=Enum.TextXAlignment.Center
 local dismiss=U.Button(box,'Dismiss','×',378,13,28,28,U.Colors.Raised);dismiss.TextColor3=U.Colors.White
 local folder=Instance.new('Folder');folder.Name='PrismWayfinding';folder.Parent=workspace
 local beacon=Instance.new('Part');beacon.Name='Destination';beacon.Size=Vector3.one;beacon.Transparency=1;beacon.Anchored=true;beacon.CanCollide=false;beacon.CanQuery=false;beacon.Parent=folder
 local billboard=U.New('BillboardGui',beacon,{Name='Marker',Size=UDim2.fromOffset(190,55),StudsOffset=Vector3.new(0,4,0),AlwaysOnTop=true,MaxDistance=260,Enabled=false})
 local marker=U.Text(billboard,'Name','',0,0,190,55,14,U.Colors.Gold,Enum.Font.GothamBold);marker.TextWrapped=true;marker.TextXAlignment=Enum.TextXAlignment.Center
 local start=beacon:Clone();start.Name='GuideOrigin';start:ClearAllChildren();start.Parent=folder
 -- Project one straight tether over the world so floors cannot bury it.
 local overlay=U.New('ScreenGui',player.PlayerGui,{Name='PrismDirectGuide',IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=4})
 local line=U.New('Frame',overlay,{Name='DirectLine',AnchorPoint=Vector2.new(.5,.5),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.18,BorderSizePixel=0,Visible=false})
 U.Corner(line,2);U.Gradient(line,U.Colors.Teal,U.Colors.Gold,0)
 billboard.Size=UDim2.fromOffset(32,32);billboard.StudsOffset=Vector3.zero
 marker.Size=UDim2.fromScale(1,1);marker.Text='◆';marker.TextSize=26
 local target,name,zone;local selectedId
 local function clear() target=nil;selectedId=nil;box.Visible=false;billboard.Enabled=false;line.Visible=false end
 dismiss.Activated:Connect(clear)
 local function set(destination,owner,title,where,id)
  target=destination;name=title;zone=where;selectedId=id
  box.Visible=true;billboard.Enabled=true
 end
 local function mark(id)
  local world=workspace:FindFirstChild('PrismWorld');if not world then return end
  local own=world.Plots:FindFirstChild('Plot'..(player:GetAttribute('PlotId') or 0))
  local owned={}
  if own then
   local ok,result=pcall(game.HttpService.JSONDecode,game.HttpService,player:GetAttribute('Structures') or '{}');if ok then owned=result end
   local required=C.ById[id] and D.Required(C.ById[id]) or id=='host' and 'foundation' or id=='office' and 'office' or D.ById[id] and id
   local missing=required and D.Missing(owned,required)
   if missing then
    local count=player:GetAttribute('BuiltCount') or 0
    if (missing.count or 0)>count then
     local nextItem=C.Items[count+1];local nextProject=nextItem and D.Missing(owned,D.Required(nextItem))
     id=nextProject and nextProject.id or nextItem and nextItem.id or missing.id
    else id=missing.id end
   end
  end
  if id=='claim' or not own then
   local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart');if not root then return end
   local candidate,dist
   for _,p in ipairs(world.Plots:GetChildren()) do if p:GetAttribute('OwnerId')==0 then local d=(p.ClaimPad.Position-root.Position).Magnitude;if not dist or d<dist then candidate=p;dist=d end end end
   if candidate then set(candidate.ClaimPad.Position,nil,'PALACE 0'..candidate:GetAttribute('PlotId'),'Walk to the entrance · hold E to claim','claim') end
  elseif D.ById[id] and (id~='office' or not owned.office) then
   local def=D.ById[id];local site=own.DevelopmentSites:FindFirstChild(id)
   if site then set(site.Anchor.Position,own,def.name:upper(),'Visit this location · hold E to build',id) end
  elseif id=='office' then set(own.Architecture.OfficeTerminal.Position,own,"OWNER'S OFFICE",'Owner wing · press E at your desk',id)
  elseif id=='host' then set(L.World(own,L.Concierge+Vector3.new(0,2.5,4)),own,'GUEST SERVICES','Entrance pavilion · hold F to welcome',id)
  else local item=C.ById[id];if item then set(L.World(own,L.Interaction(item)),own,item.name:upper(),item.zone..(L.FloorAt(item)>10 and ' · Upstairs' or ' · Ground floor'),id) end end
 end
 Run.RenderStepped:Connect(function()
  if not target then return end
  local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
  if not root then line.Visible=false;billboard.Enabled=false;box.Visible=false;return end
  local distance=(root.Position-target).Magnitude
  local visible=not settings.activityOpen and not (canvas:FindFirstChild('MenuShade') and canvas.MenuShade.Visible) and not (canvas:FindFirstChild('OfflineWelcome') and canvas.OfflineWelcome.Visible)
  box.Visible=visible;billboard.Enabled=visible;line.Visible=false
  text.Text=name..'  /  '..math.floor(distance)..' studs'
  detail.Text=distance<10 and (selectedId=='host' and 'Hold F at guest services' or selectedId=='claim' and 'Hold E to claim this palace' or 'Press E at the physical station') or zone
  -- Torso-height endpoints avoid ground raycasts, stair snapping and buried dots.
  start.Position=root.Position+Vector3.new(0,.4,0)
  beacon.Position=target+Vector3.new(0,selectedId=='claim' and 3 or 1.5,0)
  local camera=workspace.CurrentCamera
  local from=camera:WorldToViewportPoint(start.Position)
  local to=camera:WorldToViewportPoint(beacon.Position)
  if visible and distance>7 then
   local v=camera.ViewportSize
   local bodyOnscreen=from.Z>0 and from.X>=18 and from.X<=v.X-18 and from.Y>=18 and from.Y<=v.Y-18
   -- Close zoom can put the torso behind the camera. Keep a visible origin
   -- above the lower HUD instead of projecting an invisible body point.
   local a=bodyOnscreen and Vector2.new(from.X,from.Y) or Vector2.new(v.X*.5,v.Y*.72)
   local delta
   if to.Z>.01 then delta=Vector2.new(to.X,to.Y)-a
   else
    -- Camera-space bearing stays finite at the projection plane and behind it.
    local bearing=camera.CFrame:PointToObjectSpace(beacon.Position)
    delta=Vector2.new(bearing.X,-bearing.Y)
    if delta.Magnitude<.001 then delta=Vector2.new(0,1) end
    delta=delta.Unit*math.max(v.X,v.Y)*2
   end
   if delta.Magnitude>1 then
    -- Trim an offscreen destination at the viewport edge; never introduce turns.
    local t=1
    if delta.X>0 then t=math.min(t,(v.X-18-a.X)/delta.X) elseif delta.X<0 then t=math.min(t,(18-a.X)/delta.X) end
    if delta.Y>0 then t=math.min(t,(v.Y-18-a.Y)/delta.Y) elseif delta.Y<0 then t=math.min(t,(18-a.Y)/delta.Y) end
    local endpoint=a+delta*math.clamp(t,0,1);local segment=endpoint-a
    line.Position=UDim2.fromOffset((a.X+endpoint.X)/2,(a.Y+endpoint.Y)/2)
    line.Size=UDim2.fromOffset(segment.Magnitude,2)
    line.Rotation=math.deg(math.atan2(segment.Y,segment.X));line.Visible=segment.Magnitude>1
   end
  end
 end)
 return {Mark=mark,Clear=clear,Selected=function() return selectedId end}
end
return M
