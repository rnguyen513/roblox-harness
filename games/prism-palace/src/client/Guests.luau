-- Local, articulated guests. Route distance drives the gait so feet move with travel.
local Run=game:GetService('RunService')
local RS=game:GetService('ReplicatedStorage')
local A=require(RS.Prism.Architecture)
local L=require(RS.Prism.Layout)
local C=require(RS.Prism.Config)
local M={}
local figureScale=1.14
function M.Start(settings,previewWorld)
 local world=previewWorld or workspace:WaitForChild('PrismWorld')
 local folder=Instance.new('Folder');folder.Name=previewWorld and 'PrismTourGuests' or 'PrismGuests';folder.Parent=workspace
 local guests={};local reserved={};local rng=Random.new(414);local serial=0
 local function create(plot,staff,station)
  serial+=1;local id=serial
  local model=Instance.new('Model');model.Name=staff and 'Concierge' or 'Guest '..id;model:SetAttribute('Staff',staff==true);model:SetAttribute('Animated',true);model:SetAttribute('PlotId',plot:GetAttribute('PlotId'));model.Parent=folder
  model:SetAttribute('Dealer',station~=nil);if station then model.Name='Dealer · '..C.ById[station.Name].name;model:SetAttribute('StationId',station.Name) end
  local suit=staff and Color3.fromRGB(27,64,64) or ({Color3.fromRGB(49,68,97),Color3.fromRGB(104,44,93),Color3.fromRGB(36,89,82),Color3.fromRGB(175,151,119),Color3.fromRGB(66,48,87)})[id%5+1]
  local skin=({Color3.fromRGB(214,165,127),Color3.fromRGB(142,98,77),Color3.fromRGB(239,202,166),Color3.fromRGB(104,72,58)})[id%4+1]
  local parts={}
  local function part(name,size,color,mat)
   local p=A.Part(model,name,size*figureScale,CFrame.new(),color,mat);p.CanCollide=false;p.CanQuery=false;p.CastShadow=false;parts[name]=p;return p
  end
  part('Torso',Vector3.new(1.55,1.7,.78),suit,Enum.Material.Fabric)
  part('Shirt',Vector3.new(.44,1.3,.06),C.Colors.Cream)
  part('Tie',Vector3.new(.14,.75,.08),C.Colors.Gold)
  part('LeftLapel',Vector3.new(.24,.78,.08),suit:Lerp(C.Colors.Cream,.22))
  part('RightLapel',Vector3.new(.24,.78,.08),suit:Lerp(C.Colors.Cream,.22))
  part('PocketSquare',Vector3.new(.24,.13,.07),id%2==0 and C.Colors.Pink or C.Colors.Gold)
  part('Head',Vector3.new(.86,.9,.83),skin).Shape=Enum.PartType.Ball
  part('Hair',Vector3.new(.9,.43,.86),Color3.fromRGB(44,32,31)).Shape=Enum.PartType.Ball
  for _,side in ipairs({'Left','Right'}) do
   part(side..'Arm',Vector3.new(.44,1.25,.5),suit,Enum.Material.Fabric)
   part(side..'Hand',Vector3.new(.39,.4,.42),skin)
   part(side..'Cuff',Vector3.new(.46,.16,.52),C.Colors.Cream)
   part(side..'Thigh',Vector3.new(.52,.88,.57),Color3.fromRGB(27,29,38),Enum.Material.Fabric)
   part(side..'Shin',Vector3.new(.5,.88,.53),Color3.fromRGB(27,29,38),Enum.Material.Fabric)
   part(side..'Shoe',Vector3.new(.55,.26,.84),Color3.fromRGB(20,23,31))
  end
  for _,side in ipairs({-1,1}) do part(side<0 and 'LeftEye' or 'RightEye',Vector3.new(.055,.06,.03),Color3.fromRGB(33,27,26)) end
  part('Mouth',Vector3.new(.18,.035,.025),Color3.fromRGB(100,57,49));part('Nose',Vector3.new(.10,.12,.10),skin)
  local origin=plot:GetAttribute('Origin')
  local pos=L.World(plot,(staff and L.Concierge+Vector3.new(0,1.15,-3) or Vector3.new((id%3-1)*2,1.15,47)))
  if previewWorld and not staff then pos=L.World(plot,Vector3.new((id%3-1)*7,1.1,32-id%3*4)) end
  if station then local item=C.ById[station.Name];pos=L.World(plot,Vector3.new(item.x+(item.kind=='roulette' and 2 or 0),L.FloorAt(item),item.z-4.7)) end
  local g={station=station,model=model,parts=parts,plot=plot,pos=pos,heading=(staff and math.pi or 0)+(plot:GetAttribute("Yaw") or 0),phase=id,staff=staff,waitUntil=os.clock()+rng:NextNumber(1,5),path={},index=1,speed=rng:NextNumber(3.1,4.3)}
  model:SetAttribute('State',staff and 'Welcoming' or 'Arriving');table.insert(guests,g);return g
 end
 local function target(g)
  local ids={}
  for _,m in ipairs(g.plot.Built:GetChildren()) do if C.ById[m.Name] then table.insert(ids,m.Name) end end
  local dest;if g.targetSeat and reserved[g.targetSeat]==g then reserved[g.targetSeat]=nil end;g.targetSeat=nil;g.seated=false
  if #ids>0 and rng:NextNumber()>.18 then local item=C.ById[ids[rng:NextInteger(1,#ids)]];dest=L.Interaction(item)-Vector3.new(0,1.6,0);g.activity=item.name;local built=g.plot.Built:FindFirstChild(item.id);g.targetSeat=built and built:FindFirstChild('ActivitySeat');if g.targetSeat and (g.targetSeat.Occupant or reserved[g.targetSeat]) then g.targetSeat=nil end;if g.targetSeat then reserved[g.targetSeat]=g end
  else dest=Vector3.new(0,1.2,38);g.activity='Guest services' end
  local origin=g.plot:GetAttribute('Origin');g.path=L.Route(L.Local(g.plot,g.pos),dest);if g.targetSeat then table.insert(g.path,L.Local(g.plot,g.targetSeat.Position)-Vector3.new(0,1.7*figureScale,0)) end;g.index=1;g.model:SetAttribute('Destination',g.activity)
 end
 local function pose(g,walking,dt)
  local function offset(x,y,z) return CFrame.new(x*figureScale,y*figureScale,z*figureScale) end
  local p=g.parts;local t=os.clock();local phase=g.phase
  local bob=walking and math.cos(phase*2)*.055 or math.sin(t*1.7+phase)*.025
  local root=CFrame.new(g.pos)*CFrame.Angles(0,g.heading,0)
  local torso=root*offset(0,2.55+bob,0)*CFrame.Angles(0,0,walking and math.sin(phase)*.025 or 0)
  p.Torso.CFrame=torso;p.Shirt.CFrame=torso*offset(0,.06,-.415);p.Tie.CFrame=torso*offset(0,.19,-.46)
  p.LeftLapel.CFrame=torso*offset(-.31,.28,-.43)*CFrame.Angles(0,0,-.2);p.RightLapel.CFrame=torso*offset(.31,.28,-.43)*CFrame.Angles(0,0,.2);p.PocketSquare.CFrame=torso*offset(.5,.25,-.435)
  local head=root*offset(0,3.93+bob,0)*CFrame.Angles(0,walking and 0 or math.sin(t*.55+phase)*.18,0)
  p.Head.CFrame=head;p.Hair.CFrame=head*offset(0,.35,.04)
  p.LeftEye.CFrame=head*offset(-.17,.05,-.414);p.RightEye.CFrame=head*offset(.17,.05,-.414);p.Mouth.CFrame=head*offset(0,-.16,-.407);p.Nose.CFrame=head*offset(0,-.035,-.438)
  for i,side in ipairs({'Left','Right'}) do
   local sign=i==1 and -1 or 1;local wave=math.sin(phase+(i-1)*math.pi)
   local hip=root*offset(sign*.4,1.78,0)*CFrame.Angles(g.seated and math.pi/2 or walking and wave*.5 or 0,0,0)
   p[side..'Thigh'].CFrame=hip*offset(0,-.41,0)
   local knee=hip*offset(0,-.82,0)*CFrame.Angles(g.seated and -math.pi/2 or walking and math.max(0,-wave)*.55 or .02,0,0)
   p[side..'Shin'].CFrame=knee*offset(0,-.41,0);p[side..'Shoe'].CFrame=knee*offset(0,-.8,-.13)
   local dealing=g.station and not settings.reduceMotion
   local shoulder=root*offset(sign*.99,3.1+bob,0)*CFrame.Angles(dealing and (-.9+math.sin(t*1.6+i)*.3) or g.seated and .65 or walking and -wave*.42 or -.08,dealing and math.sin(t*.8+i)*.16 or 0,g.staff and not g.station and i==2 and -.3-math.sin(t*2)*.14 or sign*.04)
   p[side..'Arm'].CFrame=shoulder*offset(0,-.6,0);p[side..'Hand'].CFrame=shoulder*offset(0,-1.31,0);p[side..'Cuff'].CFrame=shoulder*offset(0,-1.14,0)
  end
  g.model:SetAttribute('GaitPhase',math.floor(phase*100)/100)
 end
 local function reconcile()
  for i=#guests,1,-1 do local g=guests[i];if not g.plot.Parent or (g.station and not g.station.Parent) or (g.plot:GetAttribute('OwnerId')==0 or not g.plot:GetAttribute('FoundationBuilt')) then if g.targetSeat then reserved[g.targetSeat]=nil end;g.model:Destroy();table.remove(guests,i) end end
  for _,plot in ipairs(world.Plots:GetChildren()) do
   local desired=plot:GetAttribute('OwnerId')~=0 and plot:GetAttribute('FoundationBuilt') and math.min(C.MaxGuests,plot:GetAttribute('GuestsWelcomed') or 0) or 0
   local current,staff=0,false
   for _,g in ipairs(guests) do if g.plot==plot then if g.staff then if not g.station then staff=true end else current+=1 end end end
   if current>desired then
    for i=#guests,1,-1 do local g=guests[i];if current>desired and g.plot==plot and not g.staff then if g.targetSeat and reserved[g.targetSeat]==g then reserved[g.targetSeat]=nil end;g.model:Destroy();table.remove(guests,i);current-=1 end end
   end
   if not staff and plot:GetAttribute('FoundationBuilt') and plot:GetAttribute('OwnerId')~=0 then create(plot,true) end
   if plot:GetAttribute('OwnerId')~=0 then for _,station in ipairs(plot.Built:GetChildren()) do
    local item=C.ById[station.Name]
    if item and (item.kind=='cards' or item.kind=='craps' or item.kind=='roulette') then
     local found=false;for _,g in ipairs(guests) do if g.station==station then found=true;break end end
     if not found then local g=create(plot,true,station);g.model:SetAttribute('State','Dealing');pose(g,false,0) end
    end
   end end
   while current<desired do local g=create(plot,false);pose(g,false,0);current+=1 end
  end
 end
 for _,plot in ipairs(world.Plots:GetChildren()) do
  for _,key in ipairs({'GuestsWelcomed','FoundationBuilt','OwnerId'}) do plot:GetAttributeChangedSignal(key):Connect(reconcile) end
 end
 task.spawn(function() while world.Parent do reconcile();task.wait(3) end end)
 local elapsed=0
 local connection
 connection=Run.RenderStepped:Connect(function(dt)
  if not world.Parent then connection:Disconnect();folder:Destroy();return end
  elapsed+=dt;if elapsed<1/24 then return end;dt=math.min(elapsed,.15);elapsed=0
  local camera=workspace.CurrentCamera
  for _,g in ipairs(guests) do
   if (g.pos-camera.CFrame.Position).Magnitude<230 then
    local walking=false
    if g.targetSeat and not g.targetSeat.Parent then reserved[g.targetSeat]=nil;g.seated=false;g.targetSeat=nil;g.waitUntil=0;g.path={} end
    if g.seated and g.targetSeat and g.targetSeat.Occupant then g.seated=false;g.waitUntil=0;g.path={} end
    if not g.staff and not settings.reduceMotion and os.clock()>g.waitUntil then
     if #g.path==0 then target(g) end
     local point=g.path[g.index]
     if point then
      point=L.World(g.plot,point);local delta=point-g.pos;local distance=delta.Magnitude
      if distance<.35 then g.index+=1
      else
       local step=math.min(g.speed*dt,distance);g.pos+=delta.Unit*step;local angle=math.atan2(-delta.X,-delta.Z);local turn=math.atan2(math.sin(angle-g.heading),math.cos(angle-g.heading));g.heading+=turn*math.min(1,dt*7);g.phase+=step*2.6;walking=true
      end
     else g.path={};g.waitUntil=os.clock()+rng:NextNumber(7,16);g.seated=g.targetSeat and g.targetSeat.Parent and not g.targetSeat.Occupant or false;if g.seated then local look=g.targetSeat.CFrame.LookVector;g.heading=math.atan2(-look.X,-look.Z) end;g.model:SetAttribute('State',(g.seated and 'Seated at ' or 'Enjoying ')..(g.activity or 'the palace')) end
    end
    if walking then g.model:SetAttribute('State','Walking') end
    pose(g,walking,dt)
   end
  end
 end)
 return {Guests=guests}
end
return M
