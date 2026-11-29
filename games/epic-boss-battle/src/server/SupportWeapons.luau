-- Server owns unlock checks, range, cooldowns, shot timing and damage.
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local S={}
function S.Upgrade(gameplay,p,id)
 local s=gameplay.sessions[p];local def=type(id)=="string" and C.SupportById[id]
 if not s or not def or not gameplay:Healthy(s) or not s.data.machines[def.machine] or s.data.bestBoss<def.boss or s.data.supportLevels[id]>=C.MaxLevel(s.data) then return false end
 local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 or not gameplay:AtTerminal(p,s) or not gameplay:Cooldown(s,"supportUpgrade",.3) then return false end
 local cost=C.SupportUpgradeCost(s.data,id)
 if s.data.credits<cost then gameplay:Notice(p,"Need "..C.Format(cost).." credits.");return false end
 s.data.credits-=cost;s.data.supportLevels[id]+=1;gameplay:State(p);return true
end
function S.Activate(gameplay,p,id)
 local s=gameplay.sessions[p];local def=type(id)=="string" and C.SupportById[id]
 local boss=gameplay.boss
 if not s or not def or not gameplay:Healthy(s) or not boss or boss.health<=0 or boss.landingUntil then return false end
 local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 then return false end
 local cf=W.PlotFrame(s.plot:GetAttribute("Index"))
 if not s.data.machines[def.machine] or s.data.bestBoss<def.boss then return false end
 local now=workspace:GetServerTimeNow()
 if (s.data.supportReadyAt[id] or 0)>now or (s.supportCasts and s.supportCasts[id]) then return false end
 s.data.supportReadyAt[id]=math.ceil(now+def.cooldown)
 s.supportCasts=s.supportCasts or {}
 s.supportCasts[id]={boss=boss,damage=C.SupportDamage(s.data,id),started=now,plot=s.plot:GetAttribute("Index"),nextShot=now+def.charge,remaining=#C.SupportSalvo(id),salvo=C.SupportSalvo(id),index=1,pending={},target=gameplay.world.BossAnchor.Position,from=cf:PointToWorldSpace(Vector3.new(def.x,0,def.z)+def.muzzle)}
 if id=="nuke" then s.supportCasts[id].from=C.BomberFrame(s.plot:GetAttribute("Index"),0,s.supportCasts[id].target).Position end
 gameplay.net.Effects:FireAllClients("supportCharge",{id=id,from=s.supportCasts[id].from,duration=def.charge,target=s.supportCasts[id].target,started=now,plot=s.plot:GetAttribute("Index"),flightTime=def.charge+def.shots*def.interval+def.travel+2,owner=p.UserId})
 gameplay:State(p);return true
end
function S.Step(gameplay,p,s)
 local now=workspace:GetServerTimeNow()
 for id,cast in pairs(s.supportCasts or {}) do
  if not gameplay:Healthy(s) or gameplay.boss~=cast.boss or cast.boss.health<=0 then s.supportCasts[id]=nil;continue end
  local def=C.SupportById[id]
  local emitted=0
  while cast.remaining>0 and now>=cast.nextShot and emitted<4 do
   emitted+=1;local round=cast.salvo[cast.index];cast.index+=1;cast.remaining-=1
   cast.nextShot=cast.salvo[cast.index] and cast.started+def.charge+cast.salvo[cast.index].offset or math.huge
   if id=="air" then cast.from=C.AirSupportFrame(1,now-gameplay.world:GetAttribute("AirSupportEpoch")):PointToWorldSpace(round.muzzle) end
   if id=="nuke" then cast.from=C.BomberFrame(cast.plot,now-cast.started,cast.target).Position end
   local to=gameplay.world.BossAnchor.Position+Vector3.new(math.random(-4,4),31+math.random(-3,3),0)*C.BossScale(gameplay.wave)
   local shot={at=now+round.travel,to=to,damage=cast.damage*round.multiplier,damageType=round.damageType,weapon=round.weapon};table.insert(cast.pending,shot)
   gameplay.net.Effects:FireAllClients("supportShot",{id=id,from=cast.from,to=to,travel=round.travel,weapon=round.weapon,damageType=round.damageType,owner=p.UserId})
  end
  for i=#cast.pending,1,-1 do
   local shot=cast.pending[i]
   if now>=shot.at then
    table.remove(cast.pending,i)
    if gameplay.boss==cast.boss then
     gameplay:Damage(p,shot.damage,shot.damageType,shot.to)
     gameplay.net.Effects:FireAllClients("supportImpact",{id=id,to=shot.to,weapon=shot.weapon,damageType=shot.damageType,owner=p.UserId})
    end
   end
  end
  if cast.remaining==0 and #cast.pending==0 then s.supportCasts[id]=nil end
 end
end
function S.State(s)
 local result={};for _,def in ipairs(C.SupportAbilities) do result[def.id]={readyAt=s.data.supportReadyAt[def.id] or 0,active=s.supportCasts and s.supportCasts[def.id]~=nil or false} end
 return result
end
return S
