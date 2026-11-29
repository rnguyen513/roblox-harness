local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local DataStoreService=game:GetService("DataStoreService")
local Shared=game.ReplicatedStorage.EpicBossBattle
local C=require(Shared.Config)
local W=require(Shared.World)
local M=require(Shared.Models)
local Attacks=require(Shared.Attacks)
local Rifle=require(Shared.ServiceRifle)
local Profiles=require(script.Parent.ProfileStore)
local Production=require(script.Parent.Production)
local Support=require(script.Parent.SupportWeapons)
local Gatling=require(script.Parent.Gatling)
local Progression=require(Shared.Progression)
local Leaderboard=require(Shared.Leaderboard)
local Shop=require(Shared.Shop)
local Commerce=require(script.Parent.Commerce)
local Game={};Game.__index=Game
local function distance(player,position)
 local character=player.Character;local root=character and character:FindFirstChild("HumanoidRootPart");local h=character and character:FindFirstChildOfClass("Humanoid")
 return root and h and h.Health>0 and (root.Position-position).Magnitude or math.huge
end
function Game.new()
 local self=setmetatable({sessions={},units={},nextUnit=0,wave=0,boss=nil,intermission=os.clock()+5,clock=0,shuttingDown=false},Game)
 for _,name in ipairs({"BossPreview","AssetShowcase"}) do local preview=workspace:FindFirstChild(name);if preview then preview:Destroy() end end
 self.world=W.Build()
 local old=Shared:FindFirstChild("Network");if old then old:Destroy() end
 self.net=Instance.new("Folder");self.net.Name="Network";self.net.Parent=Shared
 for _,name in ipairs({"Action","State","Effects","Notice"}) do local e=Instance.new("RemoteEvent");e.Name=name;e.Parent=self.net end
 if RunService:IsStudio() then
  local qa=workspace:GetAttribute("FoundryCloudQA")
  if type(qa)=="string" and #qa<=20 and string.match(qa,"^[%w_-]+$") then
   self.qaKey=qa;self.profiles=Profiles.new(DataStoreService:GetDataStore("EpicBossBattle_SessionQA_v1"),"studio-"..Http:GenerateGUID(false))
  end
 else self.profiles=Profiles.new(DataStoreService:GetDataStore(C.ProfileStoreName),game.JobId..Http:GenerateGUID(false)) end
 self.commerce=Commerce.new(self)
 self.net.Action.OnServerEvent:Connect(function(p,action,arg) self:Action(p,action,arg) end)
 for _,plot in ipairs(self.world.Factories:GetChildren()) do
  local function bindPad(pad)
   pad.ProximityPrompt.Triggered:Connect(function(p) self:Purchase(p,pad.Name,plot:GetAttribute("Index")) end)
  end
  for _,pad in ipairs(plot.Pads:GetChildren()) do bindPad(pad) end
  plot.Pads.ChildAdded:Connect(bindPad)
  for _,pad in ipairs(plot.ArsenalPads:GetChildren()) do
   pad.ProximityPrompt.Triggered:Connect(function(p) self:ArsenalPad(p,pad.Name,plot:GetAttribute("Index")) end)
  end
  local terminals={plot.UpgradeTerminal};for _,t in ipairs(plot.CommandTerminals:GetChildren()) do table.insert(terminals,t) end
  for _,terminal in ipairs(terminals) do terminal.ProximityPrompt.Triggered:Connect(function(p)
   local s=self.sessions[p];if s and s.plot==plot and distance(p,terminal.Position)<=13 then self.net.Notice:FireClient(p,"armory") end
  end) end
  Gatling.Bind(self,plot)
 end
 for _,node in ipairs(self.world.SalvageFields:GetChildren()) do
  node.CreditCore.ProximityPrompt.Triggered:Connect(function(p) self:Harvest(p,node.Name) end)
 end
 return self
end
function Game:Notice(p,message) self.net.Notice:FireClient(p,message) end
function Game:AtTerminal(p,s)
 local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
 return root and h and h.Health>0 and W.AtCommandTerminal(s.plot,root.Position,16) or false
end
function Game:Healthy(s) return not s.closing and (not self.profiles or self.profiles:Healthy(s.key)) end
function Game:State(p)
 local s=self.sessions[p];if not s then return end
 Progression.Login(s.data,os.time())
 for _,a in ipairs(Progression.Earn(s.data)) do self:Notice(p,"ACHIEVEMENT UNLOCKED • "..a.name) end
 Leaderboard.Update(self.world,self.sessions)
 local b=self.boss
 local production=Production.Status(s.data,self:UnitCount(p),self:ArmyBreakdown(p))
 local team={}
 for commander,session in pairs(self.sessions) do if not session.closing then
  table.insert(team,{name=commander.DisplayName,plot=session.plot:GetAttribute("Index"),power=C.Power(session.data),army=self:UnitCount(commander)})
 end end
 table.sort(team,function(a,b) return a.plot<b.plot end)
 self.net.State:FireClient(p,{
  creatorBenefits=self.commerce:IsCreator(p),profile=self:PublicProfile(s.data),plot=s.plot:GetAttribute("Index"),power=C.Power(s.data),army=self:UnitCount(p),
  saving=s.saveStatus or (self.profiles and "Saved" or "Studio preview"),
  wave=self.wave,remaining=math.max(0,math.ceil(self.intermission-os.clock())),
  boss=b and {health=b.health,maxHealth=b.maxHealth,name=b.def.name,subtitle=b.def.subtitle,phase=b.phase,stage=b.stage or 1,landing=b.landingUntil~=nil,teamPower=b.teamPower,color=b.def.color} or nil,
  daily=Progression.Daily(s.data,os.time()),prestigeRequirements=Progression.Requirements(s.data),leaderboard=Leaderboard.Rows(self.sessions),contribution=s.contribution or 0,production=production,team=team,support=Support.State(s),
 })
 for _,machine in ipairs(s.plot.Built:GetChildren()) do
  local prompt=machine:FindFirstChild("UnitUpgradePrompt",true)
  if prompt and not prompt:GetAttribute("ServerBound") then
   prompt:SetAttribute("ServerBound",true);local plot=s.plot
   for _,u in ipairs(C.UnitsFor(s.data)) do if u.machine==machine.Name then prompt.Triggered:Connect(function(player) self:OpenUnit(player,u.id,plot) end);break end end
  end
  local id=machine.Name;local status=production[id]
  if not status then for _,u in ipairs(C.UnitsFor(s.data)) do if u.machine==id then status=production[u.id];break end end end
  if status then machine:SetAttribute("Progress",status.progress);machine:SetAttribute("Status",status.status) end
 end
 for _,def in ipairs(C.PersonalWeapons) do
  local pad=s.plot.ArsenalPads[def.id];local unlocked=s.data.bestBoss>=def.boss
  pad.ProximityPrompt.ActionText=unlocked and "Equip" or "Unlock at boss "..def.boss
  pad.Label.Text.Text=string.upper(def.name).."\n"..(unlocked and "LV "..s.data.weaponLevels[def.id]..(s.data.weapon==def.id and "  •  EQUIPPED" or "  •  EQUIP") or "DEFEAT BOSS "..def.boss)
  pad.Transparency=unlocked and .05 or .65
 end
 p:SetAttribute("Credits",s.data.credits);p:SetAttribute("Power",C.Power(s.data));p:SetAttribute("ArmyCount",self:UnitCount(p))
