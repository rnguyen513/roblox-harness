local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Http=game:GetService("HttpService")
local Debris=game:GetService("Debris")
local player=Players.LocalPlayer
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false) end)
local C=require(RS.Prism.Config)
local A=require(RS.Prism.Architecture)
local G=require(RS.Prism.Activities)
local Layout=require(RS.Prism.Layout)
local Goals=require(RS.Prism.Goals)
local D=require(RS.Prism.Development)
local U=require(script.UI);local c=U.Colors
local remotes=RS.Prism:WaitForChild("Remotes")
local settings={reduceMotion=false,sound=true,activityOpen=false}
U.SetSettings(settings)
local presentation
local function chime(pitch)
 if not settings.sound then return end
 local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/volume_slider.ogg";sound.Volume=.16;sound.PlaybackSpeed=pitch or 1;sound.Parent=game:GetService("SoundService");sound:Play();Debris:AddItem(sound,2)
end
settings.chime=chime
local gui=U.New("ScreenGui",player:WaitForChild("PlayerGui"),{Name="PrismHUD",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=5})
local canvas=U.Frame(gui,"Canvas",0,0,1280,720);canvas.BackgroundTransparency=1;canvas.AnchorPoint=Vector2.new(.5,.5);canvas.Position=UDim2.fromScale(.5,.5)
local scale=U.New("UIScale",canvas,{Scale=1})
local function resize() local v=workspace.CurrentCamera.ViewportSize;scale.Scale=math.min(v.X/1280,v.Y/720) end
resize();workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
local guidance=require(script.Guidance).Start(canvas,settings)
local function send(verb,arg) remotes.Action:FireServer(verb,arg) end
local function attr(key,fallback) local value=player:GetAttribute(key);return value==nil and fallback or value end
local function decoded(key) local ok,result=pcall(Http.JSONDecode,Http,attr(key,"{}"));return ok and result or {} end
local wallet=U.Frame(canvas,"Wallet",24,78,266,87,c.Panel);U.Stroke(wallet)
U.Text(wallet,"Eyebrow","YOUR PALACE",16,10,220,16,10,c.Muted,Enum.Font.GothamBold)
local balance=U.Text(wallet,"Balance","$250",16,29,230,34,29,c.Gold,Enum.Font.GothamBold)
local income=U.Text(wallet,"Income","+$0 / sec",16,64,230,17,12,c.Teal)
local brandPill=U.Frame(canvas,"BrandPill",443,24,394,59,c.Panel);brandPill.BackgroundTransparency=.15;U.Stroke(brandPill)
local brand=U.Text(canvas,"Brand","PRISM  /  PALACE",453,28,374,30,20,c.Gold,Enum.Font.GothamBold);brand.TextXAlignment=Enum.TextXAlignment.Center
local rank=U.Text(canvas,"Rank","SIGNATURE  •  ERA 1",453,59,374,18,10,c.Muted,Enum.Font.GothamBold);rank.TextXAlignment=Enum.TextXAlignment.Center
local nav=U.Frame(canvas,"Navigation",1111,78,145,206,c.Panel);U.Stroke(nav)
local catalog=U.Button(nav,"Catalog","DIRECTORY  [B]",9,10,127,43,c.Gold)
local home=U.Button(nav,"Home","MY OFFICE",9,62,127,37,c.Raised);home.TextColor3=c.White;home.Activated:Connect(function() guidance.Mark("office") end)
local goalButton=U.Button(nav,"Goals","GOALS",9,107,127,37,c.Raised);goalButton.TextColor3=c.White
local settingsButton=U.Button(nav,"Settings","SETTINGS",9,152,127,37,c.Raised);settingsButton.TextColor3=c.Muted;settingsButton.TextSize=12
local objective=U.Frame(canvas,"Objective",24,177,266,105,c.Panel);U.Stroke(objective)
U.Text(objective,"Eyebrow","NEXT MILESTONE",15,10,230,16,10,c.Teal,Enum.Font.GothamBold)
local objectiveTitle=U.Text(objective,"Title","A palace of your own",15,31,235,24,16,c.White,Enum.Font.GothamBold)
local objectiveBody=U.Text(objective,"Body","Claim a plot to begin",15,59,235,33,12,c.Muted);objectiveBody.TextWrapped=true;objectiveBody.TextYAlignment=Enum.TextYAlignment.Top
-- Keep the economy readable even when Roblox's chat window is expanded.
local chat=game:GetService("TextChatService")
local function arrangeLeftRail()
 local inset=game:GetService("GuiService"):GetGuiInset()
 local bottom=math.max(chat.ChatWindowConfiguration.AbsolutePosition.Y+chat.ChatWindowConfiguration.AbsoluteSize.Y,chat.ChatInputBarConfiguration.AbsolutePosition.Y+chat.ChatInputBarConfiguration.AbsoluteSize.Y)+inset.Y
 local offset=(workspace.CurrentCamera.ViewportSize.Y-720*scale.Scale)/2
 local y=math.clamp((bottom-offset)/scale.Scale+14,300,370)
 wallet.Position=UDim2.fromOffset(24,y);objective.Position=UDim2.fromOffset(24,y+99)
end
for _,config in ipairs({chat.ChatWindowConfiguration,chat.ChatInputBarConfiguration}) do
 config:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrangeLeftRail)
 config:GetPropertyChangedSignal("AbsolutePosition"):Connect(arrangeLeftRail)
