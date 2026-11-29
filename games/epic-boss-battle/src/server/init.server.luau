local Game=require(script.Game)
local server=Game.new()
server:Start()
-- The integration harness exists only in Studio; never accepts client requests.
if game:GetService("RunService"):IsStudio() then
 local qa=Instance.new("BindableFunction");qa.Name="StudioQA";qa.Parent=script
 qa.OnInvoke=function(action,p,arg)
  if action=="receipt" then return server.commerce:Receipt(arg).Name end
  if action=="shopPrompt" then return server.commerce:Prompt(p,arg) end
  if action=="publicProfile" then return server:PublicProfile(server.sessions[p].data) end
  if action=="prestige" then return server:Prestige(p) end
  if action=="action" then server:Action(p,arg.action,arg.arg);return true end
  if action=="spawnWithRoll" then return server:SpawnUnit(p,require(game.ReplicatedStorage.EpicBossBattle.Config).UnitById[arg.id],arg.roll) end
  if action=="mutant" then return server:SpawnUnit(p,require(game.ReplicatedStorage.EpicBossBattle.Config).UnitById[arg],.005) end
  if action=="snapshot" then return server.sessions[p] and server.sessions[p].data end
  if action=="freezeProfile" then
   local s=assert(server.sessions[p]);s.closing=true;return require(script.ProfileStore).Pack(s.data,os.time())
  end
  if action=="inspect" then
   return {wave=server.wave,boss=server.boss,army=server:UnitCount(p),intermission=server.intermission,session=server.sessions[p] and server.sessions[p].data}
  end
  if action=="fixture" then
   local s=assert(server.sessions[p]);s.data=require(script.ProfileStore).Normalize(arg);s.damageFraction=0;s.coreFlights={};s.supportCasts={};s.nextPersonalShot=0
   require(game.ReplicatedStorage.EpicBossBattle.World).RenderFactory(s.plot,s.data);server:State(p);return true
  end
  if action=="damage" then return server:Damage(p,arg) end
  if action=="typedDamage" then return server:Damage(p,arg.amount,arg.kind,nil,arg.tick,arg.critical) end
  if action=="weapon" then return server:SelectWeapon(p,arg) end
  if action=="weaponUpgrade" then return server:UpgradeWeapon(p,arg) end
  if action=="spawnUnit" then server:SpawnUnit(p,assert(require(game.ReplicatedStorage.EpicBossBattle.Config).UnitById[arg]));return true end
  if action=="unitUpgrade" then return server:UpgradeUnit(p,arg) end
  if action=="openUnit" then return server:OpenUnit(p,arg,server.sessions[p].plot) end
  if action=="gatlingMount" then return require(script.Gatling).Mount(server,p,server.sessions[p].plot) end
  if action=="gatling" then return require(script.Gatling).Input(server,p,arg) end
  if action=="leaveGatling" then return require(script.Gatling).Leave(server,p) end
  if action=="supportUpgrade" then return require(script.SupportWeapons).Upgrade(server,p,arg) end
  if action=="arsenalPad" then return server:ArsenalPad(p,arg.id,arg.plot) end
  if action=="support" then return require(script.SupportWeapons).Activate(server,p,arg) end
  if action=="fire" then return server:Fire(p) end
  if action=="spawnBoss" then server.boss=nil;server:SpawnBoss();return true end
  if action=="configureBoss" then
   local b=assert(server.boss);b.def=assert(require(game.ReplicatedStorage.EpicBossBattle.Config).Bosses[arg.kind])
   if arg.health then b.health=arg.health;b.maxHealth=arg.health end
   b.damageScale=arg.damageScale or 1 -- Fixed-health fixtures use base damage unless scaling is requested.
   b.criticalChance=arg.enableCrit and require(game.ReplicatedStorage.EpicBossBattle.Config).CriticalChance or 0;b.stage=1;b.phaseQueue={};b.thresholds={};b.landingUntil=nil;server.world.BossAnchor:SetAttribute("LandingAt",nil);b.pending=nil;b.sequence=0;b.nextAttack=os.clock()+(arg.delay or 120);return true
  end
  if action=="attack" then
   assert(server.boss);server.boss.nextAttack=0;server:AttackBoss();return server.boss.pending
  end
  if action=="resolveAttack" then
   assert(server.boss and server.boss.pending);server.boss.pending.at=0;server:AttackBoss();return true
  end
  if action=="injureUnit" then
   for _,unit in pairs(server.units) do if unit.owner==p and unit.def.id==arg.kind then
    unit.health=unit.root:GetAttribute("MaxHealth")*arg.fraction;unit.root:SetAttribute("Health",unit.health)
    return {name=unit.root.Name,health=unit.health}
   end end
   return nil
  end
  if action=="removeArmy" then
   for id,u in pairs(server.units) do if u.owner==p then u.root:Destroy();server.units[id]=nil end end
   return true
  end
  if action=="purchase" then return server:Purchase(p,arg.id,arg.plot) end
  if action=="harvest" then return server:Harvest(p,arg) end
  if action=="upgrade" then return server:Upgrade(p,arg) end
  error("Unknown StudioQA action")
 end
end