end
function Game:PublicProfile(d)
 local profile=Profiles.Normalize(d);profile.receiptJournal=nil;profile.paidIntent=nil;return profile
end
function Game:RefreshPaidFactory(p,s)
 W.RenderFactory(s.plot,s.data)
 for _,u in pairs(self.units) do if u.owner==p then
  local hp=C.UnitHealth(s.data,u.def)*(u.statMultiplier or 1)
  local old=u.root:GetAttribute("MaxHealth");u.health=math.min(hp,u.health/old*hp)
  u.root:SetAttribute("MaxHealth",hp);u.root:SetAttribute("Health",u.health)
 end end
end
function Game:UnitCount(p)
 local n=0;for _,u in pairs(self.units) do if u.owner==p then n+=1 end end;return n
end
function Game:ArmyBreakdown(p)
 local counts={};for _,u in pairs(self.units) do if u.owner==p then counts[u.def.id]=(counts[u.def.id] or 0)+1 end end;return counts
end
function Game:AddPlayer(p)
 if self.shuttingDown then p:Kick("Server is closing. Please rejoin.");return end
 local plot
 for _,candidate in ipairs(self.world.Factories:GetChildren()) do if candidate:GetAttribute("Owner")==0 then plot=candidate;break end end
 if not plot then p:Kick("All four foundries are occupied. Please join another server.");return end
 plot:SetAttribute("Owner",p.UserId)
 local key=self.qaKey and "session_"..self.qaKey.."_"..p.UserId or "player_"..p.UserId;local d,err
 if self.profiles then d,err=self.profiles:Load(key) else d=Profiles.Normalize(nil) end
 if not d then plot:SetAttribute("Owner",0);p:Kick("Your factory could not be loaded safely ("..tostring(err).."). Please rejoin shortly.");return end
 if not p.Parent or self.shuttingDown then if self.profiles then self.profiles:Save(key,d,true) end;plot:SetAttribute("Owner",0);return end
 local frozen=self.qaKey~=nil and workspace:GetAttribute("FoundryCloudQAFrozen")==true
 local s={data=d,plot=plot,key=key,clocks={},production={},coreFlights={},contribution=0,damageFraction=0,closing=frozen}
 self.sessions[p]=s;p:SetAttribute("ProfileReady",true);p:SetAttribute("Plot",plot:GetAttribute("Index"));p:SetAttribute("SessionOnly",self.profiles==nil)
 Progression.Login(d,os.time())
 W.RenderFactory(plot,d)
 plot.FactorySign.Sign.TextLabel.Text="FOUNDRY 0"..plot:GetAttribute("Index").."  /  "..string.upper(p.DisplayName)
 p.CameraMinZoomDistance=10;p.CameraMaxZoomDistance=85
 p.RespawnLocation=plot.HomeSpawn
 local function character(c)
  local root=c:WaitForChild("HumanoidRootPart",10);if not root then return end
  c:PivotTo(W.PlotFrame(plot:GetAttribute("Index"))*CFrame.new(31,5,-48))
  local backpack=p:WaitForChild("Backpack",5);if not backpack then return end
  local tool=Rifle.Create(s.data.weapon);tool.Parent=backpack
 end
 p.CharacterAdded:Connect(character);if p.Character then task.spawn(character,p.Character) end
 self:State(p)
 task.spawn(function() self.commerce:RefreshPass(p) end)
end
function Game:Save(p,release)
 local s=self.sessions[p];if not s then return true end
 if not self.profiles then return true end
 s.saveStatus="Saving";local ok,why=self.profiles:Save(s.key,s.data,release)
 s.saveStatus=ok and "Saved" or "Retrying save"
 if not ok and (why=="lost" or why=="released" or not self.profiles:Healthy(s.key)) then
  s.closing=true;p:Kick("Your save session ended. Please rejoin to protect your factory.")
 end
 return ok
end
function Game:RemovePlayer(p)
 local s=self.sessions[p];if not s then return end;Gatling.Leave(self,p);s.closing=true
 self:Save(p,true)
 for id,u in pairs(self.units) do if u.owner==p then u.root:Destroy();self.units[id]=nil end end
 s.plot:SetAttribute("Owner",0);s.plot.Built:ClearAllChildren();W.RenderFactory(s.plot,Profiles.Normalize(nil))
 s.plot.FactorySign.Sign.TextLabel.Text="FOUNDRY 0"..s.plot:GetAttribute("Index").."  /  AWAITING COMMANDER"
 self.sessions[p]=nil
 local b=self.boss
 if next(self.sessions)==nil then
  self.boss=nil;self.wave=0;self.world.BossAnchor:SetAttribute("Alive",false);self.intermission=os.clock()+5
 elseif b and b.powerByUserId and b.powerByUserId[p.UserId] then
  b.teamPower=math.max(0,b.teamPower-b.powerByUserId[p.UserId]);b.powerByUserId[p.UserId]=nil
  b.teamCount=math.max(1,(b.teamCount or 1)-1)
  local adjusted=math.min(b.maxHealth,C.BossHealth(self.wave,b.teamPower,b.teamCount))
  b.health=math.max(1,math.floor(b.health/b.maxHealth*adjusted));b.maxHealth=adjusted
 end