end
scale:GetPropertyChangedSignal("Scale"):Connect(arrangeLeftRail);task.defer(arrangeLeftRail)
local saveStatus=U.Text(canvas,"SaveStatus","Loading your palace…",27,690,325,16,10,c.Muted)
local keys=U.Text(canvas,"Controls","WASD move   •   E interact   •   F host",900,690,352,16,10,c.Muted);keys.TextXAlignment=Enum.TextXAlignment.Right
local toast=U.Frame(canvas,"Toast",388,87,504,52,c.Panel);U.Stroke(toast,c.Teal,.3);toast.Visible=false;toast.ZIndex=30
local toastText=U.Text(toast,"Message","",16,7,472,38,14,c.White,Enum.Font.GothamBold);toastText.TextWrapped=true;toastText.TextXAlignment=Enum.TextXAlignment.Center;toastText.ZIndex=31
local toastSerial=0
local function notify(msg,good)
 toastSerial+=1;local serial=toastSerial;toastText.Text=msg;toastText.TextColor3=good and c.Teal or c.Gold;toast.Visible=true
 task.delay(3.2,function() if serial==toastSerial then toast.Visible=false end end)
end
local milestone=U.Frame(canvas,"MilestoneToast",357,682,566,30,c.Panel);U.Stroke(milestone,c.Gold,.2);milestone.Visible=false;milestone.ZIndex=34
local milestoneText=U.Text(milestone,"Message","",12,3,542,24,12,c.Gold,Enum.Font.GothamBold);milestoneText.TextXAlignment=Enum.TextXAlignment.Center;milestoneText.ZIndex=35
local milestoneQueue={};local showingMilestone=false
local function celebrateGoal(message)
 table.insert(milestoneQueue,message)
 if showingMilestone then return end;showingMilestone=true
 task.spawn(function()
  while #milestoneQueue>0 do
   milestoneText.Text="GOAL COMPLETE  /  "..table.remove(milestoneQueue,1);milestone.Visible=true;chime(1.6);task.wait(4)
   milestone.Visible=false;task.wait(.2)
  end
  showingMilestone=false
 end)
