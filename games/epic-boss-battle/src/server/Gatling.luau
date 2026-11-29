-- The server owns the operator, aim limits, firing cadence, heat and hit rewards.
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local G={}
function G.Bind(gameplay,plot)
 gameplay.gatlings=gameplay.gatlings or {}
 gameplay.gatlings[plot]={plot=plot,model=plot.GatlingTurret,heat=0,lockedUntil=0,nextShot=0,lastShot=0}
 plot.GatlingTurret.Controls.ProximityPrompt.Triggered:Connect(function(p) G.Mount(gameplay,p,plot) end)
end
function G.Mount(gameplay,p,plot)
 local s=gameplay.sessions[p];local t=gameplay.gatlings[plot];local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
 if not s or s.plot~=plot or not gameplay:Healthy(s) or not t or t.operator or not root or not h or h.Health<=0 or (root.Position-t.model.Controls.Position).Magnitude>11 then return false end
 t.operator=p;t.root=root;t.humanoid=h;t.anchored=root.Anchored;t.autoRotate=h.AutoRotate;t.triggerUntil=0;t.nextShot=math.max(t.nextShot,os.clock())
 h:UnequipTools();root.Anchored=true;h.AutoRotate=false;c:PivotTo(W.PlotFrame(plot:GetAttribute("Index"))*CFrame.new(0,35.5,-38))
 local target=gameplay.world.BossAnchor.Position+Vector3.new(0,31*C.BossScale(gameplay.wave),0);t.aim=(target-t.model.GunHead.Pivot.Position).Unit
 t.death=h.Died:Connect(function() G.Leave(gameplay,p) end)
 p:SetAttribute("ManningGatling",plot:GetAttribute("Index"));t.model:SetAttribute("Operator",p.UserId);return true
end
function G.Leave(gameplay,p)
 local s=gameplay.sessions[p];local t=s and gameplay.gatlings[s.plot]
 if not t or t.operator~=p then return false end
 if t.death then t.death:Disconnect();t.death=nil end
 if t.root and t.root.Parent then t.root.Anchored=t.anchored end
 if t.humanoid and t.humanoid.Parent then t.humanoid.AutoRotate=t.autoRotate end
 if p.Character and t.humanoid and t.humanoid.Health>0 then p.Character:PivotTo(W.PlotFrame(s.plot:GetAttribute("Index"))*CFrame.new(8,35,-40)) end
 t.operator=nil;t.triggerUntil=0;t.model:SetAttribute("Operator",nil);t.model:SetAttribute("Firing",false);p:SetAttribute("ManningGatling",nil);return true
end
function G.Input(gameplay,p,arg)
 local s=gameplay.sessions[p];local t=s and gameplay.gatlings[s.plot]
 if not t or t.operator~=p or not gameplay:Healthy(s) or type(arg)~="table" or type(arg.fire)~="boolean" then return false end
 if not arg.fire then t.triggerUntil=0 end
 local target=arg.target
 if typeof(target)~="Vector3" or target.X~=target.X or target.Y~=target.Y or target.Z~=target.Z or target.Magnitude>1e5 then return false end
 local delta=target-t.model.GunHead.Pivot.Position
 if delta.Magnitude<1 then return false end
 local dir=delta.Unit;local cf=W.PlotFrame(s.plot:GetAttribute("Index"))
 if dir:Dot(cf.LookVector)<.25 or dir.Y<-.5 or dir.Y>.65 then t.triggerUntil=0;return false end
 if not gameplay:Cooldown(s,"gatlingInput",.045) then return false end
 t.aim=dir;t.triggerUntil=arg.fire and os.clock()+.45 or 0;return true
end
function G.Step(gameplay,dt)
 local now=os.clock();local def=C.Gatling
 for _,t in pairs(gameplay.gatlings or {}) do
  local p=t.operator;local s=p and gameplay.sessions[p]
  if p and (not s or not gameplay:Healthy(s) or not t.root.Parent or t.humanoid.Health<=0 or (t.root.Position-t.model.Controls.Position).Magnitude>9) then G.Leave(gameplay,p);p=nil end
  if now<t.lockedUntil then t.heat=math.clamp((t.lockedUntil-now)/def.overheatSeconds*100,0,100)
  elseif t.lockedUntil>0 then t.lockedUntil=0;t.heat=0
  elseif now-t.lastShot>.25 then t.heat=math.max(0,t.heat-def.coolPerSecond*dt) end
  local boss=gameplay.boss;local firing=p and (t.triggerUntil or 0)>now and t.lockedUntil==0 and boss and not boss.landingUntil and boss.health>0
  if p and t.aim then
   local pos=W.PlotFrame(t.plot:GetAttribute("Index")):PointToWorldSpace(Vector3.new(0,39,-45));t.model.GunHead:PivotTo(CFrame.lookAt(pos,pos+t.aim))
  end
  if firing and now>=t.nextShot then
   -- At most two catch-up rounds; stalls never produce an unbounded damage burst.
   local count=math.min(2,1+math.floor(math.max(0,now-t.nextShot)/def.interval))
   for _=1,count do
    if t.heat>=100 or gameplay.boss~=boss or boss.health<=0 then break end
    local from=t.model.GunHead.Pivot.Muzzle.WorldPosition;local center=gameplay.world.BossAnchor.Position+Vector3.new(0,31*C.BossScale(gameplay.wave),0)
    local along=math.clamp((center-from):Dot(t.aim),0,def.range);local point=from+t.aim*along
    local hit=(point-center).Magnitude<=22 and along>0 and along<def.range
    local to=hit and point or from+t.aim*def.range
    gameplay.net.Effects:FireAllClients("supportShot",{id="turret",from=from,to=to,travel=.1,owner=p.UserId})
    if hit then gameplay:Damage(p,def.damage*C.DamageMultiplier(s.data),"kinetic",to) end
    t.heat=math.min(100,t.heat+def.heatPerShot);t.lastShot=now
    if t.heat>=100 then t.lockedUntil=now+def.overheatSeconds;break end
   end
   t.nextShot=math.max(t.nextShot+count*def.interval,now-def.interval)
  end
  if not firing then t.nextShot=math.max(t.nextShot,now) end
  t.model:SetAttribute("Heat",t.heat);t.model:SetAttribute("CoolingUntil",t.lockedUntil>now and workspace:GetServerTimeNow()+t.lockedUntil-now or 0);t.model:SetAttribute("Firing",firing and t.lockedUntil==0 or false)
 end
end
return G