end
function Game:Cooldown(s,key,interval)
 local now=os.clock();if now-(s.clocks[key] or -100)<interval then return false end;s.clocks[key]=now;return true
end
function Game:Purchase(p,id,plotIndex,fromTerminal)
 local s=self.sessions[p];local def=type(id)=="string" and C.ById[id]
 if not s or not def or not self:Healthy(s) or s.plot:GetAttribute("Index")~=plotIndex then return false end
 local pad=s.plot.Pads:FindFirstChild(id)
 if not C.MachineUnlocked(s.data,def) or (not fromTerminal and not pad) then return false end
 if (fromTerminal and not self:AtTerminal(p,s) or not fromTerminal and distance(p,pad.Position)>13) or not self:Cooldown(s,"purchase",.3) then return false end
 local d=s.data
 if d.machines[id] or (def.requires and not d.machines[def.requires]) then return false end
 if d.bestBoss<(def.boss or 0) then self:Notice(p,"Defeat boss "..def.boss.." to unlock "..def.name..".");return false end
 if d.credits<def.cost then self:Notice(p,"Need "..C.Format(def.cost).." credits. Hits earn "..C.Format(C.HitCredits(self.wave)).." CR.");return false end
 d.credits-=def.cost;d.machines[id]=true;d.stats.machinesBought=math.min(C.MaxValue,d.stats.machinesBought+1)
 W.RenderFactory(s.plot,d);self:Notice(p,def.name.." ONLINE");self.net.Effects:FireAllClients("build",{position=pad.Position,color=W.PlotColors[plotIndex]});self:State(p)
 return true
end
function Game:Upgrade(p,id)
 local s=self.sessions[p];if not s or type(id)~="string" or not C.UpgradeById[id] or not self:Healthy(s) then return false end
 if not self:AtTerminal(p,s) or not self:Cooldown(s,"upgrade",.3) then return false end
 local d=s.data;if d.upgrades[id]>=C.MaxLevel(d,"engineering") then self:Notice(p,"Maximum upgrade level reached.");return false end
 local cost=C.UpgradeCost(d,id)
 if d.credits<cost then self:Notice(p,"Need "..C.Format(cost).." credits.");return false end
 d.credits-=cost;d.upgrades[id]+=1
 if id=="armor" then for _,u in pairs(self.units) do if u.owner==p then
  local oldMax=u.root:GetAttribute("MaxHealth");local newMax=C.UnitHealth(d,u.def)*(u.statMultiplier or 1)
  u.health=math.min(newMax,u.health/oldMax*newMax);u.root:SetAttribute("MaxHealth",newMax);u.root:SetAttribute("Health",u.health)
 end end end
 self:Notice(p,C.UpgradeById[id].name.."  /  LEVEL "..d.upgrades[id]);self:State(p);return true
end
function Game:UpdateCache(node)
 local amount=C.CacheCredits(self.wave);local charges=node:GetAttribute("Charges") or 0
 node:SetAttribute("CreditValue",amount)
 node.CreditCore.ProximityPrompt.ActionText="Collect +"..C.Format(amount).." CR"
 node.CreditCore.Label.Text.Text="+"..C.Format(amount).." CR"..(charges==0 and "\nREPLENISHING" or "")
end
function Game:Harvest(p,id)
 local s=self.sessions[p];if not s or not self:Healthy(s) or type(id)~="string" then return false end
 local node=self.world.SalvageFields:FindFirstChild(id)
 if not node or distance(p,node.CreditCore.Position)>13 or not self:Cooldown(s,"harvest",.9) then return false end
 local n=node:GetAttribute("Charges");if n<=0 then return false end
 local kind=node:GetAttribute("ResourceKind") or "credits";local def=C.Salvage[kind]
 if def.requires and not s.data.machines[def.requires] then self:Notice(p,"Build the "..C.ById[def.requires].name.." to recover this material.");return false end
 node:SetAttribute("Charges",n-1)
 self:UpdateCache(node)
 local rewards={}
 for resource,amount in pairs(def.rewards) do
  if resource=="credits" then amount=C.CacheCredits(self.wave) end
  if resource=="credits" then s.data.credits=math.min(C.MaxValue,s.data.credits+amount) else s.data.materials[resource]=math.min(C.MaxValue,s.data.materials[resource]+amount) end
  table.insert(rewards,"+"..amount.." "..string.upper(resource))
 end
 s.data.stats.cachesCollected=math.min(C.MaxValue,s.data.stats.cachesCollected+1)
 table.sort(rewards);self:Notice(p,table.concat(rewards,"  /  "));self:State(p)
 self.net.Effects:FireClient(p,"harvest",{position=node.CreditCore.Position,color=def.color})
 if n==1 then
  node.CreditCore.ProximityPrompt.Enabled=false;node:SetAttribute("ReadyAt",os.clock()+def.seconds)
  for _,v in ipairs(node:GetChildren()) do if v.Name=="CreditBlock" then v.Transparency=.85 end end
 end
 return true
end
function Game:ToggleProduction(p,id)
 local s=self.sessions[p];local unit=type(id)=="string" and C.UnitById[id]
 if not s or not unit or not s.data.machines[unit.machine] or not C.UnitUnlocked(s.data,unit) or not self:Healthy(s) then return false end
 if not self:AtTerminal(p,s) or not self:Cooldown(s,"toggle",.25) then return false end
 s.data.productionEnabled[id]=s.data.productionEnabled[id]==false;self:State(p);return true
