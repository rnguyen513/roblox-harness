local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local UIS=game:GetService('UserInputService')
local Tween=game:GetService('TweenService')
local RS=game:GetService('ReplicatedStorage')
local C=require(RS.Prism.Config)
local G=require(RS.Prism.Activities)
local L=require(RS.Prism.Layout)
local U=require(script.Parent.UI)
local col=U.Colors
local M={}
function M.Start(canvas,remotes,notify,settings)
 local player=Players.LocalPlayer
 local shade=U.Frame(canvas,'ActivityShade',0,0,1280,720,col.Ink);shade.BackgroundTransparency=.23;shade.Active=true;shade.Visible=false;shade.ZIndex=20
 local panel=U.Frame(shade,'ActivityPanel',278,89,724,551,col.Panel);U.Stroke(panel,col.Gold,.4)
 local category=U.Text(panel,'Category','PRISM SKILL CLUB',27,18,641,18,11,col.Teal,Enum.Font.GothamBold)
 local title=U.Text(panel,'Title','A moment of mastery',27,42,641,37,27,col.White,Enum.Font.GothamBold)
 local hint=U.Text(panel,'Hint','',27,86,462,35,14,col.Muted);hint.TextWrapped=true
 local close=U.Button(panel,'Close','×',668,16,36,36,col.Raised);close.TextColor3=col.White;close.TextSize=24
 local felt=U.Frame(panel,'Table',24,131,676,305,Color3.new(1,1,1));local feltGradient=U.Gradient(felt,Color3.fromRGB(24,75,65),Color3.fromRGB(12,30,38));U.Stroke(felt,col.Gold,.5,2)
 local stage=U.Frame(felt,'Stage',10,9,656,287,col.Ink);stage.BackgroundTransparency=1
 local status=U.Text(panel,'Status','',27,448,430,24,13,col.Teal,Enum.Font.GothamBold)
 local track=U.Frame(panel,'Progress',27,482,418,4,col.Raised);local fill=U.Frame(track,'Fill',0,0,0,4,col.Teal)
 local primary=U.Button(panel,'Primary','CHOOSE BELOW',472,450,228,47,col.Gold)
 local back=U.Button(panel,'Return','BACK TO THE FLOOR',250,450,207,47,col.Raised);back.TextColor3=col.White;back.Visible=false
 local footer=U.Text(panel,'Footer','',27,513,671,18,10,col.Muted);footer.TextXAlignment=Enum.TextXAlignment.Center
 local feedback=U.Frame(panel,'RoundFeedback',504,86,196,32,col.Raised);feedback.Visible=false
 local feedbackText=U.Text(feedback,'Text','',0,0,196,32,13,col.Teal,Enum.Font.GothamBold);feedbackText.TextXAlignment=Enum.TextXAlignment.Center
 local feedbackSerial=0
 local current,controls,savedCamera,cameraTween;local waiting=false;local buttons={};local memoryButtons={};local dots={};local cursor,beatNote;local ornaments={};local lastLit=-1;local lastWave
 local onAnswer
 local function layer() for _,o in ipairs(shade:GetDescendants()) do if o:IsA('GuiObject') then o.ZIndex=22 end end end
 local function clearStage() stage:ClearAllChildren();buttons={};memoryButtons={};dots={};cursor=nil;beatNote=nil;ornaments={};lastLit=-1 end
 local function setPrimary(text,enabled) primary.Text=text;primary.Active=enabled;primary.BackgroundColor3=enabled and col.Gold or col.Raised;primary.TextColor3=enabled and col.Ink or col.Muted end
 local function hide()
  current=nil;waiting=false;shade.Visible=false;clearStage();lastWave=nil;settings.activityOpen=false;feedback.Visible=false;feedbackSerial+=1
  if cameraTween then cameraTween:Cancel();cameraTween=nil end
  local camera=workspace.CurrentCamera;camera.CameraType=Enum.CameraType.Custom
  local humanoid=player.Character and player.Character:FindFirstChildOfClass('Humanoid');if humanoid then camera.CameraSubject=humanoid end
  if savedCamera then camera.CFrame=savedCamera.cf;savedCamera=nil end
  if controls then controls:Enable() end
 end
 local function cancel() remotes.Action:FireServer('cancel');hide() end
 close.Activated:Connect(cancel);back.Activated:Connect(cancel)
 local function center(parent,name,text,x,y,w,h,size,color)
  local t=U.Text(parent,name,text,x,y,w,h,size,color or col.White,Enum.Font.GothamBold);t.TextXAlignment=Enum.TextXAlignment.Center;return t
 end
 local function card(parent,name,data,x,y,w,h)
  w=w or 75;h=h or 105
  local f=U.Frame(parent,name,x,y,w,h,Color3.fromRGB(242,237,222));U.Stroke(f,col.Gold,.4)
  local color=G.Red(data.suit) and Color3.fromRGB(183,48,75) or Color3.fromRGB(24,36,52)
  U.Text(f,'Rank',G.Rank(data.rank),7,5,w-14,25,21,color,Enum.Font.GothamBold)
  center(f,'Suit',G.Suits[data.suit],0,29,w,h-34,38,color)
  f:SetAttribute('Rank',data.rank);f:SetAttribute('Suit',data.suit);return f
 end
 local function die(parent,name,n,x,y,size)
  size=size or 48;local f=U.Frame(parent,name,x,y,size,size,col.White);U.Corner(f,8)
  local patterns={{5},{1,9},{1,5,9},{1,3,7,9},{1,3,5,7,9},{1,3,4,6,7,9}}
  for _,k in ipairs(patterns[n]) do local d=U.Frame(f,'Pip',size*(.17+((k-1)%3)*.27),size*(.17+math.floor((k-1)/3)*.27),size*.12,size*.12,col.Ink);U.Corner(d,5) end
  return f
 end
 local function choice(i,text,x,y,w,h)
  local b=U.Button(stage,'Choice'..i,text,x or (16+(i-1)*163),y or 212,w or 147,h or 59,col.White);b.TextSize=16;b.TextWrapped=true
  b.Activated:Connect(function() onAnswer(i) end);buttons[i]=b
  U.Text(b,'Key',tostring(i),6,3,15,14,9,col.Muted,Enum.Font.GothamBold)
  return b
 end
 local function mosaic(parent,name,values,x,y,size)
  local f=U.Frame(parent,name,x,y,size,size,col.Ink);U.Stroke(f,col.Gold,.35)
  for i,v in ipairs(values) do U.Frame(f,'Tile'..i,4+(i-1)%3*(size-8)/3,4+math.floor((i-1)/3)*(size-8)/3,(size-11)/3,(size-11)/3,v==1 and col.Teal or col.Raised) end
  return f
 end
 local function pipe(parent,name,rotation,x,y,size)
  local f=U.Frame(parent,name,x,y,size,size,col.Ink);U.Stroke(f,col.Gold,.45)
  local pairs={{'N','E'},{'E','S'},{'S','W'},{'W','N'}}
  local middle=size*.5;local width=size*.12
  U.Frame(f,'Center',middle-width/2,middle-width/2,width,width,col.Teal)
  for _,port in ipairs(pairs[rotation]) do
   if port=='N' then U.Frame(f,'North',middle-width/2,4,width,middle-4,col.Teal)
   elseif port=='S' then U.Frame(f,'South',middle-width/2,middle,width,middle-4,col.Teal)
   elseif port=='W' then U.Frame(f,'West',4,middle-width/2,middle-4,width,col.Teal)
   else U.Frame(f,'East',middle,middle-width/2,middle-4,width,col.Teal) end
  end
  return f
 end
 local function memoryArt(b,i,id)
  local colors={col.Teal,col.Pink,col.Gold,Color3.fromRGB(181,155,249)}
  if id=='chandelier' or id=='crown' then
   local gem=U.Frame(b,'Crystal',38,30,43,43,colors[i]);gem.Rotation=45;U.Corner(gem,4)
  else center(b,'Symbol',G.Suits[i],0,25,120,60,45,colors[i]) end
 end
 local function render()
  if not current then return end
  local r=current.challenge.rounds[current.index];local kind=r.kind
  clearStage();back.Visible=false;track.Visible=true
  status.Text='CHALLENGE '..current.index..' / '..#current.challenge.rounds
  fill.Size=UDim2.fromOffset((current.index-1)/#current.challenge.rounds*418,4)
  setPrimary(kind=='timing' and 'STOP  [SPACE]' or kind=='rhythm' and 'PLAY KEYS  1–4' or 'CHOOSE  1 / 2 / 3 / 4',kind=='timing')
  if kind=='timing' then
   if r.pour then
    center(stage,'PourHeading','FINISH ORDER '..r.wave..'  /  A CAREFUL POUR',0,7,656,25,17,col.Gold)
    local glass=U.Frame(stage,'Glass',286,48,84,118,col.White);glass.BackgroundTransparency=.6;U.Stroke(glass,col.White,.25)
    local liquid=U.Frame(glass,'Juice',7,48,70,62,col.Gold);ornaments={liquid=liquid}
   elseif current.id=='roulette' then
    local wheel=U.Frame(stage,'Instrument',50,24,155,155,col.Gold);U.Corner(wheel,80)
    local inner=U.Frame(wheel,'Inner',8,8,139,139,col.Ink);U.Corner(inner,70)
    for j=1,16 do local a=j*math.pi/8;local tick=U.Frame(inner,'Tick',66+math.sin(a)*54,66+math.cos(a)*54,5,13,j%2==0 and col.Gold or col.White);tick.Rotation=-j*22.5 end
    center(stage,'Calibration','ATELIER CALIBRATION',235,35,382,30,19,col.Gold)
    center(stage,'CalibrationHint','Steady hands. Watch the mint target.\nNine precise calibrations.',224,78,406,64,15,col.White).TextWrapped=true
    ornaments.needle=U.Frame(inner,'Needle',68,12,3,58,col.Teal);ornaments.needle.AnchorPoint=Vector2.new(.5,1);ornaments.needle.Position=UDim2.fromOffset(70,70)
   elseif current.id=='fountain' then
    center(stage,'WaterBallet','THE ATRIUM WATER BALLET',0,6,656,25,19,col.Gold)
    U.Frame(stage,'Basin',159,143,339,18,col.Gold)
    ornaments.jets={}
    for j=1,5 do local jet=U.Frame(stage,'Jet'..j,182+(j-1)*66,57,22,89,col.Teal);U.Corner(jet,11);table.insert(ornaments.jets,{part=jet,x=182+(j-1)*66,offset=j}) end
   else
    center(stage,'PrecisionHeading','DIAMOND PRECISION  /  '..current.index..' OF 9',0,6,656,25,18,col.Gold)
    for j=1,3 do local gem=U.Frame(stage,'Diamond',221+(j-1)*77,70,49,49,j==((current.index-1)%3)+1 and col.Teal or col.Gold);gem.Rotation=45;U.Corner(gem,5) end
   end
   center(stage,'TimingHint','GOLD = GOOD   /   MINT = PERFECT',0,173,656,24,11,col.White)
   local meter=U.Frame(stage,'TimingTrack',40,213,576,24,col.Ink)
   U.Frame(meter,'GoldZone',576*(r.target-r.tolerance*2.3),0,576*r.tolerance*4.6,24,col.Gold)
   U.Frame(meter,'Perfect',576*(r.target-r.tolerance),0,576*r.tolerance*2,24,col.Teal)
   cursor=U.Frame(meter,'Cursor',0,-7,5,38,col.White)
  elseif kind=='memory' then
   status.Text='PHRASE '..r.wave..' / '..r.waves..'  ·  WATCH, THEN REPEAT'
   for i=1,4 do local b=choice(i,'',45+(i-1)*147,71,124,121);b.BackgroundColor3=col.Raised;memoryArt(b,i,current.id);memoryButtons[i]=b end
   for i=1,#r.sequence do local d=U.Frame(stage,'Step'..i,328-#r.sequence*14+(i-1)*28,27,16,16,col.Raised);U.Corner(d,8);dots[i]=d end
   center(stage,'MemoryInstruction','Repeat the whole phrase after the lights stop.',0,216,656,27,14,col.White)
   lastWave=r.wave
  elseif kind=='twentyone' then
   center(stage,'Question','WHICH CARD COMPLETES 21?',0,4,656,24,14,col.Gold)
   for i,data in ipairs(r.hand) do card(stage,'Hand'..i,data,235+(i-1)*98,42,83,112) end
   center(stage,'Total','VISIBLE TOTAL: '..G.Total21(r.hand),0,165,656,25,15,col.Teal)
   for i,data in ipairs(r.options) do local b=choice(i,'',nil,204,nil,75);card(b,'Card',data,48,5,50,63) end
  elseif kind=='patterns' then
   center(stage,'Question','NAME THIS VISIBLE FIVE-CARD PATTERN',0,4,656,24,13,col.Gold)
   for i,data in ipairs(r.hand) do card(stage,'Hand'..i,data,91+(i-1)*97,51,83,117) end
   for i,label in ipairs(r.options) do choice(i,label,nil,210,nil,65).TextSize=12 end
  elseif kind=='solitaire' then
   center(stage,'Question','BUILD DOWN ONE RANK · ALTERNATE RED AND BLACK',0,4,656,24,12,col.Gold)
   for i=1,3 do local backCard=U.Frame(stage,'TableauBack',271,37+(i-1)*8,83,111,col.Raised);U.Stroke(backCard,col.Gold,.4) end
   card(stage,'TableauTop',r.top,271,61,83,111)
   center(stage,'Foundation','TABLEAU '..r.foundation..' / 9',376,82,239,38,16,col.Teal)
   for i,data in ipairs(r.options) do local b=choice(i,'',nil,204,nil,75);card(b,'Card',data,48,5,50,63) end
  elseif kind=='dice' then
   center(stage,'Question','CHOOSE A PAIR THAT TOTALS',0,10,656,23,14,col.Gold)
   center(stage,'Target',tostring(r.target),0,38,656,88,66,col.White)
   center(stage,'DiceHint','All dice are visible. Find the exact sum.',0,134,656,25,14,col.Teal)
   for i,pair in ipairs(r.options) do local b=choice(i,'',nil,193,nil,84);die(b,'Die1',pair.a,18,24,45);die(b,'Die2',pair.b,82,24,45) end
  elseif kind=='recipe' then
   local labels={'CITRUS','MINT','BERRY','ICE'};local colors={col.Gold,col.Teal,col.Pink,Color3.fromRGB(166,207,238)}
   center(stage,'TicketHeading','ORDER '..r.wave..' / 4  ·  FOLLOW THE TICKET',0,5,656,25,15,col.Gold)
   for i,n in ipairs(r.recipe) do
    local ticket=U.Frame(stage,'Ingredient'..i,66+(i-1)*139,50,107,105,i<r.step and col.Teal or col.Raised)
    center(ticket,'Label',labels[n],0,70,107,22,11,i<r.step and col.Ink or col.White)
    local glass=U.Frame(ticket,'Ingredient',36,16,35,46,colors[n]);U.Corner(glass,8)
    if i==r.step then U.Stroke(ticket,col.Gold,0,2) end
   end
   center(stage,'Instruction','ADD INGREDIENT '..r.step..' OF 4',0,168,656,21,12,col.Teal)
   for i,label in ipairs(labels) do local b=choice(i,label,nil,213,nil,59);b.BackgroundColor3=colors[i];b.TextSize=13 end
  elseif kind=='service' then
   center(stage,'GuestName',r.guest..' PARTY  /  '..r.party..' GUESTS',0,6,656,26,18,col.Gold)
   for i=1,r.party do
    local x=328-r.party*23+(i-1)*46
    local body=U.Frame(stage,'GuestBody',x,99,33,41,({col.Gold,col.Teal,col.Pink,col.White})[(i-1)%4+1]);U.Corner(body,10)
    local head=U.Frame(stage,'GuestHead',x+6,68,22,27,({Color3.fromRGB(225,181,146),Color3.fromRGB(143,103,80),Color3.fromRGB(241,204,166)})[(i-1)%3+1]);U.Corner(head,12)
   end
   center(stage,'SeatingHint','Choose the smallest table with enough seats.',0,162,656,23,14,col.White)
   for i,n in ipairs(r.options) do choice(i,n..' SEATS',nil,211,nil,64) end
  elseif kind=='circuit' then
   center(stage,'CircuitHeading',(current.id=='garden' and 'CONSERVATORY IRRIGATION' or 'LIGHT CIRCUIT')..'  '..r.circuit..' / 9',0,3,656,25,16,col.Gold)
   local board=U.Frame(stage,'Junction',277,51,102,102,col.Ink);U.Stroke(board,col.Gold,.3)
   center(board,'Missing','?',0,14,102,73,52,col.White)
   for _,port in ipairs(r.ports) do
    local x,y=328,102
    if port=='N' then y=37 elseif port=='S' then y=168 elseif port=='W' then x=263 else x=393 end
    local marker=U.Frame(stage,'Port'..port,x-8,y-8,16,16,col.Teal);U.Corner(marker,8)
    center(stage,'PortLabel'..port,port,x-10,y-10,20,20,9,col.Ink)
   end
   center(stage,'CircuitHint','CONNECT BOTH MINT PORTS',0,179,656,20,11,col.White)
   for i,rotation in ipairs(r.options) do local b=choice(i,'',nil,210,nil,69);pipe(b,'Pipe',rotation,48,7,55) end
  elseif kind=='blueprint' then
   center(stage,'BlueprintHeading','REFLECT THE MOSAIC ACROSS ITS VERTICAL AXIS',0,4,656,23,12,col.Gold)
   mosaic(stage,'Original',r.pattern,239,39,104)
   local line=U.Frame(stage,'MirrorAxis',358,33,2,124,col.Gold)
   center(stage,'MirrorLabel','→ MIRROR',379,78,167,33,15,col.Teal)
   for i,pattern in ipairs(r.options) do local b=choice(i,'',nil,187,nil,94);mosaic(b,'Mosaic',pattern,38,8,78) end
  end
  layer()
 end
 onAnswer=function(choiceNumber)
  if not current or current.result or waiting then return end
  local round=current.challenge.rounds[current.index];local now=workspace:GetServerTimeNow();local ready=current.startAt+G.ReadyDelay(round)
  if now<ready then return end
  waiting=true;setPrimary('CHECKING…',false)
  if settings.chime then settings.chime(round.kind=='rhythm' and .8+(choiceNumber or 1)*.16 or 1.18) end
  remotes.Action:FireServer('answer',{token=current.token,index=current.index,choice=choiceNumber,at=now})
  local state=current;local index=current.index
  task.delay(1.4,function() if current==state and current.index==index and waiting then waiting=false end end)
 end
 primary.Activated:Connect(function()
  if current and current.result and primary.Active then local id=current.id;hide();remotes.Action:FireServer('play',id)
  elseif current and current.challenge.rounds[current.index].kind=='timing' then onAnswer() end
 end)
 game:GetService('ContextActionService'):BindActionAtPriority('PrismActivityInput',function(_,state,input)
  if not shade.Visible or UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
  if state==Enum.UserInputState.Begin then
   if input.KeyCode==Enum.KeyCode.Q then cancel()
   elseif current and not current.result then
    local r=current.challenge.rounds[current.index]
    if input.KeyCode==Enum.KeyCode.Space and r.kind=='timing' then onAnswer()
    else local keys={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.Four]=4};if keys[input.KeyCode] and r.kind~='timing' then onAnswer(keys[input.KeyCode]) end end
   end
  end
  return Enum.ContextActionResult.Sink
 end,false,3000,Enum.KeyCode.Space,Enum.KeyCode.Q,Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three,Enum.KeyCode.Four)
 remotes.Activity.OnClientEvent:Connect(function(event,data)
  if event=='close' then hide()
  elseif event=='start' then
   hide();current=data;current.index=1;current.createdAt=data.startAt-.8;settings.activityOpen=true;shade.Visible=true
   local accent=C.Colors[C.ById[data.id].color];feltGradient.Color=ColorSequence.new(accent:Lerp(col.Ink,.76),col.Ink)
   local def=G.Definitions[data.id];title.Text=def.title;hint.Text=def.hint;category.Text=C.ById[data.id].name:upper()..'  /  '..U.Stars(data.mastery)
   savedCamera={cf=workspace.CurrentCamera.CFrame}
   local plot=workspace.PrismWorld.Plots:FindFirstChild('Plot'..(player:GetAttribute('PlotId') or 0))
   if plot then
    local item=C.ById[data.id];local point=L.World(plot,Vector3.new(item.x,L.FloorAt(item)+3,item.z))
    if item.kind=='chandelier' then point=L.World(plot,Vector3.new(item.x,30,item.z)) elseif item.kind=='crown' then point+=L.Frame(plot):VectorToWorldSpace(Vector3.new(0,0,8)) end
    workspace.CurrentCamera.CameraType=Enum.CameraType.Scriptable
    cameraTween=Tween:Create(workspace.CurrentCamera,TweenInfo.new(settings.reduceMotion and 0 or .45),{CFrame=CFrame.lookAt(point+Vector3.new(8,6,12),point)});cameraTween:Play()
   end
   local ok,module=pcall(function() return require(player.PlayerScripts:WaitForChild('PlayerModule')) end);if ok then controls=module:GetControls();controls:Disable() end
   render()
  elseif event=='step' and current then
   feedbackSerial+=1;local token=feedbackSerial;feedback.Visible=true
   feedbackText.Text=data.points>=85 and 'Excellent' or data.points>=50 and 'Nicely done' or 'Keep practicing'
   feedbackText.TextColor3=data.points>=50 and col.Teal or col.Gold
   task.delay(.75,function() if token==feedbackSerial then feedback.Visible=false end end)
   local old=current.challenge.rounds[current.index];current.index=data.index;current.startAt=data.startAt;waiting=false
   local r=current.challenge.rounds[current.index]
   if r.kind=='memory' and old.kind=='memory' and r.wave==old.wave then
    status.Text='PHRASE '..r.wave..' / '..r.waves..'  ·  REPEAT '..(r.step-1)..' / '..#r.sequence
    for i,d in ipairs(dots) do d.BackgroundColor3=i<r.step and col.Teal or col.Raised end
    fill.Size=UDim2.fromOffset((current.index-1)/#current.challenge.rounds*418,4)
   else render() end
  elseif event=='result' and current then
   current.result=true;waiting=false;clearStage();back.Visible=true;track.Visible=false
   title.Text=data.score>=85 and 'Beautifully played.' or 'Your craft is growing.';hint.Text='A completed challenge. More experience. A palace worth returning to.'
   status.Text='PERMANENT MASTERY  '..U.Stars(data.best)
   feedback.Visible=false
   local medal=U.Frame(stage,'Medal',20,18,178,202,col.Ink);U.Stroke(medal,col.Gold,.45,2)
   center(stage,'Performance','ROUND PERFORMANCE',20,33,178,20,10,col.Muted)
   local stars=center(stage,'ResultStars',U.Stars(data.stars),20,71,178,58,37,col.Gold)
   center(stage,'Score',tostring(data.score)..' / 100',20,151,178,29,20,col.White)
   local rewardPanel=U.Frame(stage,'RewardPanel',216,18,420,114,col.Teal:Lerp(col.Ink,.84));U.Stroke(rewardPanel,col.Teal,.6)
   center(stage,'RewardLabel','SERVICE REWARD',216,32,420,20,10,col.Teal)
   center(stage,'Reward','+'..C.Money(data.reward),216,66,420,46,37,col.White)
   local nextXP=C.MasteryThresholds[(data.best or 0)+1]
   center(stage,'Experience','+'..data.xp..' MASTERY XP',216,148,420,26,19,col.Gold)
   center(stage,'NextStar',data.totalXP..(nextXP and ' / '..nextXP..' XP TO NEXT STAR' or ' XP  ·  COLLECTION MASTERED'),216,181,420,19,11,col.Muted)
   local xpTrack=U.Frame(stage,'XPTrack',226,210,400,8,col.Raised)
   local ratio=nextXP and math.clamp(data.totalXP/nextXP,0,1) or 1
   local xpFill=U.Frame(xpTrack,'XPFill',0,0,settings.reduceMotion and 400*ratio or 0,8,col.Teal)
   if not settings.reduceMotion then Tween:Create(xpFill,TweenInfo.new(.8,Enum.EasingStyle.Quart),{Size=UDim2.fromOffset(400*ratio,8)}):Play() end
   center(stage,'MasteryBonus',data.masteryBonus>0 and '✦  NEW PERMANENT STAR  + '..C.Money(data.masteryBonus) or 'Your mastery XP and stars stay through every era.',0,250,656,24,13,data.masteryBonus>0 and col.Gold or col.Muted)
   footer.Text='REWARD CREDITED  ·  PROGRESS SAVES AUTOMATICALLY';setPrimary('PLAY AGAIN',false);layer()
   if settings.chime then settings.chime(1.5) end
   local state=current;task.delay(1.1,function() if current==state then setPrimary('PLAY AGAIN',true) end end)
  end
 end)
 local frameTime=0
 Run.RenderStepped:Connect(function(dt)
  if not current or current.result then return end
  local now=workspace:GetServerTimeNow();local r=current.challenge.rounds[current.index];local elapsed=now-current.startAt;local ready=elapsed>=G.ReadyDelay(r)
  footer.Text='FREE SKILL CHALLENGE  ·  '..math.max(0,math.ceil(C.ActivityDuration-(now-current.createdAt)))..'s LEFT  ·  [Q] LEAVE'
  if not waiting then setPrimary(not ready and 'GET READY…' or r.kind=='timing' and 'STOP  [SPACE]' or r.kind=='memory' and 'REPEAT  1 / 2 / 3 / 4' or 'CHOOSE  1 / 2 / 3 / 4',r.kind=='timing' and ready) end
  if r.kind=='timing' then
   local pos=G.Position(elapsed,r.period);if cursor then cursor.Position=UDim2.fromOffset(pos*571,-7) end
   if not settings.reduceMotion then
    if ornaments.needle then ornaments.needle.Rotation=pos*360 end
    if ornaments.liquid then local h=35+pos*55;ornaments.liquid.Size=UDim2.fromOffset(70,h);ornaments.liquid.Position=UDim2.fromOffset(7,110-h) end
    for _,jet in ipairs(ornaments.jets or {}) do local h=58+math.sin(now*2+jet.offset)*29;jet.part.Size=UDim2.fromOffset(22,h);jet.part.Position=UDim2.fromOffset(jet.x,145-h) end
   end
  elseif r.kind=='memory' then
   local index=math.floor(elapsed/.72)+1;local lit=elapsed>=0 and index<=#r.sequence and elapsed%.72<.5 and r.sequence[index] or 0
   if lit~=lastLit then for i,b in ipairs(memoryButtons) do b.BackgroundColor3=i==lit and col.White or col.Raised end;lastLit=lit end
   if ready and r.step==1 then status.Text='PHRASE '..r.wave..' / '..r.waves..'  ·  YOUR TURN' end
  elseif r.kind=='rhythm' then
   -- Rhythm has its own four-key falling-note surface.
   if not beatNote then
    clearStage();center(stage,'RhythmHeading','THE STARLIGHT GRAND  /  NOTE '..current.index..' OF 16',0,0,656,24,15,col.Gold)
    for i=1,4 do local lane=U.Frame(stage,'Lane'..i,92+(i-1)*119,34,106,168,col.Ink);U.Stroke(lane,col.Gold,.8);local b=choice(i,tostring(i),92+(i-1)*119,222,106,51);b.BackgroundColor3=i==r.lane and col.Gold or col.White end
    U.Frame(stage,'HitLine',85,181,483,4,col.Gold)
    beatNote=U.Frame(stage,'Note',121+(r.lane-1)*119,36,48,22,col.Teal);layer()
   end
   beatNote.Position=UDim2.fromOffset(121+(r.lane-1)*119,36+math.clamp(elapsed/r.beat,0,1.35)*135)
   status.Text='PRESS '..r.lane..' AT THE GOLD LINE'
   if elapsed>r.beat+.8 and not waiting then onAnswer(r.lane) end
  end
 end)
 return {Close=hide,IsOpen=function() return shade.Visible end}
end
return M