end
local welcome=U.Frame(canvas,"Welcome",403,438,474,207,c.Panel);U.Stroke(welcome,c.Gold,.35)
U.Text(welcome,"Eyebrow","A LITTLE AMBITION. A LOT OF POSSIBILITY.",24,17,426,19,10,c.Teal,Enum.Font.GothamBold)
U.Text(welcome,"Title","Your palace starts here.",24,45,426,36,26,c.Gold,Enum.Font.GothamBold)
local welcomeBody=U.Text(welcome,"Description","Walk to a palace entrance to claim it.\nLay foundations, build salons, then rise four floors.",24,91,426,43,14,c.Muted);welcomeBody.TextWrapped=true
local claim=U.Button(welcome,"Claim","FIND A VACANT PALACE  →",24,149,426,42,c.Teal);claim.Activated:Connect(function() guidance.Mark("claim") end)
local bottom=U.Frame(canvas,"Management",329,604,622,74,c.Panel);U.Stroke(bottom,c.Gold,.5)
local icon=U.Text(bottom,"Icon","◆",14,12,48,48,33,c.Teal,Enum.Font.GothamBold);icon.TextXAlignment=Enum.TextXAlignment.Center
local nextName=U.Text(bottom,"NextName","Aurora Arcade",73,10,280,24,17,c.White,Enum.Font.GothamBold)
local nextIncome=U.Text(bottom,"NextIncome","+$5 / sec",73,36,275,18,12,c.Teal)
local progress=U.Frame(bottom,"Progress",73,61,276,3,c.Raised);local fill=U.Frame(progress,"Fill",0,0,0,3,c.Teal)
local buy=U.Button(bottom,"Buy","FIND INSTALLATION",369,13,238,47,c.Gold)
local host=U.Button(canvas,"Host","FIND GUEST SERVICES",24,621,266,57,c.Teal)
local streak=U.Text(canvas,"Streak","GUESTS "..math.min(attr("GuestsHosted",0),C.MaxGuests).." / "..C.MaxGuests.."  ·  welcome every 8 seconds",26,597,266,18,11,c.Muted)
-- One collection panel with a real model preview and a focused action.
local shade=U.Frame(canvas,"MenuShade",0,0,1280,720,c.Ink);shade.BackgroundTransparency=.35;shade.Active=true;shade.Visible=false;shade.ZIndex=8
local panel=U.Frame(shade,"BuildPanel",225,83,830,558,c.Panel);U.Stroke(panel,c.Gold,.5)
U.Text(panel,"Title","The palace collection",24,18,700,31,28,c.Gold,Enum.Font.GothamBold)
U.Text(panel,"Subtitle","20 attractions. One extraordinary palace.",24,53,720,22,13,c.Muted)
local close=U.Button(panel,"Close","×",772,16,36,36,c.Raised);close.TextColor3=c.White;close.TextSize=24
local scroll=U.New("ScrollingFrame",panel,{Name="Items",Position=UDim2.fromOffset(18,130),Size=UDim2.fromOffset(424,407),CanvasSize=UDim2.fromOffset(0,math.ceil(#C.Items/2)*134),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=c.Gold})
local viewport=U.New("ViewportFrame",panel,{Name="Preview",Position=UDim2.fromOffset(463,130),Size=UDim2.fromOffset(347,239),BackgroundColor3=Color3.fromRGB(11,18,30),BorderSizePixel=0,Ambient=Color3.fromRGB(169,181,201),LightColor=Color3.fromRGB(255,233,198),LightDirection=Vector3.new(-1,-1,-1)});U.Corner(viewport)
local previewCamera=U.New("Camera",viewport,{FieldOfView=38});viewport.CurrentCamera=previewCamera
local worldModel=U.New("WorldModel",viewport,{Name="PreviewWorld"})
local previewName=U.Text(panel,"PreviewName","Aurora Arcade",465,382,343,25,20,c.White,Enum.Font.GothamBold)
local previewDesc=U.Text(panel,"Description","",465,418,342,48,13,c.Muted);previewDesc.TextWrapped=true;previewDesc.TextYAlignment=Enum.TextYAlignment.Top
local previewDetail=U.Text(panel,"Details","",465,474,342,20,12,c.Teal)
local previewAction=U.Button(panel,"Purchase","FIND INSTALLATION",465,503,342,36,c.Gold)
local selected=1;local rows={};local previewKey="";local previewModel
local function renderPreview(item,prestige,worldModel,previewCamera)
 worldModel:ClearAllChildren()
 local plot=U.New("Model",worldModel,{Name="PreviewPlot"});plot:SetAttribute("Origin",Vector3.new(-item.x,-1.1-(item.y or 0),-item.z));U.New("Folder",plot,{Name="Built"})
 local previewModel=A.BuildItem(plot,item,prestige,attr("Theme",1))
 for _,v in ipairs(previewModel:GetDescendants()) do if v:IsA("ProximityPrompt") or v:IsA("ParticleEmitter") or v:IsA("PointLight") or v.Name=="Activity marker" or v.Name=="Interaction" then v:Destroy() end end
 -- SurfaceGuis do not render in ViewportFrames; use physical reel inlays in previews.
 for _,screen in ipairs(previewModel:GetDescendants()) do
  if screen:IsA("BasePart") and screen.Name=="AnimatedScreen" then
   for i=-1,1 do
    local reel=A.Part(previewModel,"Preview reel",Vector3.new(.92,1.5,.04),screen.CFrame*CFrame.new(i*1.1,0,-.16),c.White)
    local gem=A.Part(previewModel,"Preview symbol",Vector3.new(.44,.44,.08),screen.CFrame*CFrame.new(i*1.1,0,-.21)*CFrame.Angles(0,0,math.pi/4),C.Colors[item.color])
   end
  end
 end
 local cf,size=previewModel:GetBoundingBox();local center=cf.Position
 local distance=math.max(size.X,size.Y,size.Z)*1.65
 previewCamera.CFrame=CFrame.lookAt(center+Vector3.new(distance*.5,distance*.44,distance*.8),center)
end
local function buildPreview(item,prestige)
 local key=item.id..":"..prestige..":"..attr("Theme",1);if key==previewKey then return end;previewKey=key
 renderPreview(item,prestige,worldModel,previewCamera)
end
local refresh
local function selectItem(i)
 selected=i;local item=C.Items[i];buildPreview(item,attr("Prestige",0));previewName.Text=item.name;previewDesc.Text=item.zone.." · "..item.desc.." Play: "..G.Definitions[item.id].title
 if refresh then refresh() end
end
local Icons=require(script.Icons)
for i,item in ipairs(C.Items) do
 local row=U.Button(scroll,item.id,"",((i-1)%2)*210,math.floor((i-1)/2)*134,200,124,c.Raised)
 row.AutoButtonColor=false
 local tileAccent=C.Colors[item.color]
 local badge=U.Frame(row,'Art',12,10,48,48,tileAccent:Lerp(c.Ink,.72));U.Stroke(badge,tileAccent,.4)
 Icons.Draw(badge,item.kind,tileAccent,48)
 local ordinal=U.Text(row,'Index',string.format('%02d',i),152,12,36,22,15,c.Muted,Enum.Font.GothamBold);ordinal.TextXAlignment=Enum.TextXAlignment.Right
 local name=U.Text(row,'Name',item.name,12,63,177,22,14,c.White,Enum.Font.GothamBold);name.TextTruncate=Enum.TextTruncate.AtEnd
 local status=U.Text(row,'Status','',12,90,177,28,10,c.Muted);status.TextWrapped=true
 local meter=U.Frame(row,'MasteryTrack',72,44,111,4,c.Ink);local masteryFill=U.Frame(meter,'Fill',0,0,0,4,tileAccent)
 row.Activated:Connect(function() selectItem(i) end);rows[i]={button=row,status=status,masteryFill=masteryFill}
end
local search=U.New('TextBox',panel,{Name='Search',Position=UDim2.fromOffset(18,88),Size=UDim2.fromOffset(231,32),BackgroundColor3=c.Ink,BorderSizePixel=0,Text='',PlaceholderText='Search attractions…',PlaceholderColor3=c.Muted,TextColor3=c.White,TextSize=13,Font=Enum.Font.GothamMedium,ClearTextOnFocus=false});U.Corner(search,10)
local filter='ALL';local filters={}
local empty=U.Text(scroll,'Empty','No matching attractions.',8,12,386,30,16,c.Muted);empty.Visible=false
local function filterCollection()
 local count=attr('BuiltCount',0);local n=0;local query=search.Text:lower()
 for i,row in ipairs(rows) do
  local item=C.Items[i];local matches=query=='' or (item.name..' '..item.zone..' '..G.Definitions[item.id].title):lower():find(query,1,true)
  local visible=matches and (filter=='ALL' or filter=='OPEN' and i<=count or filter=='NEXT' and i==count+1)
  row.button.Visible=visible and true or false
  if visible then row.button.Position=UDim2.fromOffset(n%2*210,math.floor(n/2)*134);n+=1 end
 end
 scroll.CanvasSize=UDim2.fromOffset(0,math.ceil(n/2)*134);empty.Visible=n==0
 for key,button in pairs(filters) do button.BackgroundColor3=key==filter and c.Teal or c.Raised;button.TextColor3=key==filter and c.Ink or c.White end
end
for i,key in ipairs({'ALL','OPEN','NEXT'}) do
 local button=U.Button(panel,'Filter'..key,key,258+(i-1)*62,88,56,32,c.Raised);button.TextSize=10;filters[key]=button
 button.Activated:Connect(function() filter=key;filterCollection();scroll.CanvasPosition=Vector2.zero end)
end
search:GetPropertyChangedSignal('Text'):Connect(function() filterCollection();scroll.CanvasPosition=Vector2.zero end)
filterCollection()

local goalsPanel=U.Frame(shade,"GoalsPanel",311,93,658,538,c.Panel);goalsPanel.Visible=false;U.Stroke(goalsPanel,c.Gold,.5)
U.Text(goalsPanel,"Title","Build your legacy",24,17,570,35,28,c.Gold,Enum.Font.GothamBold)
U.Text(goalsPanel,"Sub","Permanent milestones  ·  Rewards arrive automatically",24,57,588,22,13,c.Muted)
local goalsClose=U.Button(goalsPanel,"Close","×",600,17,34,34,c.Raised);goalsClose.TextColor3=c.White
local goalScroll=U.New("ScrollingFrame",goalsPanel,{Name="Goals",Position=UDim2.fromOffset(18,100),Size=UDim2.fromOffset(622,418),CanvasSize=UDim2.fromOffset(0,#Goals*90),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=c.Gold})
local goalRows={};local goalMeters={}
for i,g in ipairs(Goals) do
 local f=U.Frame(goalScroll,g.id,0,(i-1)*90,610,82,c.Raised)
 local art=U.Frame(f,'Icon',13,17,46,46,c.Ink);Icons.Draw(art,g.field=='prestige' and 'crown' or g.field=='count' and 'columns' or g.field=='hosted' and 'lounge' or 'slots',i%2==0 and c.Pink or c.Teal,46)
 U.Text(f,"Title",g.title,73,9,344,23,16,c.White,Enum.Font.GothamBold)
 U.Text(f,"Hint",g.hint,73,37,349,19,12,c.Muted)
 local meter=U.Frame(f,'Track',73,67,344,4,c.Ink);goalMeters[i]=U.Frame(meter,'Fill',0,0,0,4,c.Teal)
 local status=U.Text(f,"Status","",432,15,164,46,13,c.Teal);status.TextXAlignment=Enum.TextXAlignment.Right
 goalRows[i]=status
end
local settingsPanel=U.Frame(shade,"SettingsPanel",424,164,432,450,c.Panel);settingsPanel.Visible=false;U.Stroke(settingsPanel)
U.Text(settingsPanel,"Title","Make yourself comfortable",24,19,385,35,20,c.Gold,Enum.Font.GothamBold)
local motionButton=U.Button(settingsPanel,"Motion","REDUCED MOTION: OFF",24,78,384,46,c.Raised);motionButton.TextColor3=c.White
local soundButton=U.Button(settingsPanel,"Sound","SOUND EFFECTS: ON",24,137,384,46,c.Raised);soundButton.TextColor3=c.White
U.Text(settingsPanel,"StyleHeading","YOUR HOUSE COLOR  •  SAVED WITH YOUR PALACE",24,201,384,25,10,c.Muted,Enum.Font.GothamBold)
local styleButtons={}
for i,name in ipairs(C.StyleNames) do
 local b=U.Button(settingsPanel,"Style"..i,name,24+(i-1)*99,238,87,51,C.StyleColors[i]);b.TextSize=10
 b.Activated:Connect(function() send("theme",i) end);styleButtons[i]=b
end
local tourButton=U.Button(settingsPanel,"Tour","REPLAY PALACE TOUR",24,310,384,43,c.Teal)
local settingsClose=U.Button(settingsPanel,"Close","DONE",24,382,384,43,c.Gold)
local officePanel=U.Frame(shade,"OfficePanel",343,111,594,494,c.Panel);officePanel.Visible=false;U.Stroke(officePanel,c.Gold,.3)
U.Text(officePanel,"Eyebrow","THE FOUNDER'S DESK",26,19,530,19,11,c.Teal,Enum.Font.GothamBold)
U.Text(officePanel,"Title","Your palace, at a glance",26,49,530,36,26,c.Gold,Enum.Font.GothamBold)
local officeClose=U.Button(officePanel,"Close","×",541,18,30,30,c.Raised);officeClose.TextColor3=c.White
local reserveBox=U.Frame(officePanel,"Reserves",26,106,260,96,c.Raised)
U.Text(reserveBox,"Label","VAULT RESERVES",15,10,230,19,10,c.Muted,Enum.Font.GothamBold)
local officeBalance=U.Text(reserveBox,"Balance","",15,37,230,42,30,c.Gold,Enum.Font.GothamBold)
local incomeBox=U.Frame(officePanel,"Income",305,106,263,96,c.Raised)
U.Text(incomeBox,"Label","RESORT OPERATIONS",15,10,230,19,10,c.Muted,Enum.Font.GothamBold)
local officeIncome=U.Text(incomeBox,"Rate","",15,37,230,45,15,c.Teal,Enum.Font.GothamBold);officeIncome.TextWrapped=true
local officeProgress=U.Text(officePanel,"Collection","",26,225,542,28,18,c.White,Enum.Font.GothamBold)
local officeMastery=U.Text(officePanel,"Mastery","",26,263,542,50,14,c.Muted);officeMastery.TextWrapped=true
local officeNext=U.Button(officePanel,"Next","MARK NEXT INSTALLATION",26,334,542,46,c.Teal)
local officeLegacy=U.Button(officePanel,"Legacy","REVIEW YOUR NEXT ERA",26,395,542,45,c.Gold)
U.Text(officePanel,"Saved","Your mastery and decoration collection remain through prestige.",26,454,542,20,11,c.Muted)
local prestigePanel=U.Frame(shade,"PrestigePanel",338,143,604,433,c.Panel);prestigePanel.Visible=false;U.Stroke(prestigePanel,c.Gold,.4)
local prestigeTitle=U.Text(prestigePanel,"Title","A new era awaits",26,20,550,37,26,c.Gold,Enum.Font.GothamBold)
local prestigeView=U.New("ViewportFrame",prestigePanel,{Name="NextFinish",Position=UDim2.fromOffset(24,79),Size=UDim2.fromOffset(260,202),BackgroundColor3=c.Ink,BorderSizePixel=0,Ambient=Color3.fromRGB(169,181,201),LightColor=Color3.fromRGB(255,233,198),LightDirection=Vector3.new(-1,-1,-1)});U.Corner(prestigeView)
local prestigeWorld=U.New("WorldModel",prestigeView,{Name="PreviewWorld"});local prestigeCamera=U.New("Camera",prestigeView,{FieldOfView=38});prestigeView.CurrentCamera=prestigeCamera
local prestigeBody=U.Text(prestigePanel,"Body","",304,84,274,198,15,c.White);prestigeBody.TextWrapped=true;prestigeBody.TextYAlignment=Enum.TextYAlignment.Top
U.Text(prestigePanel,"ResetNote","Cash and structures reset. Mastery, decorations and discoveries stay.",26,293,552,36,12,c.Muted).TextWrapped=true
local prestigeConfirm=U.Button(prestigePanel,"Confirm","BEGIN THE GILDED ERA",26,337,552,45,c.Gold)
local prestigeCancel=U.Button(prestigePanel,"Cancel","Keep enjoying my palace",26,391,552,26,c.Raised);prestigeCancel.TextColor3=c.Muted;prestigeCancel.TextSize=12
local function closeMenus() shade.Visible=false;for _,child in ipairs(shade:GetChildren()) do if child:IsA("Frame") then child.Visible=false end end;panel.Visible=false;goalsPanel.Visible=false;settingsPanel.Visible=false;prestigePanel.Visible=false;officePanel.Visible=false end
local function openMenu(which)
 if settings.activityOpen then return end
 closeMenus();shade.Visible=true;which.Visible=true
 for _,o in ipairs(shade:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex=9 end end
end
local developmentUI=require(script.DevelopmentUI).Start(canvas,openMenu,closeMenus,guidance,send)
officeClose.Activated:Connect(closeMenus);close.Activated:Connect(closeMenus);goalsClose.Activated:Connect(closeMenus);settingsClose.Activated:Connect(closeMenus);prestigeCancel.Activated:Connect(closeMenus)
local function toggleCatalog()
 if shade.Visible and panel.Visible then closeMenus() else openMenu(panel);selectItem(math.min(#C.Items,attr("BuiltCount",0)+1));filter="ALL";search.Text="";filterCollection();scroll.CanvasPosition=Vector2.new(0,math.max(0,(math.floor((selected-1)/2)-1)*134)) end
end
catalog.Activated:Connect(toggleCatalog);goalButton.Activated:Connect(function() openMenu(goalsPanel) end);settingsButton.Activated:Connect(function() openMenu(settingsPanel) end)
motionButton.Activated:Connect(function() settings.reduceMotion=not settings.reduceMotion;motionButton.Text="REDUCED MOTION: "..(settings.reduceMotion and "ON" or "OFF") end)
soundButton.Activated:Connect(function() settings.sound=not settings.sound;soundButton.Text="SOUND EFFECTS: "..(settings.sound and "ON" or "OFF") end)
previewAction.Activated:Connect(function()
 if selected<=attr("BuiltCount",0)+1 then guidance.Mark(C.Items[selected].id);closeMenus() end
end)
local function openPrestige()
 local prestige=attr("Prestige",0);local nextFinish=C.LuxuryNames[C.Luxury(prestige+1)]
 prestigeTitle.Text="Enter the "..nextFinish.." era";renderPreview(C.Items[1],prestige+1,prestigeWorld,prestigeCamera)
 prestigeBody.Text="YOUR NEXT COLLECTION\n\n"..nextFinish.." craftsmanship.\n+"..((prestige+1)*25).."% permanent income.\n\nRequires all 20 attractions, 20 mastery stars and 25 completed challenges."
 local eligible=attr("BuiltCount",0)==20 and attr("MasteryStars",0)>=20 and attr("RoundsPlayed",0)>=25
 prestigeConfirm.Text=eligible and "BEGIN ERA "..(prestige+2) or "KEEP BUILDING YOUR LEGACY";prestigeConfirm.Active=eligible;prestigeConfirm.BackgroundColor3=eligible and c.Gold or c.Raised;prestigeConfirm.TextColor3=eligible and c.Ink or c.Muted;openMenu(prestigePanel)
end
officeLegacy.Activated:Connect(openPrestige)
officeNext.Activated:Connect(function() local item=C.Items[attr("BuiltCount",0)+1];if item then guidance.Mark(item.id) else guidance.Mark("office") end;closeMenus() end)
buy.Activated:Connect(function()
 local count=attr("BuiltCount",0)
 if count<#C.Items then guidance.Mark(C.Items[count+1].id) else guidance.Mark("office");notify("Visit your office desk to begin a new era.",true) end
end)
prestigeConfirm.Activated:Connect(function() if prestigeConfirm.Active then send("prestige");closeMenus() end end)
host.Activated:Connect(function() if not settings.activityOpen then guidance.Mark("host") end end)
local activityUI=require(script.ActivityClient).Start(canvas,remotes,notify,settings)
local offline=U.Frame(canvas,"OfflineWelcome",396,214,488,303,c.Panel);offline.Visible=false;offline.ZIndex=25;U.Stroke(offline,c.Gold,.25)
U.Text(offline,"Heading","WELCOME BACK",24,23,440,20,12,c.Teal,Enum.Font.GothamBold).TextXAlignment=Enum.TextXAlignment.Center
U.Text(offline,"Title","Your palace kept earning.",24,57,440,36,24,c.Gold,Enum.Font.GothamBold).TextXAlignment=Enum.TextXAlignment.Center
local offlineAmount=U.Text(offline,"Amount","$0",24,111,440,49,38,c.White,Enum.Font.GothamBold);offlineAmount.TextXAlignment=Enum.TextXAlignment.Center
local offlineDetail=U.Text(offline,"Details","",24,173,440,40,13,c.Muted);offlineDetail.TextXAlignment=Enum.TextXAlignment.Center;offlineDetail.TextWrapped=true
local offlineClose=U.Button(offline,"Continue","BACK TO MY PALACE",24,238,440,44,c.Teal);offlineClose.Activated:Connect(function() offline.Visible=false end)
for _,o in ipairs(offline:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex=26 end end
-- Roblox's chat remains available in the world and is restored after focused dialogs.
local chatBeforeModal=nil
local function arrangeModalChat()
 local active=shade.Visible or canvas.ActivityShade.Visible or offline.Visible
 game:GetService("ProximityPromptService").Enabled=not active
 local core=game:GetService("StarterGui")
 if active and chatBeforeModal==nil then
  local ok,enabled=pcall(core.GetCoreGuiEnabled,core,Enum.CoreGuiType.Chat)
  if ok then chatBeforeModal=enabled else chatBeforeModal=true end
  pcall(core.SetCoreGuiEnabled,core,Enum.CoreGuiType.Chat,false)
 elseif not active and chatBeforeModal~=nil then
  pcall(core.SetCoreGuiEnabled,core,Enum.CoreGuiType.Chat,chatBeforeModal);chatBeforeModal=nil
 end
end
for _,modal in ipairs({shade,canvas.ActivityShade,offline}) do modal:GetPropertyChangedSignal("Visible"):Connect(arrangeModalChat) end
arrangeModalChat()
local offlineShown=false
refresh=function()
 local cash,count,inc,prestige=attr("Cash",C.StartCash),attr("BuiltCount",0),attr("Income",0),attr("Prestige",0)
 local awayMultiplier=C.OfflineMultiplier(prestige);local awayPercent=tostring(prestige+1).."%"
 local hasPlot=attr("PlotId",0)>0;local ready=attr("ProfileReady",false);local mastery=decoded("Mastery");local masteryXP=decoded("MasteryXP");local completed=decoded("Goals")
 for i,b in ipairs(styleButtons) do b.Text=(attr("Theme",1)==i and "✓ " or "")..C.StyleNames[i] end
 officeBalance.Text=C.Money(cash);officeIncome.Text=C.Money(inc).." / second online\n"..C.Money(inc*awayMultiplier*3600).." / hour away"
 officeProgress.Text=count.." / 20 attractions  ·  "..C.Rank(count)
 officeMastery.Text=attr("MasteryStars",0).." / 60 mastery stars  ·  "..attr("RoundsPlayed",0).." completed challenges\n"..C.LuxuryNames[C.Luxury(prestige)].." craftsmanship  ·  Era "..(prestige+1)
 if presentation then presentation.SetCash(cash) else balance.Text=C.Money(cash) end;income.Text="+"..C.Money(inc).." / sec  •  "..awayPercent.." while away"
 rank.Text=C.LuxuryNames[C.Luxury(prestige)]:upper().."  /  ERA "..(prestige+1).."  /  "..attr("MasteryStars",0).." ★"
 welcome.Visible=not hasPlot;claim.Text=ready and "FIND A VACANT PALACE  →" or "RESTORING YOUR PALACE…";claim.Active=ready
 bottom.Visible=hasPlot;host.Visible=hasPlot;streak.Visible=hasPlot;home.Visible=hasPlot
 saveStatus.Text=attr("SessionOnly",false) and "STUDIO PREVIEW  •  progress resets here" or "● "..attr("SaveStatus","Loading").."  •  earns "..awayPercent.." while away"
 host.Text="FIND GUEST SERVICES"
 streak.Text=attr("Combo",0)>0 and "HOST STREAK  "..attr("Combo",0).." / 10  •  +"..attr("Combo",0)*5 .."%" or "GUESTS "..math.min(attr("GuestsHosted",0),C.MaxGuests).." / "..C.MaxGuests.."  ·  welcome every 8 seconds"
 local item=C.Items[count+1]
 if item then
  nextName.Text=item.name;icon.Text=G.Definitions[item.id].symbol
  nextIncome.Text=C.Money(item.cost).."  ·  +"..C.Money(C.Income(count+1,prestige)-inc).."/s  ·  "..count.."/20"
  buy.Text=cash>=item.cost and "FIND INSTALLATION  →" or C.Money(item.cost-cash).." TO GO"
  buy.BackgroundColor3=cash>=item.cost and c.Gold or c.Raised;buy.TextColor3=cash>=item.cost and c.Ink or c.Muted
  fill.Size=UDim2.fromOffset(math.clamp(cash/item.cost,0,1)*276,3)
 else icon.Text="★";nextName.Text="Your five-star palace";nextIncome.Text="A new era. A more luxurious collection.";buy.Text="VISIT YOUR OFFICE  →";buy.BackgroundColor3=c.Gold;buy.TextColor3=c.Ink;fill.Size=UDim2.fromOffset(276,3) end
 if not hasPlot then objectiveTitle.Text="A palace of your own";objectiveBody.Text="Walk to an entrance. Start from an empty plot and build your own palace."
 elseif count==0 then objectiveTitle.Text="Open Aurora Arcade";objectiveBody.Text="Visit guest services in the entrance pavilion. Then walk to the marked installation site."
 elseif attr("RoundsPlayed",0)==0 then objectiveTitle.Text="Try your first attraction";objectiveBody.Text="Walk to your attraction and press E. Earn mastery XP and a service reward."
 else
  local nextGoal;for _,goal in ipairs(Goals) do if not completed[goal.id] then nextGoal=goal;break end end
  objectiveTitle.Text=nextGoal and nextGoal.title or "A palace to be proud of"
  objectiveBody.Text=nextGoal and nextGoal.hint.."  •  +"..C.Money(nextGoal.reward) or "All goals complete. Perfect your collection and begin a new era."
 end
 local structures=decoded('Structures');local needed=item and D.Missing(structures,D.Required(item))
 if hasPlot and needed then
  nextName.Text=needed.name;icon.Text='◆';nextIncome.Text=C.Money(needed.cost)..'  ·  Construction project'
  buy.Text='FIND CONSTRUCTION  →';buy.BackgroundColor3=c.Teal;buy.TextColor3=c.Ink
  fill.Size=UDim2.fromOffset(needed.cost==0 and 276 or math.clamp(cash/needed.cost,0,1)*276,3)
  objectiveTitle.Text='Build '..needed.name;objectiveBody.Text=needed.desc
 end
 if presentation then
  local ratio=0
  if not hasPlot then ratio=0 elseif count==0 then ratio=cash/C.Items[1].cost elseif attr('RoundsPlayed',0)==0 then ratio=0
  else
   ratio=1;local fields={hosted=attr('GuestsHosted',0),rounds=attr('RoundsPlayed',0),count=count,prestige=prestige,stars=attr('MasteryStars',0)}
   for _,goal in ipairs(Goals) do if not completed[goal.id] then ratio=fields[goal.field]/goal.target;break end end
  end
  presentation.SetObjective(ratio)
 end
 for i,row in ipairs(rows) do
  local owned=i<=count;row.button.BackgroundColor3=i==selected and Color3.fromRGB(49,61,76) or c.Raised
  row.masteryFill.Size=UDim2.fromOffset(math.clamp((masteryXP[C.Items[i].id] or 0)/800,0,1)*111,4)
  row.status.Text=owned and "OPEN  "..U.Stars(mastery[C.Items[i].id] or 0) or i==count+1 and C.Money(C.Items[i].cost).."  •  NEXT TO BUILD" or "LOCKED  ·  Install #"..tostring(i-1)
  row.status.TextColor3=owned and c.Teal or i==count+1 and c.Gold or c.Muted
 end
 filterCollection()
 local si=C.Items[selected]
 previewDetail.Text=C.LuxuryNames[C.Luxury(prestige)].." finish  •  "..(selected<=count and U.Stars(mastery[si.id] or 0).."  ·  "..(masteryXP[si.id] or 0).." XP" or "+"..C.Money(C.Income(selected,prestige)-C.Income(selected-1,prestige)).." / sec")
 previewAction.Text=selected<=count and "MARK PLAY LOCATION  →" or selected==count+1 and "MARK INSTALLATION  →" or "LOCKED  /  BUILD IN ORDER"
 previewAction.BackgroundColor3=selected<=count and c.Teal or selected==count+1 and c.Gold or c.Raised;previewAction.TextColor3=selected>count+1 and c.Muted or c.Ink
 for i,goal in ipairs(Goals) do
  local fields={hosted=attr("GuestsHosted",0),rounds=attr("RoundsPlayed",0),count=count,prestige=prestige,stars=attr("MasteryStars",0)}
  goalMeters[i].Size=UDim2.fromOffset(math.clamp(fields[goal.field]/goal.target,0,1)*344,4)
  goalRows[i].Text=completed[goal.id] and "COMPLETED ✓" or math.min(goal.target,fields[goal.field]).." / "..goal.target.."\n+"..C.Money(goal.reward)
 end
 if ready and not offlineShown then
  offlineShown=true
  local amount=attr("OfflineCash",0)
  if amount>0 then
   offline.Visible=true;offlineAmount.Text="+"..C.Money(amount)
   local seconds=attr("OfflineSeconds",0);local duration=seconds>=3600 and string.format("%.1f hours",seconds/3600) or seconds>=60 and tostring(math.floor(seconds/60)).." minutes" or tostring(seconds).." seconds"
   offlineDetail.Text=duration.." away at "..awayPercent.." income.\nAlready added to your balance."
  end
 end
end
for _,name in ipairs({"Cash","BuiltCount","Income","PlotId","Combo","Prestige","Mastery","MasteryStars","Goals","GuestsHosted","RoundsPlayed","HostReward","HostReadyAt","MasteryXP","ProfileReady","SaveStatus","SessionOnly","Theme","Structures","Decorations"}) do player:GetAttributeChangedSignal(name):Connect(refresh) end
refresh()
UIS.InputBegan:Connect(function(input,processed)
 if processed or settings.activityOpen or settings.tourOpen then return end
 if input.KeyCode==Enum.KeyCode.F then send("host") elseif input.KeyCode==Enum.KeyCode.B then toggleCatalog() elseif input.KeyCode==Enum.KeyCode.Q then closeMenus() end
end)
local effects=U.New("Folder",workspace,{Name="PrismClientFX"})
local function burst(id)
 if settings.reduceMotion then return end
 local plot=workspace.PrismWorld.Plots:FindFirstChild("Plot"..attr("PlotId",0));local item=C.ById[id];if not plot or not item then return end
 local model=plot.Built:FindFirstChild(id)
 if model then local h=U.New("Highlight",model,{FillColor=c.Teal,FillTransparency=.55,OutlineColor=c.Gold,OutlineTransparency=.1});Tween:Create(h,TweenInfo.new(1.3),{FillTransparency=1,OutlineTransparency=1}):Play();Debris:AddItem(h,1.5) end
 local p=A.Part(effects,"Celebration",Vector3.one,CFrame.new(Layout.World(plot,Vector3.new(item.x,7+(item.y or 0),item.z))),c.Teal);p.Transparency=1;p.CanCollide=false
 local e=U.New("ParticleEmitter",p,{Rate=0,Lifetime=NumberRange.new(1,1.6),Speed=NumberRange.new(7,16),SpreadAngle=Vector2.new(180,180),Acceleration=Vector3.new(0,-12,0),Color=ColorSequence.new(c.Gold,c.Teal),Size=NumberSequence.new(.17),LightEmission=.5});e:Emit(34);Debris:AddItem(p,2)
end
remotes.Notice.OnClientEvent:Connect(function(msg,good,kind,id)
 if kind=="lift" then developmentUI.OpenLift()
 elseif kind=="construction" then notify(msg,true);chime(1.4);guidance.Clear()
 elseif kind=="office" then
  openMenu(officePanel)
 elseif kind=="goal" then
  celebrateGoal(msg)
 elseif kind=="host" then
  if not settings.reduceMotion then local pop=U.Text(canvas,"CashPop",msg,80,558,175,28,21,c.Teal,Enum.Font.GothamBold);Tween:Create(pop,TweenInfo.new(.8),{Position=UDim2.fromOffset(80,526),TextTransparency=1}):Play();Debris:AddItem(pop,.9) end
 else
  if kind~="build" then notify(msg,good) end;if good then chime(kind=="build" and 1.4 or 1.15) end
  if kind=="build" then if presentation then presentation.ShowUnlock(id) end;burst(id);guidance.Mark(id);previewKey="";if panel.Visible then selectItem(math.min(#C.Items,attr("BuiltCount",0)+1)) end
  elseif kind=="prestige" then previewKey="";guidance.Mark("host") end
 end
end)
remotes.Activity.OnClientEvent:Connect(function(event) if event=='start' then guidance.Clear() end end)
require(script.Guests).Start(settings)
require(script.Ambience).Start(settings)
player.CameraMinZoomDistance=3;player.CameraMaxZoomDistance=32
local function orient()
 task.wait(.45);if settings.activityOpen or settings.tourOpen then return end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if root then workspace.CurrentCamera.CFrame=CFrame.lookAt(root.Position+Vector3.new(6,6,10),root.Position+Vector3.new(0,1,-3)) end
end
player:GetAttributeChangedSignal("PlotId"):Connect(orient)
player.CharacterAdded:Connect(function() task.wait(.2);orient() end)
if player.Character then task.spawn(orient) end
local tour=require(script.Tutorial).Start(gui,settings,guidance)
tourButton.Activated:Connect(function() closeMenus();tour.Open() end)
require(script.WorldFX).Start(settings)
require(script.Interaction).Start(canvas,settings)
presentation=require(script.Presentation).Start(canvas,settings)
U.StartLighting(canvas,settings)
refresh()
print("[Prism Palace] physical directory • enclosed resort • animated guests • cumulative mastery")