end
function Game:Action(p,action,arg)
 local s=self.sessions[p];if not s or type(action)~="string" or #action>24 then return end
 if action=="sync" then if self:Cooldown(s,"sync",.5) then self:State(p) end;return end
 if not self:Healthy(s) then return end
 if action=="shop" then self.commerce:Prompt(p,arg)
 elseif action=="openCommand" then
  if self:Cooldown(s,"openCommand",.5) then
   if self:AtTerminal(p,s) then self:State(p);self:Notice(p,"armory") else self:Notice(p,"Visit the master terminal at the front of your factory.") end
  end
 elseif action=="machine" then self:Purchase(p,arg,s.plot:GetAttribute("Index"),true)
 elseif action=="daily" then
  if self:Cooldown(s,"reward",.3) and Progression.ClaimDaily(s.data,os.time()) then self:Notice(p,"DAILY REWARD CLAIMED");self:State(p);task.spawn(function() self:Save(p,false) end) end
 elseif action=="achievement" then
  if self:Cooldown(s,"reward",.3) and Progression.ClaimAchievement(s.data,arg) then self:Notice(p,"ACHIEVEMENT REWARD CLAIMED");self:State(p);task.spawn(function() self:Save(p,false) end) end
 elseif action=="prestige" then self:Prestige(p)
 elseif action=="upgrade" then self:Upgrade(p,arg)
 elseif action=="fire" then self:Fire(p)
 elseif action=="weapon" then self:SelectWeapon(p,arg)
 elseif action=="weaponUpgrade" then self:UpgradeWeapon(p,arg)
 elseif action=="unitUpgrade" then self:UpgradeUnit(p,arg)
 elseif action=="gatling" then Gatling.Input(self,p,arg)
 elseif action=="leaveGatling" then Gatling.Leave(self,p)
 elseif action=="supportUpgrade" then Support.Upgrade(self,p,arg)
 elseif action=="support" then Support.Activate(self,p,arg)
 elseif action=="production" then self:ToggleProduction(p,arg)
 elseif action=="hintSeen" and type(arg)=="string" and C.HintKeys[arg] then s.data.hintsSeen[arg]=true
 elseif action=="tutorial" then s.data.tutorialSeen=true
 elseif action=="setting" and type(arg)=="table" and (arg.id=="reducedMotion" or arg.id=="sound") and type(arg.value)=="boolean" then
  if self:Cooldown(s,"setting",.25) then s.data.settings[arg.id]=arg.value;self:State(p) end
 end
end
function Game:SelectWeapon(p,id)
 local s=self.sessions[p];local def=type(id)=="string" and C.WeaponById[id]
 if not s or not def or not self:Healthy(s) or s.data.bestBoss<def.boss or not self:Cooldown(s,"selectWeapon",.3) then return false end
 local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local backpack=p:FindFirstChild("Backpack")
 if not h or h.Health<=0 or not backpack or p:GetAttribute("ManningGatling") then return false end
 s.data.weapon=id
 for _,container in ipairs({c,backpack}) do for _,tool in ipairs(container:GetChildren()) do if tool:IsA("Tool") and tool:GetAttribute("ArsenalWeapon") then tool:Destroy() end end end
 local tool=Rifle.Create(id);tool.Parent=backpack;h:EquipTool(tool);self:State(p);return true
end
function Game:ArsenalPad(p,id,plotIndex)
 local s=self.sessions[p];local def=type(id)=="string" and C.WeaponById[id]
 if not s or not def or not self:Healthy(s) or s.plot:GetAttribute("Index")~=plotIndex then return false end
 local pad=s.plot.ArsenalPads:FindFirstChild(id)
 if not pad or distance(p,pad.Position)>11 or not self:Cooldown(s,"arsenalPad",.5) then return false end
 if s.data.bestBoss<def.boss then self:Notice(p,"Defeat boss "..def.boss.." to unlock "..def.name..".");return false end
 return self:SelectWeapon(p,id)
end
function Game:AtUnitMachine(p,s,def)
 local machine=s.plot.Built:FindFirstChild(def.machine);local display=machine and machine:FindFirstChild("ProductionDisplay")
 return display and distance(p,display.Position)<=14 or false
end
function Game:OpenUnit(p,id,plot)
 local s=self.sessions[p];local def=C.UnitById[id]
 if not s or s.plot~=plot or not self:Healthy(s) or not def or not self:AtUnitMachine(p,s,def) then return false end
 self.net.Notice:FireClient(p,{kind="unit",unit=id});return true
end
function Game:UpgradeUnit(p,id)
 local s=self.sessions[p];local def=type(id)=="string" and C.UnitById[id]
 if not s or not def or not self:Healthy(s) or not s.data.machines[def.machine] or not C.UnitUnlocked(s.data,def) or (s.data.unitLevels[id] or 0)>=C.MaxLevel(s.data) then return false end
 if not self:AtTerminal(p,s) then self:Notice(p,"Visit your master terminal to train units.");return false end
 if not self:Cooldown(s,"unitUpgrade",.3) then return false end
 local cost=C.UnitUpgradeCost(s.data,id)
 if s.data.credits<cost then self:Notice(p,"Need "..C.Format(cost).." credits.");return false end
 s.data.credits-=cost;s.data.unitLevels[id]=(s.data.unitLevels[id] or 0)+1
 for _,u in pairs(self.units) do if u.owner==p and u.def.id==id then
  local max=C.UnitHealth(s.data,def)*(u.statMultiplier or 1);u.health=u.health/u.root:GetAttribute("MaxHealth")*max;u.root:SetAttribute("MaxHealth",max);u.root:SetAttribute("Health",u.health)
 end end
 self:State(p);return true
end
function Game:UpgradeWeapon(p,id)
 local s=self.sessions[p];local def=type(id)=="string" and C.WeaponById[id]
 if not s or not def or not self:Healthy(s) or s.data.bestBoss<def.boss or s.data.weaponLevels[id]>=C.MaxLevel(s.data) then return false end
 local pad=s.plot.ArsenalPads:FindFirstChild(id)
 if not self:AtTerminal(p,s) or not self:Cooldown(s,"weaponUpgrade",.3) then return false end
 local cost=C.PersonalUpgradeCost(s.data,id)
 if s.data.credits<cost then self:Notice(p,"Need "..C.Format(cost).." credits.");return false end
 s.data.credits-=cost;s.data.weaponLevels[id]+=1;self:State(p);return true
