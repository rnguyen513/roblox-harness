-- A private client-side showroom. Never grants buildings, claims plots or changes money.
local Players=game:GetService('Players')
local RS=game:GetService('ReplicatedStorage')
local Tween=game:GetService('TweenService')
local CAS=game:GetService('ContextActionService')
local PPS=game:GetService('ProximityPromptService')
local Run=game:GetService('RunService')
local U=require(script.Parent.UI)
local C=require(RS.Prism.Config)
local D=require(RS.Prism.Development)
local A=require(RS.Prism.Architecture)
local Build=require(RS.Prism.Construction)
local L=require(RS.Prism.Layout)
local M={}
function M.Start(hud,settings,guidance)
 local player=Players.LocalPlayer;local active=false;local preview,overlay,cameraTween,cameraPose;local step=0;local savedCamera,savedFOV,promptsEnabled
 local api={}
 local function finish(markSeen)
  if not active then return end;active=false;settings.tourOpen=false
  if cameraTween then cameraTween:Cancel();cameraTween=nil end
  if preview then preview:Destroy();preview=nil end
  if overlay then overlay:Destroy();overlay=nil end
  Run:UnbindFromRenderStep('PrismTourCamera');CAS:UnbindAction('PrismTourMovement');PPS.Enabled=promptsEnabled
  local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Custom;camera.FieldOfView=savedFOV
  local character=player.Character;if character then camera.CameraSubject=character:FindFirstChildOfClass('Humanoid') end
  camera.CFrame=savedCamera;hud.Enabled=true;player:SetAttribute('TourActive',false);player:SetAttribute('TourStep',nil)
  if markSeen then RS.Prism.Remotes.Action:FireServer('tutorialSeen') end
  if (player:GetAttribute('PlotId') or 0)==0 then guidance.Mark('claim') end
 end
 function api.Open()
  if active or settings.activityOpen then return end
  active=true;settings.tourOpen=true;guidance.Clear()
  local camera=workspace.CurrentCamera;savedCamera=camera.CFrame;savedFOV=camera.FieldOfView;promptsEnabled=PPS.Enabled
  hud.Enabled=false;PPS.Enabled=false;player:SetAttribute('TourActive',true)
  CAS:BindActionAtPriority('PrismTourMovement',function() return Enum.ContextActionResult.Sink end,false,5000,table.unpack(Enum.PlayerActions:GetEnumItems()))
  overlay=U.New('ScreenGui',player.PlayerGui,{Name='PrismTutorial',ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=50})
  cameraPose=Instance.new('CFrameValue');cameraPose.Value=savedCamera;cameraPose.Parent=overlay
  Run:BindToRenderStep('PrismTourCamera',Enum.RenderPriority.Camera.Value+1,function() if active then local current=workspace.CurrentCamera;current.CameraType=Enum.CameraType.Scriptable;current.FieldOfView=62;current.CFrame=cameraPose.Value end end)
  local canvas=U.Frame(overlay,'Canvas',0,0,1280,720);canvas.BackgroundTransparency=1;canvas.AnchorPoint=Vector2.new(.5,.5);canvas.Position=UDim2.fromScale(.5,.5)
  local scale=U.New('UIScale',canvas,{Scale=math.min(camera.ViewportSize.X/1280,camera.ViewportSize.Y/720)})
  local resize=camera:GetPropertyChangedSignal('ViewportSize'):Connect(function() scale.Scale=math.min(camera.ViewportSize.X/1280,camera.ViewportSize.Y/720) end)
  overlay.Destroying:Once(function() resize:Disconnect() end)
  local badge=U.Frame(canvas,'Badge',470,30,340,50,U.Colors.Panel);U.Stroke(badge,C.Colors.Gold)
  local progress=U.Text(badge,'Progress','YOUR PALACE / A FIRST LOOK',18,13,308,24,14,C.Colors.Gold,Enum.Font.GothamBold)
  local skip=U.Button(canvas,'Skip','SKIP TOUR',1100,30,148,45,U.Colors.Panel);skip.TextColor3=U.Colors.White;skip.Activated:Connect(function() finish(true) end)
  local card=U.Frame(canvas,'Story',210,524,860,168,U.Colors.Panel);U.Stroke(card,C.Colors.Gold,.1,2)
  local title=U.Text(card,'Title','Preparing your palace…',26,17,808,36,26,C.Colors.Gold,Enum.Font.GothamBold)
  local body=U.Text(card,'Body','A glimpse of what you can build.',26,61,576,78,16,U.Colors.White);body.TextWrapped=true;body.TextYAlignment=Enum.TextYAlignment.Top
  local nextButton=U.Button(card,'Next','NEXT  →',634,89,200,52,C.Colors.Teal);nextButton.Active=false
  task.spawn(function()
   local ok,err=xpcall(function()
    local source=workspace:WaitForChild('PrismWorld'):WaitForChild('Plots'):WaitForChild('Plot1')
    if not active then return end
    preview=Instance.new('Model');preview.Name='PrismTourPreview';preview.Parent=workspace
    local plots=Instance.new('Folder');plots.Name='Plots';plots.Parent=preview
    local plot=source:Clone();plot.Name='Showroom';plot.Parent=plots;plot.Built:ClearAllChildren();plot.Decorations:ClearAllChildren();plot:SetAttribute('OwnerId',1);plot:SetAttribute('GuestsWelcomed',8)
    local structures,decorations={},{}
    for _,def in ipairs(D.Structures) do structures[def.id]=true end
    for _,def in ipairs(D.Decorations) do decorations[def.id]=true;Build.Furnish(plot,def,3) end
    Build.Apply(plot,structures,decorations,3,20)
    for _,item in ipairs(C.Items) do A.BuildItem(plot,item,3,1) end
    -- Markers remain visible in this explanatory showroom even though everything is built.
    local cyan=plot.DevelopmentSites.foundation.Anchor;local purple=plot.DevelopmentSites.decor1_1.Anchor
    for _,part in ipairs({cyan,purple}) do part.Size=Vector3.new(4,.08,4);part.Transparency=0 end
    for _,obj in ipairs(plot:GetDescendants()) do
     if obj:IsA('ProximityPrompt') then obj.Enabled=false elseif obj:IsA('BasePart') then obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false end
    end
    local shift=Vector3.new(0,0,2400);plot:PivotTo(plot:GetPivot()+shift);plot:SetAttribute('Origin',plot:GetAttribute('Origin')+shift)
    local ground=A.Part(preview,'Showroom boulevard',Vector3.new(1800,1,1800),CFrame.new(shift+Vector3.new(0,-.5,0)),C.Colors.Dark,Enum.Material.Slate);ground.CanCollide=false
    -- A compact deterministic skyline keeps the showroom enclosed even while the live city replicates.
    local backdrop=Instance.new('Folder');backdrop.Name='TourSkyline';backdrop.Parent=preview
    for row=1,2 do local radius=340+row*90;local span=radius*2/13
     for side=1,4 do for i=-6,6 do
      local h=160+((i+side*3+row*7)%5)*19;local offset=i*span
      local pos=side==1 and Vector3.new(offset,h/2,-radius) or side==2 and Vector3.new(offset,h/2,radius) or side==3 and Vector3.new(-radius,h/2,offset) or Vector3.new(radius,h/2,offset)
      local size=side<3 and Vector3.new(span+2,h,50) or Vector3.new(50,h,span+2)
      local hue=C.StyleColors[(i+side+row)%4+1]
      A.Part(backdrop,'Showroom tower',size,CFrame.new(shift+pos),Color3.fromRGB(27,31,51),Enum.Material.Slate)
      A.Part(backdrop,'Tower crown',Vector3.new(size.X+1,.5,size.Z+1),CFrame.new(shift+pos+Vector3.new(0,h/2,0)),hue,Enum.Material.Neon)
      local front=side==1 and Vector3.new(0,0,25.1) or side==2 and Vector3.new(0,0,-25.1) or side==3 and Vector3.new(25.1,0,0) or Vector3.new(-25.1,0,0)
      for j=1,4 do A.Part(backdrop,'Skyline light',side<3 and Vector3.new(span-8,1,.1) or Vector3.new(.1,1,span-8),CFrame.new(shift+pos+front+Vector3.new(0,-h/2+h*j/5,0)),hue,Enum.Material.Neon) end
     end end
    end
    -- Keep the distant scenery inside low-detail draw distances as well as the camera frustum.
    Run.RenderStepped:Wait();Run.RenderStepped:Wait()
    if not active or not preview or not preview.Parent then return end
    local center=plot:GetAttribute('Origin')
    for _,part in ipairs(backdrop:GetChildren()) do local v=part.Position-shift;part.Position=center+Vector3.new(v.X*.5,v.Y,v.Z*.5);part.Size=Vector3.new(part.Size.X*.5,part.Size.Y,part.Size.Z*.5);part.CanCollide=false;part.CanQuery=false end
    local function point(v) return L.World(plot,v) end
    local stops={
     {title='Imagine your finished palace.',body='Four floors. Every salon furnished. This is a preview of what you can build — your own palace begins with an empty plot.',pos=Vector3.new(145,105,160),look=Vector3.new(0,32,-10),color=C.Colors.Gold},
     {title='CYAN  /  Build the essentials',body='Cyan tiles build foundations, walls, floors and stairs. Walk to a tile and hold E when you can afford it. Start with the free foundations.',pos=Vector3.new(12,9,58),look=Vector3.new(0,1.2,48),color=C.Colors.Teal,target=cyan},
     {title='PURPLE  /  Make it yours',body='Purple tiles add optional decorations: flowers, art, lamps and lounges. Decorate at your own pace. These purchases are never required to progress.',pos=Vector3.new(-40,8,18),look=Vector3.new(-51,1.3,9),color=C.Colors.Violet,target=purple},
     {title='Welcome guests. Bring the palace to life.',body='After claiming, build the free foundations and press F at Guest Services to earn money. Visit installation tiles to buy attractions, then press E at your tables to play.',pos=Vector3.new(14,9,26),look=Vector3.new(28,4,10),color=C.Colors.Gold},
    }
    require(script.Parent.Guests).Start(settings,preview)
    local highlight=Instance.new('Highlight');highlight.Name='TutorialFocus';highlight.FillTransparency=.7;highlight.OutlineTransparency=0;highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;highlight.Parent=preview
    local function show(index)
     if not active then return end
     step=index;player:SetAttribute('TourStep',step);local stop=stops[step]
     title.Text=stop.title;title.TextColor3=stop.color;body.Text=stop.body;progress.Text='PALACE TOUR  /  '..step..' OF '..#stops
     nextButton.Text=step==#stops and 'BUILD MY PALACE  →' or 'NEXT  →';nextButton.BackgroundColor3=stop.color
     highlight.Adornee=stop.target;highlight.Enabled=stop.target~=nil;highlight.FillColor=stop.color;highlight.OutlineColor=stop.color
     if cameraTween then cameraTween:Cancel() end
     camera.CameraType=Enum.CameraType.Scriptable;camera.FieldOfView=62
     local target=CFrame.lookAt(point(stop.pos),point(stop.look))
     if step==1 or settings.reduceMotion then cameraPose.Value=target else cameraTween=Tween:Create(cameraPose,TweenInfo.new(1.7,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Value=target});cameraTween:Play() end
    end
    nextButton.Active=true;nextButton.Activated:Connect(function() if step==#stops then finish(true) else show(step+1) end end)
    show(1)
   end,debug.traceback)
   if not ok then warn('[Prism tour] '..tostring(err));finish(false) end
  end)
 end
 player.CharacterAdded:Connect(function() if active then finish(false) end end)
 task.spawn(function()
  while not player:GetAttribute('ProfileReady') or not player.Character do task.wait(.1) end
  if not game:IsLoaded() then game.Loaded:Wait() end
  task.wait(1)
  if Run:IsStudio() and (workspace:GetAttribute('PrismSkipTutorial') or game:GetService('StudioTestService'):GetTestArgs()=='PrismMultiplayer') then return end
  local fresh=not player:GetAttribute('TutorialSeen') and (player:GetAttribute('BuiltCount') or 0)==0 and (player:GetAttribute('GuestsHosted') or 0)==0 and (player:GetAttribute('Prestige') or 0)==0
  if fresh then api.Open() end
 end)
 return api
end
return M
