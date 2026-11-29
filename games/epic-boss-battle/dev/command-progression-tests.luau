local Shared=game.ReplicatedStorage.EpicBossBattle
local C=require(Shared.Config)
local P=require(Shared.Progression)
local Profiles=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local W=require(Shared.World)
local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
local player=game.Players:GetPlayers()[1]
assert(player and player:GetAttribute("SessionOnly"),"Use isolated Studio session")
local checks={}
local function check(name,value) assert(value,name);table.insert(checks,name) end
local d=Profiles.Normalize(nil)
local day=21000*86400
P.Login(d,day);check("First login starts day one",d.daily.streak==1)
check("Daily claim grants exactly once",P.ClaimDaily(d,day) and d.credits==250 and not P.ClaimDaily(d,day+10))
P.Login(d,day+120);check("Same day rejoin cannot extend streak",d.daily.streak==1)
P.Login(d,day+86400);check("Next UTC day extends streak",d.daily.streak==2 and P.Daily(d,day+86400).reward==400)
P.Login(d,day+3*86400);check("Missed calendar day resets streak",d.daily.streak==1 and d.daily.bestStreak==2)
P.Login(d,day);check("Clock rollback cannot grant old rewards",d.daily.lastLoginDay==21003 and not P.ClaimDaily(d,day))
d.damage=1000000;P.Earn(d);check("Achievements earned from lifetime damage",d.achievements.damage_1m=="earned")
check("Achievement reward exactly once",P.ClaimAchievement(d,"damage_1m") and not P.ClaimAchievement(d,"damage_1m") and not P.ClaimAchievement(d,"injected"))
d.prestige=3;d.upgrades.armor=35;d.unitLevels.rifle=25;d.weaponLevels.rifle=25;d.supportLevels.turret=25
d.stats.mutantsProduced=3;local restored=Profiles.Normalize(Profiles.Pack(d,day))
check("All category caps increase five per prestige",C.MaxLevel(d,"engineering")==35 and C.MaxLevel(d)==25)
check("Elevated levels and permanent rewards roundtrip",restored.upgrades.armor==35 and restored.unitLevels.rifle==25 and restored.weaponLevels.rifle==25 and restored.supportLevels.turret==25 and restored.achievements.damage_1m=="claimed" and restored.daily.bestStreak==2 and restored.stats.mutantsProduced==3)
local normal=Profiles.Normalize(nil);local boosted=Profiles.Normalize({prestige=2})
check("Prestige compounds damage",math.abs(C.PersonalDamage(boosted,"rifle")/C.PersonalDamage(normal,"rifle")-2.25)<.001)
check("Prestige does not inflate its own boss health",C.Power(normal)==C.Power(boosted))
local special,rank=C.Specialty({prestige=7},"elite_7");check("Later prestiges unlock new specialty marks",special.name=="Arc Strider Mk 2" and rank==2)
local full=Profiles.Normalize({doubleDamage=true,receiptJournal={paid={productId=3717534205}},credits=1e10,bestBoss=15,bossKills=61,damage=123456,settings={sound=false,reducedMotion=true},tutorialSeen=true})
for _,m in ipairs(C.Machines) do full.machines[m.id]=true end
for id in pairs(full.upgrades) do full.upgrades[id]=C.MaxLevel(full,"engineering") end
for _,levels in ipairs({full.weaponLevels,full.unitLevels,full.supportLevels}) do for id in pairs(levels) do levels[id]=C.MaxLevel(full) end end
P.Login(full,os.time());full.achievements.first_hit="claimed";full.stats.unitsProduced=112
check("All-max profile eligible",P.Requirements(full).ready)
for _,levels in ipairs({full.upgrades,full.weaponLevels,full.unitLevels,full.supportLevels}) do local id=next(levels);levels[id]-=1;check("Every upgrade group gates prestige: "..id,not P.Requirements(full).ready);levels[id]+=1 end
local plot=workspace.Battlefield.Factories["Factory"..player:GetAttribute("Plot")]
qa:Invoke("fixture",player,full);qa:Invoke("removeArmy",player)
qa:Invoke("mutant",player,"rifle")
local root=workspace.Battlefield.Units:GetChildren()[1]
check("Mutation has ten times health",root:GetAttribute("Mutated") and root:GetAttribute("MaxHealth")==C.UnitHealth(full,C.UnitById.rifle)*10)
check("Mutation production counters increment",qa:Invoke("snapshot",player).stats.mutantsProduced==1)
player.Character:PivotTo(W.PlotFrame(plot:GetAttribute("Index"))*CFrame.new(0,5,-80))
check("Prestige blocked away from master terminal",not qa:Invoke("prestige",player))
check("Remote upgrades blocked away from master terminal",not qa:Invoke("weaponUpgrade",player,"rifle"))
player.Character:PivotTo(plot.HomeSpawn.CFrame*CFrame.new(0,4,0))
check("Front spawn within terminal interaction reach",(player.Character.HumanoidRootPart.Position-plot.UpgradeTerminal.Position).Magnitude<13)
check("Prestige succeeds at master terminal",qa:Invoke("prestige",player))
local fresh=qa:Invoke("snapshot",player)
check("Prestige resets complete factory economy",fresh.credits==0 and fresh.bestBoss==0 and fresh.machines.intake and not fresh.machines.barracks and fresh.upgrades.weapons==0 and fresh.unitLevels.rifle==0 and fresh.weaponLevels.rifle==0 and fresh.supportLevels.turret==0 and fresh.materials.cores==0 and fresh.pendingCores==0 and next(fresh.jobs)==nil)
check("Prestige preserves paid boost and receipt deduplication",fresh.doubleDamage and fresh.receiptJournal.paid.productId==3717534205)
check("Prestige preserves permanent rewards and records",fresh.prestige==1 and fresh.bossKills==61 and fresh.damage==123456 and fresh.achievements.first_hit=="claimed" and fresh.daily.streak==1 and not fresh.settings.sound and fresh.settings.reducedMotion and fresh.stats.unitsProduced==113)
check("Prestige clears deployed army",qa:Invoke("inspect",player).army==0)
check("Prestige immediately raises new caps",C.MaxLevel(fresh)==15 and C.MaxLevel(fresh,"engineering")==25)
check("Repeated prestige cannot replay reset",not qa:Invoke("prestige",player))
check("Leaderboard reports lifetime records",player.leaderstats.Prestige.Value==1 and player.leaderstats.Bosses.Value==61)
check("Only one interactive upgrade terminal",#plot.CommandTerminals:GetChildren()==0 and plot.UpgradeTerminal:FindFirstChildOfClass("ProximityPrompt")~=nil)
-- Verify new caps through all server purchase paths, not only normalization.
local increased=Profiles.Normalize({prestige=1,bestBoss=15,credits=1e10,machines={command=true},tutorialSeen=true})
increased.weaponLevels.rifle=10;increased.unitLevels.rifle=10;increased.supportLevels.turret=10;increased.upgrades.weapons=20
qa:Invoke("fixture",player,increased)
check("Weapon can upgrade beyond old cap",qa:Invoke("weaponUpgrade",player,"rifle"))
check("Unit can upgrade beyond old cap",qa:Invoke("unitUpgrade",player,"rifle"))
check("Support can upgrade beyond old cap",qa:Invoke("supportUpgrade",player,"turret"))
check("Engineering can upgrade beyond old cap",qa:Invoke("upgrade",player,"weapons"))
local current=qa:Invoke("snapshot",player)
check("Server purchased elevated levels",current.weaponLevels.rifle==11 and current.unitLevels.rifle==11 and current.supportLevels.turret==11 and current.upgrades.weapons==21)
qa:Invoke("removeArmy",player)
qa:Invoke("fixture",player,{credits=10000,machines={barracks=true},tutorialSeen=true})
qa:Invoke("spawnWithRoll",player,{id="rifle",roll=.01});qa:Invoke("spawnWithRoll",player,{id="rifle",roll=.009999})
local mutants=0;local mutated
for _,u in ipairs(workspace.Battlefield.Units:GetChildren()) do if u:GetAttribute("Mutated") then mutants+=1;mutated=u end end
check("One-percent mutation boundary",mutants==1 and qa:Invoke("inspect",player).army==2)
task.wait(.35)
check("Mutant training upgrade succeeds",qa:Invoke("unitUpgrade",player,"rifle"))
check("Mutant retains tenfold HP through training",math.abs(mutated:GetAttribute("MaxHealth")-65*1.15*10)<.001)
check("Mutant armor upgrade succeeds",qa:Invoke("upgrade",player,"armor"))
check("Mutant retains tenfold HP through engineering",math.abs(mutated:GetAttribute("MaxHealth")-65*1.15*1.25*10)<.001)
qa:Invoke("removeArmy",player);qa:Invoke("fixture",player,{tutorialSeen=true})
print(game.HttpService:JSONEncode({passed=true,count=#checks,checks=checks}))
return {passed=true,count=#checks,checks=checks}