end
function Game:Prestige(p)
 local s=self.sessions[p]
 if not s or not self:Healthy(s) or not self:AtTerminal(p,s) or not self:Cooldown(s,"prestige",2) then return false end
 if s.receiptBusy or s.purchasePrompt then self:Notice(p,"Finish the current purchase before prestiging.");return false end
 if not Progression.Requirements(s.data).ready then self:Notice(p,"Max every upgrade category before prestiging.");return false end
 Progression.Earn(s.data)
 local old=s.data
 -- Permanent records survive; the entire current factory economy starts fresh.
 local fresh=Profiles.Normalize({doubleDamage=old.doubleDamage,receiptJournal=old.receiptJournal,prestige=old.prestige+1,bossKills=old.bossKills,damage=old.damage,daily=old.daily,stats=old.stats,achievements=old.achievements,settings=old.settings,hintsSeen=old.hintsSeen,tutorialSeen=old.tutorialSeen})
 Gatling.Leave(self,p)
 for id,u in pairs(self.units) do if u.owner==p then u.root:Destroy();self.units[id]=nil end end
 s.data=fresh;s.coreFlights={};s.supportCasts={};s.damageFraction=0;s.contribution=0;s.nextPersonalShot=0;s.clocks.selectWeapon=nil
 -- Cancel delayed personal shots and burns from the previous life.
 s.combatGeneration=(s.combatGeneration or 0)+1
 if self.boss and self.boss.burns then self.boss.burns[p]=nil end
 W.RenderFactory(s.plot,fresh);self:SelectWeapon(p,"rifle")
 local count=0;for _ in pairs(self.sessions) do count+=1 end
 if count==1 then self.boss=nil;self.wave=0;self.world.BossAnchor:SetAttribute("Alive",false);self.intermission=os.clock()+5 end
 local station,elite=C.PrestigeDefinition(fresh.prestige)
 self.net.Effects:FireClient(p,"prestigeUnlock",{credits=0,unlocks={{name=station.name,kind="PRESTIGE STATION"},{name=elite.name,kind="ELITE UNIT"}}})
 self:Notice(p,"PRESTIGE "..fresh.prestige.." • "..C.Format(C.PrestigeMultiplier(fresh)*100).."% DAMAGE • UPGRADE CAPS +5")
 self:State(p);task.spawn(function() self:Save(p,false) end);return true
end
function Game:Fire(p)
 local s=self.sessions[p];local boss=self.boss
 if not s or not boss or boss.health<=0 or boss.landingUntil or not self:Healthy(s) or p:GetAttribute("ManningGatling") then return false end
 local def=C.WeaponById[s.data.weapon];local c=p.Character;local tool=c and c:FindFirstChild(def.name)
 local target=self.world.BossAnchor.Position+Vector3.new(0,31*C.BossScale(self.wave),0)
 if not tool or not tool:IsA("Tool") or tool:GetAttribute("WeaponId")~=def.id or s.data.bestBoss<def.boss or distance(p,self.world.BossAnchor.Position+Vector3.new(0,2,0))>def.range or os.clock()<(s.nextPersonalShot or 0) then return false end
 s.nextPersonalShot=os.clock()+def.interval
 local muzzle=tool:FindFirstChild("Muzzle",true);local start=muzzle and muzzle.WorldPosition or c.HumanoidRootPart.Position+Vector3.new(0,1.4,0)
 self.net.Effects:FireAllClients("personalShot",{weapon=def.id,from=start,to=target,travel=def.travel,owner=p.UserId})
 p:SetAttribute("ShotsFired",(p:GetAttribute("ShotsFired") or 0)+1)
 local generation=s.combatGeneration
 local damage=C.PersonalDamage(s.data,def.id)
 if def.travel then task.delay(def.travel,function()
  if self.sessions[p]==s and s.combatGeneration==generation and self.boss==boss and self:Healthy(s) then self:Damage(p,damage,def.damageType,target) end
 end) else self:Damage(p,damage,def.damageType,target) end
 return true
end
function Game:Damage(p,amount,damageType,position,isTick,criticalOverride)
 local s=self.sessions[p];local b=self.boss;if not s or not b or b.health<=0 or b.landingUntil or not self:Healthy(s) then return 0 end
 damageType=damageType or "kinetic"
 local resistance=(C.Resistances[b.def.attack] or {})[damageType] or 1
 local critical=not isTick and (criticalOverride==true or criticalOverride~=false and math.random()<(b.criticalChance or C.CriticalChance))
 local precise=math.max(0,amount)*(b.damageScale or C.BattleDamageMultiplier(self.wave))*resistance*(critical and C.CriticalMultiplier or 1)+(s.damageFraction or 0)
 local whole=math.floor(precise);s.damageFraction=precise-whole
 local actual=math.min(b.health,whole);b.health-=actual
 if actual>0 then
  local credits=isTick and 0 or math.min(C.HitCredits(self.wave),C.MaxValue-s.data.credits)
  s.data.credits+=credits
  local earned=s.data.coreCreditRemainder+credits
  s.data.pendingCores=math.min(C.MaxValue,s.data.pendingCores+math.floor(earned/10));s.data.coreCreditRemainder=earned%10
  self.net.Effects:FireAllClients("hit",{owner=p.UserId,damage=actual,credits=credits,damageType=damageType,position=position or self.world.BossAnchor.Position+Vector3.new(0,31*C.BossScale(self.wave),0),tick=isTick==true,critical=critical})
  if damageType=="thermal" and not isTick then
   b.burns=b.burns or {};local burn=b.burns[p]
   if burn then burn.remaining=3;burn.damage=math.max(burn.damage,amount*.2) else b.burns[p]={remaining=3,next=os.clock()+1,damage=amount*.2} end
  end
 end
 s.data.damage=math.min(C.MaxValue,s.data.damage+actual);s.contribution+=actual
 if b.health>0 then
  b.phaseQueue=b.phaseQueue or {};b.thresholds=b.thresholds or {}
  for stage,threshold in ipairs({.5,.25}) do
   local phase=stage+1
   if b.health/b.maxHealth<=threshold and not b.thresholds[phase] then
    b.thresholds[phase]=true;table.insert(b.phaseQueue,phase)
    if not b.pending then b.nextAttack=math.min(b.nextAttack,os.clock()+1.2) end
   end
  end
 end
 if b.health<=0 then self:BossDefeated() end
 return actual
