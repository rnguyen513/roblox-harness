local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local C=require(RS.Prism.Config)
local A=require(RS.Prism.Architecture)
local G=require(RS.Prism.Activities)
local Layout=require(RS.Prism.Layout)
local Goals=require(RS.Prism.Goals)
local D=require(RS.Prism.Development)
local Construction=require(RS.Prism.Construction)
local ProfileStore=require(script.ProfileStore)
local Telemetry=require(script.Telemetry)
local world=require(RS.Prism.World).Build()
require(script.Doors).Start(world)
local remotes=Instance.new("Folder");remotes.Name="Remotes";remotes.Parent=RS.Prism
local function remote(name) local r=Instance.new("RemoteEvent");r.Name=name;r.Parent=remotes;return r end
local action,notice,activity=remote("Action"),remote("Notice"),remote("Activity")
local profiles={};local closing=false;local loadingCount=0
-- Explicit Studio-only cloud test mode uses a separate disposable namespace.
local cloudQA=RunService:IsStudio() and workspace:GetAttribute("PrismCloudQA")==true
local function profileKey(p) return (cloudQA and tostring(workspace:GetAttribute("PrismCloudQAKey")) or "player").."_"..p.UserId end
local persistence=(not RunService:IsStudio() or cloudQA) and ProfileStore.new(
 game:GetService("DataStoreService"):GetDataStore(cloudQA and "PrismPalace_QA_v2" or "PrismPalace_v1"),
 game.JobId~="" and game.JobId or Http:GenerateGUID(false),
 cloudQA and function() return os.time()+(workspace:GetAttribute("PrismCloudQAOffset") or 0) end or nil
) or nil
local function tell(p,msg,good,kind,data) if p.Parent then notice:FireClient(p,msg,good==true,kind,data) end end
local function rate(d) return C.Income(d.count,d.prestige) end
local function starCount(d) local sum=0;for _,n in pairs(d.mastery) do sum+=n end;return sum end
local function publish(p)
 local d=profiles[p];if not d then return end
 for key,value in pairs({Cash=d.cash,BuiltCount=d.count,Income=rate(d),Prestige=d.prestige,PlotId=d.plot and d.plot:GetAttribute("PlotId") or 0,Combo=d.combo or 0,GuestsHosted=d.hosted,RoundsPlayed=d.rounds,MasteryStars=starCount(d),Theme=d.theme}) do p:SetAttribute(key,value) end
 p:SetAttribute("Structures",Http:JSONEncode(d.structures));p:SetAttribute("Decorations",Http:JSONEncode(d.decorations));p:SetAttribute("Secrets",Http:JSONEncode(d.secrets))
 p:SetAttribute("HostReward",math.floor(35+rate(d)*1.8))
 p:SetAttribute("TutorialSeen",d.tutorialSeen==true)
 p:SetAttribute("HostReadyAt",d.hostReadyAt or 0)
 p:SetAttribute("MasteryXP",Http:JSONEncode(d.masteryXP))
 if d.plot then
  d.plot:SetAttribute("GuestsWelcomed",d.hosted)
  local b=d.plot.Architecture:FindFirstChild("VaultBalance");if b then b.Sign.Text.Text="THE VAULT\n"..C.Money(d.cash).."\n"..(p:GetAttribute("SaveStatus") or "") end
  if d.vaultCount~=d.count then
   d.vaultCount=d.count;local ingots={}
   for _,part in ipairs(d.plot.Architecture:GetChildren()) do if part.Name=="Bullion ingot" then table.insert(ingots,part) end end
   local visible=d.structures.office and math.min(#ingots,3+math.floor(#ingots*d.count/#C.Items)) or 0
   for i,part in ipairs(ingots) do part.Transparency=i<=visible and 0 or 1;part.CanCollide=i<=visible end
   d.plot:SetAttribute("VaultIngots",visible)
  end
 end
 p:SetAttribute("Mastery",Http:JSONEncode(d.mastery));p:SetAttribute("Goals",Http:JSONEncode(d.goals))
 local stats=p:FindFirstChild("leaderstats");if stats then stats.Cash.Value=math.floor(d.cash);stats.Stars.Value=starCount(d);stats.Era.Value=d.prestige+1 end
end
local function goals(p)
 local d=profiles[p];if not d then return end
 for _,goal in ipairs(Goals) do
  local progress=goal.field=="stars" and starCount(d) or d[goal.field]
  if progress>=goal.target and not d.goals[goal.id] then
   d.goals[goal.id]=true;d.cash=math.min(C.MaxCash,d.cash+goal.reward)
   tell(p,goal.title.."  +"..C.Money(goal.reward),true,"goal",goal.id)
  end
 end
end
local function home(p)
 local d=profiles[p];if not d or not d.plot then return end
 d.activity=nil;p:SetAttribute("ActivityId",nil);activity:FireClient(p,"close")
 if p.Character then p.Character:PivotTo(Layout.Frame(d.plot)*CFrame.new(d.structures.office and Layout.Office+Vector3.new(4,4.5,-4) or Vector3.new(0,4.5,62))) end
end
local function nearPoint(p,point,distance)
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
 return root and hum and hum.Health>0 and (root.Position-point).Magnitude<=(distance or 10)
end
local function canAct(p,d)
 return d and not d.leaving and not closing and (not persistence or persistence:Healthy(profileKey(p)))
end
local function refreshConstruction(d)
 if not d.plot then return end
 d.vaultCount=nil
 for _,def in ipairs(D.Decorations) do if d.decorations[def.id] then Construction.Furnish(d.plot,def,d.prestige) end end
 Construction.Apply(d.plot,d.structures,d.decorations,d.prestige,d.count)
end
local function updateBlueprints(d)
 if not d.plot then return end
 for _,model in ipairs(d.plot.Blueprints:GetChildren()) do
  local n=model:GetAttribute("ItemIndex");local visible=n==d.count+1 and d.structures[D.Required(C.Items[n])]==true
  model:SetAttribute("Available",visible)
  for _,o in ipairs(model:GetDescendants()) do
   if o:IsA("BasePart") then o.Transparency=visible and 0 or 1;o.CanCollide=false;o.CanQuery=false
   elseif o:IsA("SurfaceGui") then o.Enabled=visible
   elseif o:IsA("ProximityPrompt") then o.Enabled=visible end
  end
 end
end
local function sign(plot,msg)
 for _,gui in ipairs(plot.OwnerSign:GetChildren()) do if gui:IsA("SurfaceGui") then gui.Text.Text=msg end end
end
local function showMastery(model,stars)
 model:SetAttribute("MasteryStars",stars)
 local plaque=model:FindFirstChild("MasteryPlaque")
 if plaque then plaque.Sign.Text.Text=""..string.rep("★",stars)..string.rep("☆",3-stars) end
end
local function leaveSeat(p,d)
 local seat=d.seat;d.seat=nil
 if seat then seat.Disabled=true end
 local humanoid=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if humanoid and humanoid.Sit then humanoid.Sit=false;humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
end
local startActivity
local function build(p,d,item)
 local model=A.BuildItem(d.plot,item,d.prestige,d.theme)
 showMastery(model,d.mastery[item.id] or 0)
 local prompt=model:FindFirstChild("PlayPrompt",true)
 if prompt then prompt.Triggered:Connect(function(who) if who==p then startActivity(p,item.id) else tell(who,"This attraction belongs to another palace.") end end) end
end
local function claim(p,requested)
 local d=profiles[p];if not canAct(p,d) or d.plot then return end
 local chosen
 for _,plot in ipairs(world.Plots:GetChildren()) do if plot:GetAttribute("OwnerId")==0 and (not requested or requested=="restore" or requested==plot) and (requested=="restore" or nearPoint(p,plot.ClaimPad.Position,12)) then chosen=plot;break end end
 if not chosen then tell(p,"Walk to a vacant palace entrance to claim it. If all four are occupied, your saved progress stays safe.");return end
 chosen:SetAttribute("OwnerId",p.UserId);chosen:SetAttribute("Occupied",true);chosen:SetAttribute("Era",d.prestige+1);d.plot=chosen;d.vaultCount=nil;chosen.ClaimPad.ClaimPrompt.Enabled=false
 sign(chosen,p.DisplayName:upper().."  /  "..C.LuxuryNames[C.Luxury(d.prestige)])
 for i=1,d.count do build(p,d,C.Items[i]) end
 refreshConstruction(d);A.ApplyPlotStyle(chosen,d.theme)
 updateBlueprints(d);publish(p);home(p);Telemetry.Onboarding(p,2,"Claimed plot")
 tell(p,d.count>0 and "Welcome back. Your palace has been restored." or "Your empty plot is ready. Build the free foundations, then welcome your first guests.",true)
end
local function host(p)
 local d=profiles[p];if not canAct(p,d) or not d.plot then tell(p,"Claim a palace to begin.");return end
 if not d.structures.foundation or not nearPoint(p,d.plot.HostDesk.Position,10) then tell(p,"Visit guest services in your entrance pavilion.");return end
 if d.activity then return end
 local now=workspace:GetServerTimeNow();if now<(d.hostReadyAt or 0) then return end
 d.hostReadyAt=now+C.HostCooldown;d.lastHost=os.clock();d.combo=0
 local earned=math.floor(35+rate(d)*1.8);d.cash=math.min(C.MaxCash,d.cash+earned);d.hosted+=1
 if d.hosted==1 then Telemetry.Onboarding(p,3,"Welcomed first guest") end
 goals(p);publish(p);tell(p,"+"..C.Money(earned).." · "..math.min(d.hosted,C.MaxGuests).."/"..C.MaxGuests.." guests",true,"host")
end
local function save(p,release)
 local d=profiles[p];if not d or not persistence then return true end
 if release and cloudQA then task.wait(math.clamp(tonumber(workspace:GetAttribute("PrismQAReleaseDelay")) or 0,0,10)) end
 p:SetAttribute("SaveStatus","Saving")
 local ok,reason=persistence:Save(profileKey(p),d,release)
 if p.Parent then p:SetAttribute("SaveStatus",ok and "Saved" or "Retrying") end
 if not ok and reason~="released" then warn("[Prism] Profile save "..reason.." for "..p.UserId) end
 return ok
end
local function checkpoint(p)
 local d=profiles[p];if not d or d.checkpointPending or not persistence then return end
 d.checkpointPending=true
 task.delay(8,function() if profiles[p]==d then d.checkpointPending=false;save(p,false) end end)
end
local function buy(p,id)
 local d=profiles[p];local item=type(id)=="string" and C.ById[id]
 if not canAct(p,d) or not d.plot or not item then return end
 if d.activity then tell(p,"Finish or leave the activity before building.");return end
 local plan=d.plot.Blueprints:FindFirstChild(id)
 if not plan or not nearPoint(p,plan.Anchor.Position,11) then tell(p,"Walk to the installation marker for "..item.name..".");return end
 if not d.structures[D.Required(item)] then tell(p,"Build "..D.ById[D.Required(item)].name.." first. Use Construction to find it.");return end
 if item.index~=d.count+1 then tell(p,"Build the highlighted attraction first.");return end
 if d.cash<item.cost then tell(p,"Save "..C.Money(item.cost-d.cash).." more.");return end
 d.cash-=item.cost;d.count+=1;build(p,d,item)
 if d.count==1 then Telemetry.Onboarding(p,4,"Built first attraction") end
 Telemetry.Event(p,"AttractionBuilt",d.count,item.id)
 local bonus=d.count%5==0 and math.floor(item.cost*.2) or 0;d.cash+=bonus
 refreshConstruction(d);updateBlueprints(d);goals(p);publish(p);checkpoint(p)
 tell(p,item.name.." is open"..(bonus>0 and "  •  +"..C.Money(bonus).." milestone" or ""),true,"build",item.id)
end
local function develop(p,id)
 local d=profiles[p];local def=type(id)=='string' and D.ById[id]
 if not canAct(p,d) or not d.plot or not def or d.activity then return end
 local owned=def.kind and d.decorations or d.structures
 if owned[id] then return end
 local site=d.plot.DevelopmentSites:FindFirstChild(id)
 if not site or not nearPoint(p,site.Anchor.Position,11) then tell(p,'Visit the construction medallion to build.');return end
 if def.requires and not d.structures[def.requires] then tell(p,'Build '..D.ById[def.requires].name..' first.');return end
 if d.count<(def.count or 0) then tell(p,'Open '..def.count..' attractions to unlock this project.');return end
 if d.cash<def.cost then tell(p,'Save '..C.Money(def.cost-d.cash)..' more.');return end
 d.cash-=def.cost;owned[id]=true
 refreshConstruction(d);updateBlueprints(d);publish(p);checkpoint(p)
 tell(p,def.name..' completed!',true,'construction',id)
end
local function lift(p,d,destination)
 if not canAct(p,d) or not d.plot or not d.structures.elevator or d.activity or type(destination)~='number' or destination%1~=0 or destination<1 or destination>4 then return end
 if os.clock()-(d.lastLift or 0)<2 then return end
 local nearby=false
 for _,o in ipairs(d.plot.Architecture:GetChildren()) do if o.Name:match('^LiftButton') and nearPoint(p,o.Position,9) then nearby=true;break end end
 if not nearby then return end
 d.lastLift=os.clock()
 local y=({0,19,43,63})[destination]
 if p.Character then p.Character:PivotTo(Layout.Frame(d.plot)*CFrame.new(Layout.LiftLanding+Vector3.new(0,y+4.5,0))) end
 tell(p,'Floor '..destination..' · doors open',true,'liftArrival',destination)
end
local function stationPoint(d,id)
 local model=d.plot and d.plot.Built:FindFirstChild(id)
 return model and model:FindFirstChild("Interaction",true)
end
local function nearStation(p,d,id)
 local anchor=stationPoint(d,id);local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 return anchor and root and nearPoint(p,anchor.Position,11)
end
startActivity=function(p,id)
 local d=profiles[p];local item=type(id)=="string" and C.ById[id]
 if not canAct(p,d) or not item or not d.plot or item.index>d.count or d.activity then return end
 if not nearStation(p,d,id) then tell(p,"Walk closer to "..item.name.." to play.");return end
 if os.clock()-(d.lastRound or 0)<1 then return end
 local seed=Random.new():NextInteger(1,1000000000)
 local challenge=G.Make(id,seed,d.mastery[id] or 0);local now=workspace:GetServerTimeNow()
 d.activity={id=id,token=Http:GenerateGUID(false),challenge=challenge,index=1,total=0,started=now,startAt=now+.8,lastAnswer=0}
 local s=d.activity
 activity:FireClient(p,"start",{id=id,token=s.token,challenge=G.Public(challenge),startAt=s.startAt,mastery=d.mastery[id] or 0})
 p:SetAttribute("ActivityId",id)
 local model=d.plot.Built:FindFirstChild(id);local seat=model and model:FindFirstChild("ActivitySeat")
 local humanoid=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if seat and humanoid then seat.Disabled=false;d.seat=seat;seat:Sit(humanoid) end
end
local function finishActivity(p,d,s)
 local denominator=G.Length(s.challenge)
 local score=math.floor(s.total/denominator+.5);local stars=G.Stars(score)
 Telemetry.Event(p,"ActivityScore",score,s.id)
 Telemetry.Event(p,"ActivityDuration",workspace:GetServerTimeNow()-s.started,s.id)
 local old=d.mastery[s.id] or 0
 local xp=math.max(10,score);d.masteryXP[s.id]=math.min(1e9,(d.masteryXP[s.id] or 0)+xp)
 local earnedStars=0;for i,threshold in ipairs(C.MasteryThresholds) do if d.masteryXP[s.id]>=threshold then earnedStars=i end end
 d.mastery[s.id]=math.max(old,earnedStars);d.rounds+=1
 local model=d.plot and d.plot.Built:FindFirstChild(s.id);if model then showMastery(model,d.mastery[s.id]) end
 local reward=math.floor((50+rate(d)*15)*(0.5+score/100))
 local masteryBonus=math.max(0,d.mastery[s.id]-old)*math.floor(75+rate(d)*8)
 d.cash=math.min(C.MaxCash,d.cash+reward+masteryBonus);leaveSeat(p,d);d.activity=nil;d.lastRound=os.clock();p:SetAttribute("ActivityId",nil)
 goals(p);publish(p);checkpoint(p)
 activity:FireClient(p,"result",{id=s.id,score=score,stars=stars,reward=reward,masteryBonus=masteryBonus,best=d.mastery[s.id],xp=xp,totalXP=d.masteryXP[s.id]})
end
local function answer(p,arg)
 local d=profiles[p];local s=d and d.activity
 if not s or type(arg)~="table" or arg.token~=s.token or arg.index~=s.index then return end
 local now=workspace:GetServerTimeNow()
 if now-s.started>C.ActivityDuration or not nearStation(p,d,s.id) then leaveSeat(p,d);d.activity=nil;p:SetAttribute("ActivityId",nil);activity:FireClient(p,"close");return end
 if now-s.lastAnswer<.2 then return end
 local round=s.challenge.rounds[s.index];if not round then return end
 local kind=round.kind
 if now<s.startAt+G.ReadyDelay(round) then return end
 if kind~="timing" and (type(arg.choice)~="number" or arg.choice%1~=0 or arg.choice<1 or arg.choice>#round.options) then return end
 local at=now
 if kind=="timing" or kind=="rhythm" then
  if type(arg.at)~="number" or arg.at~=arg.at or arg.at<now-.4 or arg.at>now+.1 or arg.at<s.startAt+G.ReadyDelay(round) then return end
  at=arg.at
 end
 local points=G.Score(round,arg.choice,at,s.startAt)

 s.total+=points;s.index+=1;s.lastAnswer=now
 local length=G.Length(s.challenge)
 if s.index>length then finishActivity(p,d,s)
 else
  s.startAt=G.NextStart(s.challenge,s.index,now,s.startAt)
  activity:FireClient(p,"step",{index=s.index,startAt=s.startAt,points=points})
 end
end
local function cleanup(p)
 local d=profiles[p];if not d or d.leaving then return end
 d.leaving=true;leaveSeat(p,d)
 save(p,true)
 if d.plot then local plot=d.plot;plot.Built:ClearAllChildren();plot.Decorations:ClearAllChildren();plot:SetAttribute("OwnerId",0);Construction.Apply(plot,{},{},0,0);plot:SetAttribute("Occupied",false);plot:SetAttribute("Era",nil);plot.ClaimPad.ClaimPrompt.Enabled=true;for _,plan in ipairs(plot.Blueprints:GetChildren()) do plan:SetAttribute("Available",false);for _,o in ipairs(plan:GetDescendants()) do if o:IsA("ProximityPrompt") or o:IsA("SurfaceGui") then o.Enabled=false elseif o:IsA("BasePart") then o.Transparency=1 end end end;sign(plot,"PLOT 0"..plot:GetAttribute("PlotId").."  /  AVAILABLE") end
 profiles[p]=nil
end
local function addPlayer(p)
 if closing then p:Kick("This server is closing. Please rejoin.");return end
 loadingCount+=1
 p:SetAttribute("ProfileReady",false);p:SetAttribute("SaveStatus",persistence and "Loading" or "Studio preview")
 local d,reason,receipt
 if persistence then
  for attempt=1,4 do
   d,reason,receipt=persistence:Load(profileKey(p))
   if d or reason~="locked" then break end
   task.wait(3)
  end
  if not d then loadingCount-=1;p:Kick(reason=="locked" and "Your previous session is still saving. Please rejoin in a moment." or "Your saved palace could not be loaded. Please rejoin; your progress has not been overwritten.");return end
 else d=ProfileStore.Normalize(nil);receipt={amount=0,seconds=0,rate=0} end
 loadingCount-=1;profiles[p]=d;d.combo=0;d.lastAction=0;d.nextSave=os.clock()+45+math.random()*10
 if not p.Parent or closing then cleanup(p);return end
 local stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=p
 for _,name in ipairs({"Cash","Stars","Era"}) do local v=Instance.new("IntValue");v.Name=name;v.Parent=stats end
 p:SetAttribute("SessionOnly",RunService:IsStudio());p:SetAttribute("OfflineCash",receipt.amount);p:SetAttribute("OfflineSeconds",receipt.seconds);p:SetAttribute("OfflineRate",receipt.rate)
 p:SetAttribute("ProfileReady",true);p:SetAttribute("SaveStatus",persistence and "Saved" or "Studio preview");publish(p)
 Telemetry.Onboarding(p,1,"Profile ready")
 local function character(char)
  local hum=char:WaitForChild("Humanoid");hum.WalkSpeed=18
  hum.Died:Connect(function() d.activity=nil;p:SetAttribute("ActivityId",nil);activity:FireClient(p,"close") end)
  task.wait(.3);if d.plot then home(p) elseif d.count>0 or d.prestige>0 or next(d.structures)~=nil then claim(p,"restore") end
 end
 p.CharacterAdded:Connect(character);if p.Character then task.spawn(character,p.Character) end
end
Players.PlayerAdded:Connect(addPlayer);for _,p in ipairs(Players:GetPlayers()) do task.spawn(addPlayer,p) end
Players.PlayerRemoving:Connect(cleanup)
action.OnServerEvent:Connect(function(p,verb,arg)
 local d=profiles[p];if not d or d.leaving or closing or type(verb)~="string" then return end
 if persistence and not persistence:Healthy(profileKey(p)) then return end
 local now=os.clock();if now-(d.lastAction or 0)<.12 then return end;d.lastAction=now
 if verb=="tutorialSeen" then if not d.tutorialSeen then d.tutorialSeen=true;publish(p);checkpoint(p) end
 elseif verb=="claim" then claim(p)
 elseif verb=="host" then host(p)
 elseif verb=="buy" then buy(p,arg)
 elseif verb=="develop" then develop(p,arg)
 elseif verb=="lift" then lift(p,d,arg)
 elseif verb=="home" or verb=="visit" or verb=="visitPlay" then
  tell(p,"Explore on foot. Use your directory to mark a destination.")
 elseif verb=="theme" and type(arg)=="number" and arg%1==0 and arg>=1 and arg<=#C.StyleNames then
  d.theme=arg;if d.plot then A.ApplyPlotStyle(d.plot,arg) end;publish(p);checkpoint(p);tell(p,C.StyleNames[arg].." house color selected.",true)
 elseif verb=="play" then startActivity(p,arg)
 elseif verb=="answer" then answer(p,arg)
 elseif verb=="cancel" then leaveSeat(p,d);d.activity=nil;p:SetAttribute("ActivityId",nil);activity:FireClient(p,"close")
 elseif verb=="prestige" and d.count==#C.Items and starCount(d)>=20 and d.rounds>=25 and d.plot and d.structures.office and nearPoint(p,d.plot.Architecture.OfficeTerminal.Position,11) and not d.activity and d.prestige<1000000 then
  d.prestige+=1;Telemetry.Event(p,"PrestigeCompleted",d.prestige);d.cash=C.StartCash;d.count=0;d.combo=0;d.structures={};d.plot.Built:ClearAllChildren();d.plot.Decorations:ClearAllChildren();d.plot:SetAttribute("Era",d.prestige+1)
  sign(d.plot,p.DisplayName:upper().."  /  "..C.LuxuryNames[C.Luxury(d.prestige)])
  refreshConstruction(d);updateBlueprints(d);goals(p);publish(p);checkpoint(p);tell(p,C.LuxuryNames[C.Luxury(d.prestige)].." era unlocked. Your mastery stays with you.",true,"prestige")
 end
end)
for _,plot in ipairs(world.Plots:GetChildren()) do
 plot.ClaimPad.ClaimPrompt.Triggered:Connect(function(p)
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if root and (root.Position-plot.ClaimPad.Position).Magnitude<20 then claim(p,plot) end
 end)
 for _,site in ipairs(plot.DevelopmentSites:GetChildren()) do
  site.Anchor.DevelopPrompt.Triggered:Connect(function(p) local d=profiles[p];if d and d.plot==plot then develop(p,site.Name) end end)
 end
 for _,o in ipairs(plot.Architecture:GetDescendants()) do
  if o:IsA('ProximityPrompt') and o.Name=='LiftPrompt' then o.Triggered:Connect(function(p)
   local d=profiles[p];if canAct(p,d) and d.plot==plot and d.structures.elevator and nearPoint(p,o.Parent.Position,10) then tell(p,'Choose your floor',true,'lift') end
  end) end
 end
 plot.HostDesk.HostPrompt.Triggered:Connect(function(p) local d=profiles[p];if d and d.plot==plot then host(p) end end)
 for _,plan in ipairs(plot.Blueprints:GetChildren()) do
  plan.Anchor.BuildPrompt.Triggered:Connect(function(p) local d=profiles[p];if d and d.plot==plot then buy(p,plan.Name) end end)
 end
 plot.Architecture.VaultBalance.VaultPrompt.Triggered:Connect(function(p)
  local d=profiles[p];if canAct(p,d) and d.plot==plot and d.structures.office and nearPoint(p,plot.Architecture.VaultBalance.Position,11) then tell(p,"Reserves: "..C.Money(d.cash).." · "..C.Money(rate(d)).."/s online · "..C.Money(rate(d)*C.OfflineMultiplier(d.prestige)*3600).."/hour away",true,"vault") end
 end)
 plot.Architecture.OfficeTerminal.OfficePrompt.Triggered:Connect(function(p)
  local d=profiles[p];if canAct(p,d) and d.plot==plot and d.structures.office and nearPoint(p,plot.Architecture.OfficeTerminal.Position,11) then tell(p,"Palace operations",true,"office") end
 end)
end
for _,o in ipairs(world.DistrictSecrets:GetDescendants()) do
 if o:IsA('ProximityPrompt') then o.Triggered:Connect(function(p)
  local d=profiles[p];if not canAct(p,d) or not nearPoint(p,o.Parent.Position,10) then return end
  local id=o:GetAttribute('SecretId');if d.secrets[id] then tell(p,'You already found '..o:GetAttribute('SecretName')..'.',true);return end
  d.secrets[id]=true;publish(p);checkpoint(p);local count=0;for _ in pairs(d.secrets) do count+=1 end
  tell(p,'Discovery '..count..'/5 · '..o:GetAttribute('SecretName'),true,'secret')
 end) end
end
task.spawn(function()
 while task.wait(1) do
  for p,d in pairs(profiles) do
   if not d.leaving then
    if persistence and not persistence:Healthy(profileKey(p)) then
     p:Kick("Saving is temporarily unavailable. Please rejoin so your palace can be safely restored.")
    else
     if d.plot then d.cash=math.min(C.MaxCash,d.cash+rate(d)) end
     if os.clock()-(d.lastHost or 0)>4 then d.combo=0 end
     if d.activity and workspace:GetServerTimeNow()-d.activity.started>C.ActivityDuration then leaveSeat(p,d);d.activity=nil;p:SetAttribute("ActivityId",nil);activity:FireClient(p,"close") end
     publish(p)
     if os.clock()>=d.nextSave then d.nextSave=os.clock()+45+math.random()*10;task.spawn(save,p,false) end
    end
   end
  end
 end
end)
game:BindToClose(function()
 closing=true
 for p,d in pairs(profiles) do if not d.leaving then task.spawn(cleanup,p) end end
 -- PlayerRemoving may already be saving, and a profile may still be loading.
 -- Both must finish before the shutdown callback returns.
 local deadline=os.clock()+27
 while (next(profiles)~=nil or loadingCount>0) and os.clock()<deadline do task.wait(.1) end
end)
if RunService:IsStudio() then
 local qa=Instance.new("BindableFunction");qa.Name="StudioQA";qa.Parent=script
 qa.OnInvoke=function(command,p,value)
  local d=profiles[p];if not d then return false end
  if command=="fund" then d.cash=value;publish(p);return true
  elseif command=="depart" and cloudQA then task.spawn(cleanup,p);return true
  elseif command=="snapshot" then return {cash=d.cash,count=d.count,income=rate(d),hosted=d.hosted,plot=d.plot and d.plot.Name,prestige=d.prestige,mastery=d.mastery,rounds=d.rounds,goals=d.goals,structures=d.structures,decorations=d.decorations,secrets=d.secrets}
  elseif command=="develop" then develop(p,value);return true
  elseif command=="buy" then buy(p,value);return true
  elseif command=="start" then startActivity(p,value);return d.activity~=nil
  elseif command=="activity" then return d.activity
  elseif command=="restore" then
   local packed=ProfileStore.Normalize(value)
   for k,v in pairs(packed) do d[k]=v end
   if d.plot then d.plot.Built:ClearAllChildren();d.plot.Decorations:ClearAllChildren();for i=1,d.count do build(p,d,C.Items[i]) end;A.ApplyPlotStyle(d.plot,d.theme);d.plot:SetAttribute("Era",d.prestige+1);sign(d.plot,p.DisplayName:upper().."  /  "..C.LuxuryNames[C.Luxury(d.prestige)]) end
   refreshConstruction(d);updateBlueprints(d);publish(p);return true
  end
  return false
 end
end
print("[Prism Palace] "..C.Version.." • authoritative activities • profile leases • prestige-scaled offline income")