end
function Game:SpawnBoss()
 local power=0;local count=0;local powerByUserId={};local checkpoint=math.huge
 for p,s in pairs(self.sessions) do if self:Healthy(s) then
  local value=C.Power(s.data);power+=value;powerByUserId[p.UserId]=value;count+=1;s.contribution=0;s.damageFraction=0
  checkpoint=math.min(checkpoint,math.floor(s.data.bestBoss/5)*5)
 end end
 if count==0 then self.intermission=os.clock()+3;return end
 if self.wave==0 then self.wave=checkpoint end
 self.wave+=1
 for _,node in ipairs(self.world.SalvageFields:GetChildren()) do self:UpdateCache(node) end
 local def=C.Bosses[(self.wave-1)%#C.Bosses+1];local health=C.BossHealth(self.wave,power,count)
 self.world.BossAnchor.Position=Vector3.new(0,1,0)
 self.boss={landingUntil=os.clock()+2.8,walkTime=0,health=health,maxHealth=health,def=def,stage=1,phaseQueue={},thresholds={},phase="INCOMING",damageScale=C.BattleDamageMultiplier(self.wave),teamCount=count,teamPower=power,powerByUserId=powerByUserId,startedAt=os.clock(),nextAttack=os.clock()+7}
 for _,s in pairs(self.sessions) do
  local position=W.PlotFrame(s.plot:GetAttribute("Index")).Position
  self.world.BossAnchor:SetAttribute("FacingYaw",math.atan2(-position.X,-position.Z));break
 end
 self.world.BossAnchor:SetAttribute("LandingAt",workspace:GetServerTimeNow()+2.8)
 self.world.BossAnchor:SetAttribute("Wave",self.wave);self.world.BossAnchor:SetAttribute("Alive",true)
 self.net.Effects:FireAllClients("arrival",{wave=self.wave,color=def.color,position=Vector3.zero})
 for p in pairs(self.sessions) do self:State(p) end
end
function Game:BossDefeated()
 local b=self.boss;if not b or b.defeated then return end;b.defeated=true
 self.world.BossAnchor:SetAttribute("Alive",false)
 self.net.Effects:FireAllClients("defeat",{wave=self.wave,color=b.def.color,position=self.world.BossAnchor.Position})
 for p,s in pairs(self.sessions) do
  if s.contribution>0 and self:Healthy(s) then
   local reward=100+35*self.wave+math.floor(math.sqrt(s.contribution)*4)
   local previousBest=s.data.bestBoss;local commendations=math.floor(previousBest/5)
   s.data.credits=math.min(C.MaxValue,s.data.credits+reward);s.data.bestBoss=math.max(s.data.bestBoss,self.wave);s.data.bossKills+=1
   W.RenderFactory(s.plot,s.data)
   local unlocks={}
   for _,m in ipairs(C.Machines) do if m.boss and m.boss>previousBest and m.boss<=s.data.bestBoss then table.insert(unlocks,{name=m.name,kind="STATION"}) end end
   for _,a in ipairs(C.SupportAbilities) do if a.boss>previousBest and a.boss<=s.data.bestBoss then table.insert(unlocks,{name=a.name,kind="ABILITY"}) end end
   for _,w in ipairs(C.PersonalWeapons) do if w.boss>previousBest and w.boss<=s.data.bestBoss then table.insert(unlocks,{name=string.upper(w.name),kind="WEAPON"}) end end
   self.net.Effects:FireClient(p,"reward",{wave=self.wave,name=b.def.name,unlocks=unlocks,credits=reward,damage=s.contribution,seconds=math.floor(os.clock()-(b.startedAt or os.clock())),commendation=math.floor(s.data.bestBoss/5)>commendations,bonus=math.floor(s.data.bestBoss/5)*5})
  end
 end
 self.boss=nil;self.intermission=os.clock()+C.Intermission
end
function Game:SpawnUnit(p,def,mutationRoll)
 local s=self.sessions[p];if not s or self:UnitCount(p)>=C.UnitLimit then return false end
 self.nextUnit+=1;local id=self.nextUnit;local cf=W.PlotFrame(s.plot:GetAttribute("Index"))
 local machine=C.ById[def.machine]
 local pos=(cf*CFrame.new(machine.x,2,machine.z+9)).Position
 local path={
  (cf*CFrame.new(0,2,machine.z+9)).Position,
  (cf*CFrame.new(0,2,-52)).Position,
  (cf*CFrame.new(0,1,-64)).Position,
 }
 if def.prestige then
  pos=cf:PointToWorldSpace(Vector3.new(machine.x,machine.y+1,machine.z-10))
  path={cf:PointToWorldSpace(Vector3.new(machine.x,machine.y+1,86)),cf:PointToWorldSpace(Vector3.new(0,machine.y+1,86)),cf:PointToWorldSpace(Vector3.new(0,5.2,86)),cf:PointToWorldSpace(Vector3.new(12,5.2,86)),cf:PointToWorldSpace(Vector3.new(12,5.2,31)),cf:PointToWorldSpace(Vector3.new(0,2,24)),cf:PointToWorldSpace(Vector3.new(0,2,-52)),cf:PointToWorldSpace(Vector3.new(0,1,-64))}
 end
 local root=Instance.new("Part");root.Name="Unit"..id;root.Size=Vector3.new(1,1,1);root.Transparency=1;root.Anchored=true;root.CanCollide=false;root.CanQuery=false;root.CFrame=CFrame.lookAt(pos,Vector3.new(0,1,0))
 local mutated=(mutationRoll or math.random())<.01;local statMultiplier=mutated and 10 or 1
 local hp=C.UnitHealth(s.data,def)*statMultiplier
 s.data.stats.unitsProduced=math.min(C.MaxValue,s.data.stats.unitsProduced+1)
 if mutated then s.data.stats.mutantsProduced=math.min(C.MaxValue,s.data.stats.mutantsProduced+1);self:Notice(p,"MUTATION • "..C.UnitName(s.data,def).." • 10× COMBAT STATS") end
 root:SetAttribute("Mutated",mutated);root:SetAttribute("Prestige",s.data.prestige)
 root:SetAttribute("Kind",def.id);root:SetAttribute("Owner",p.UserId);root:SetAttribute("Plot",s.plot:GetAttribute("Index"));root:SetAttribute("Health",hp);root:SetAttribute("MaxHealth",hp);root.Parent=self.world.Units
 self.units[id]={id=id,root=root,owner=p,def=def,statMultiplier=statMultiplier,health=hp,pos=pos,path=path,waypoint=1,plot=s.plot:GetAttribute("Index"),lane=(id%7)-3,nextShot=os.clock()+1}
 self.net.Effects:FireAllClients("deploy",{position=pos,kind=def.id})
end
function Game:WipeArenaUnits()
 for id,u in pairs(self.units) do
  -- Check the authoritative position at impact; factory convoys outside the arena survive.
  if Vector3.new(u.pos.X,0,u.pos.Z).Magnitude<=C.ArenaRadius then
   self.net.Effects:FireAllClients("unitDown",{position=u.pos,kind=u.def.id,id=u.root.Name})
   u.root:Destroy();self.units[id]=nil
  end
 end
end
function Game:AttackBoss()
 local b=self.boss;if not b or b.landingUntil then return end
 local now=os.clock()
 if b.pending then
  if now<b.pending.at then return end
  local attack=b.pending;b.pending=nil
  for id,u in pairs(self.units) do
   local hit=false
   for _,zone in ipairs(attack.zones) do if Attacks.Contains(zone,u.pos) then hit=true;break end end
   if hit then
    u.health-=C.BossDamage(self.wave)*(attack.damageMultiplier or 1);u.root:SetAttribute("Health",u.health)
    if u.health<=0 then self.net.Effects:FireAllClients("unitDown",{position=u.pos,kind=u.def.id,id=u.root.Name});u.root:Destroy();self.units[id]=nil end
   end
  end
  for p in pairs(self.sessions) do
   local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
   if r and h then
    for _,zone in ipairs(attack.zones) do
     if Attacks.Contains(zone,r.Position) and (not zone.jumpable or r.Position.Y<9) then
      h:TakeDamage(h.MaxHealth);break
     end
    end
   end
  end
  self.net.Effects:FireAllClients("impact",attack);return
 end
 if now<b.nextAttack then return end
 local transition=b.phaseQueue and table.remove(b.phaseQueue,1)
 if transition then b.stage=transition end
 b.phase=(b.stage or 1)>=3 and "ENRAGED" or (b.stage or 1)==2 and "OVERDRIVE" or "ENGAGED"
 b.sequence=(b.sequence or 0)+1
 local candidates={}
 for _,u in pairs(self.units) do if Vector3.new(u.pos.X,0,u.pos.Z).Magnitude<C.ArenaRadius then table.insert(candidates,u.pos) end end
 for p in pairs(self.sessions) do
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if root and Vector3.new(root.Position.X,0,root.Position.Z).Magnitude<C.ArenaRadius then table.insert(candidates,root.Position) end
 end
 local attack=transition and Attacks.Phase(b.def.attack,transition,b.sequence,candidates) or Attacks.Plan(b.def.attack,b.sequence,candidates,b.phase=="ENRAGED")
 attack.damageMultiplier=attack.damageMultiplier or (b.def.attack=="lance" and ((b.stage or 1)>=3 and 4 or 3) or b.phase=="ENRAGED" and 1.5 or 1)
 if transition then self.net.Effects:FireAllClients("bossPhase",{stage=transition,name=attack.phaseName,color=b.def.color,position=self.world.BossAnchor.Position});for p in pairs(self.sessions) do self:State(p) end end
 local target=candidates[(b.sequence-1)%math.max(1,#candidates)+1]
 if target then self.world.BossAnchor:SetAttribute("FacingYaw",math.atan2(self.world.BossAnchor.Position.X-target.X,self.world.BossAnchor.Position.Z-target.Z)) end
 local center=Vector3.new(self.world.BossAnchor.Position.X,0,self.world.BossAnchor.Position.Z)
 if attack.kind~="barrage" then for _,zone in ipairs(attack.zones) do zone.position+=center end end
 attack.position=center
 attack.at=now+attack.duration;attack.color=b.def.color;b.pending=attack
 b.nextAttack=now+((b.stage or 1)>=3 and 4.8 or (b.stage or 1)==2 and 5.5 or 6.5)
 self.net.Effects:FireAllClients("warning",attack)
 local hintKey=attack.kind=="pulse" and (attack.zones[1].innerRadius and "pulse_outer" or "pulse_inner") or attack.kind
 for p,s in pairs(self.sessions) do if not s.data.hintsSeen[hintKey] and distance(p,Vector3.new(0,3,0))<C.ArenaRadius+15 then
  self.net.Effects:FireClient(p,"attackHint",{kind=hintKey,message=attack.message})
 end end
end
function Game:Step(dt)
 Gatling.Step(self,dt)
 local now=os.clock()
 local boss=self.boss
 if boss and boss.landingUntil and now>=boss.landingUntil then
  self:WipeArenaUnits()
  boss.landingUntil=nil;boss.phase="ENGAGED";self.world.BossAnchor:SetAttribute("LandingAt",nil)
  self.net.Effects:FireAllClients("bossLanding",{position=self.world.BossAnchor.Position,color=boss.def.color})
 end
 if boss and not boss.pending and not boss.landingUntil then
  boss.walkTime=(boss.walkTime or 0)+dt
  local t=boss.walkTime
  local previous=self.world.BossAnchor.Position
  -- A broad circuit stays inside the deck and pauses while attack zones resolve.
  self.world.BossAnchor.Position=Vector3.new(math.sin(t*.14)*34,1,math.sin(t*.28)*22)
  local direction=self.world.BossAnchor.Position-previous
  if direction.Magnitude>.001 then self.world.BossAnchor:SetAttribute("FacingYaw",math.atan2(-direction.X,-direction.Z)) end
  boss.stepDistance=(boss.stepDistance or 0)+(self.world.BossAnchor.Position-previous).Magnitude
  if boss.stepDistance>5 then boss.stepDistance=0;self.net.Effects:FireAllClients("bossStep",{position=self.world.BossAnchor.Position}) end
  self.world.BossAnchor:SetAttribute("PatrolYaw",0)
 end
 for p,s in pairs(self.sessions) do
  if self:Healthy(s) then
   Support.Step(self,p,s)
   local d=s.data
   Shop.WithdrawReserve(d)
   s.coreFlights=s.coreFlights or {}
   local dropped=Production.DeliverCores(d,s.coreFlights,dt,now)
   if dropped>0 then self.net.Effects:FireAllClients("coreDrop",{plot=s.plot:GetAttribute("Index"),machine="intake",count=dropped}) end
   local spawner=s.plot.Built:FindFirstChild("intake")
   if spawner then spawner:SetAttribute("Status",d.pendingCores>0 and "DROPPING CORES" or "RESERVE: "..C.Format(d.materials.cores).." CORES");spawner:SetAttribute("Progress",0) end
   local armyCount=self:UnitCount(p)
   local availableUnits=C.UnitsFor(d)
   for unitIndex=#availableUnits,1,-1 do
    local def=availableUnits[unitIndex]
    if armyCount<C.UnitLimit and C.UnitUnlocked(d,def) and d.machines[def.machine] and d.productionEnabled[def.id]~=false then
     local complete,started=Production.Advance(d,def.id,Production.UnitRecipe(def),dt,C.BuildTime(d,def))
     if started then self.net.Effects:FireAllClients("feed",{plot=s.plot:GetAttribute("Index"),machine=def.machine,inputs=def.materials}) end
     if complete then self:SpawnUnit(p,def);armyCount+=1 end
    end
   end
  end
 end

 for _,u in pairs(self.units) do
  local planar=Vector3.new(u.pos.X,0,u.pos.Z);local range=u.def.range+((u.id*.61803398875)%1)*10
  local baseAngle=(u.plot-1)*math.pi/2
  local angle=baseAngle+((u.id*.754877666)%1-.5)*1.2
  local bossCenter=Vector3.new(self.world.BossAnchor.Position.X,0,self.world.BossAnchor.Position.Z)
  local formation=bossCenter+Vector3.new(math.sin(angle)*range,0,math.cos(angle)*range)
  if formation.Magnitude>C.ArenaRadius-5 then formation=formation.Unit*(C.ArenaRadius-5) end
  local target=planar.Magnitude>C.ArenaRadius+6 and Vector3.new(math.sin(baseAngle)*(C.ArenaRadius+2),0,math.cos(baseAngle)*(C.ArenaRadius+2)) or formation
  local elevated=u.def.prestige and u.waypoint<=#u.path
  local origin=elevated and u.pos or planar
  if u.waypoint<=#u.path then
   local point=u.path[u.waypoint];target=elevated and point or Vector3.new(point.X,0,point.Z)
   if (target-origin).Magnitude<.4 then u.waypoint+=1 end
  end
  local delta=target-origin
  if delta.Magnitude>.3 then
   local new=origin+delta.Unit*math.min(u.def.speed*dt,delta.Magnitude)
   u.pos=elevated and new or Vector3.new(new.X,u.waypoint<=2 and 2 or 1,new.Z)
   local facing=Vector3.new(delta.X,0,delta.Z);if facing.Magnitude<.01 then facing=u.root.CFrame.LookVector end
   u.root.CFrame=CFrame.lookAt(u.pos,u.pos+facing);u.root:SetAttribute("Moving",true)
  else u.root:SetAttribute("Moving",false);u.root.CFrame=CFrame.lookAt(u.pos,self.world.BossAnchor.Position) end
 if u.def.heal and u.waypoint>#u.path and (planar-bossCenter).Magnitude<=range+1 and now>=u.nextShot then
  u.nextShot=now+u.def.interval
  local target;local missing=0
  for _,ally in pairs(self.units) do
   local lost=ally.root:GetAttribute("MaxHealth")-ally.health
   if ally~=u and lost>missing and (ally.pos-u.pos).Magnitude<30 then target=ally;missing=lost end
  end
  if target then
   target.health=math.min(target.root:GetAttribute("MaxHealth"),target.health+C.UnitHeal(self.sessions[u.owner].data,u.def)*(u.statMultiplier or 1))
   target.root:SetAttribute("Health",target.health)
   self.net.Effects:FireAllClients("repair",{from=u.pos+Vector3.new(0,4,0),to=target.pos+Vector3.new(0,3,0)})
  end
 elseif self.boss and not self.boss.landingUntil and u.waypoint>#u.path and (planar-bossCenter).Magnitude<=range+1 and now>=u.nextShot then
   u.nextShot=now+u.def.interval
   local s=self.sessions[u.owner]
   if s then
    local impact=self.world.BossAnchor.Position+Vector3.new(math.random(-7,7),math.random(23,39),0)*C.BossScale(self.wave)
    self.net.Effects:FireAllClients("shot",{from=u.pos+Vector3.new(0,u.def.id=="mech" and 8 or 3,0),to=impact,kind=u.def.id,owner=u.owner.UserId})
    self:Damage(u.owner,C.UnitDamage(s.data,u.def)*(u.statMultiplier or 1),u.def.damageType,impact)
   end
  end
 end
 local burning=self.boss
 if burning and burning.burns then
  for owner,burn in pairs(burning.burns) do
   if now>=burn.next then
    burn.next=now+1;burn.remaining-=1
    if self.boss==burning then self:Damage(owner,burn.damage,"thermal",self.world.BossAnchor.Position+Vector3.new(0,29*C.BossScale(self.wave),0),true) end
    if burn.remaining<=0 then burning.burns[owner]=nil end
   end
  end
 end
 if self.boss then self:AttackBoss() elseif now>=self.intermission then self:SpawnBoss() end
 for _,node in ipairs(self.world.SalvageFields:GetChildren()) do
  local at=node:GetAttribute("ReadyAt")
  if at and now>=at then node:SetAttribute("Charges",C.Salvage[node:GetAttribute("ResourceKind") or "credits"].charges);node:SetAttribute("ReadyAt",nil);node.CreditCore.ProximityPrompt.Enabled=true
   self:UpdateCache(node)
   for _,v in ipairs(node:GetChildren()) do if v.Name=="CreditBlock" then v.Transparency=0 end end
  end
 end
end
function Game:Start()
 Players.PlayerAdded:Connect(function(p) self:AddPlayer(p) end)
 Players.PlayerRemoving:Connect(function(p) self:RemovePlayer(p) end)
 for _,p in ipairs(Players:GetPlayers()) do task.spawn(function() self:AddPlayer(p) end) end
 task.spawn(function()
  local previous=os.clock()
  while not self.shuttingDown do
   task.wait(.1);local now=os.clock();self:Step(math.min(.3,now-previous));previous=now
  end
 end)
 task.spawn(function() while not self.shuttingDown do task.wait(.5);for p in pairs(self.sessions) do self:State(p) end end end)
 task.spawn(function() while not self.shuttingDown do task.wait(45);for p in pairs(self.sessions) do task.spawn(function() self:Save(p,false) end) end end end)
 game:BindToClose(function()
  self.shuttingDown=true;local pending=0
  for p,s in pairs(self.sessions) do s.closing=true;pending+=1;task.spawn(function() self:Save(p,true);pending-=1 end) end
  local deadline=os.clock()+25;while pending>0 and os.clock()<deadline do task.wait(.1) end
 end)
end
return Game
