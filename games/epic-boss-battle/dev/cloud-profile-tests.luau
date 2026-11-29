-- Uses an isolated QA namespace and a unique key, never a player's live profile.
assert(game:GetService("RunService"):IsStudio(),"QA runs in Studio only")
assert(game.GameId~=0 and game.PlaceId~=0,"publish the separate private experience first")
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local Http=game:GetService("HttpService")
local store=game:GetService("DataStoreService"):GetDataStore("EpicBossBattle_QA_v1")
local key="roundtrip_"..Http:GenerateGUID(false)
local a=P.new(store,"qa-a-"..key)
local b=P.new(store,"qa-b-"..key)
local checks={}
local function check(name,condition) assert(condition,name);table.insert(checks,name) end
local ok,err=pcall(function()
 local d,why,detail=a:Load(key)
 assert(d,"cloud load failed: "..tostring(why).." / "..tostring(detail))
 check("fresh cloud profile",d.credits==0 and d.materials.cores==0 and d.bossKills==0)
 local denied,reason=b:Load(key)
 check("second writer excluded",denied==nil and reason=="locked")
 d.doubleDamage=true;d.receiptJournal={qa_receipt={productId=3717534205}};d.paidCreditReserve=75
 d.prestige=4;d.daily={lastLoginDay=21000,lastClaimDay=21000,streak=7,bestStreak=12};d.achievements={first_hit="claimed",mutant="earned"};d.stats={unitsProduced=1234,mutantsProduced=12,cachesCollected=45,machinesBought=9}
 d.credits=7351;d.materials={cores=87};d.pendingCores=9;d.coreCreditRemainder=4;d.hintsSeen={shockwave=true,lance=true}
 d.machines.command=true;d.upgrades={weapons=4,armor=3,production=2}
 d.unitLevels={rifle=2,heavy=3,tank=4,drone=1,mech=5,rail=6};d.supportLevels={turret=3,missiles=2,ion=4,air=5,nuke=3};d.weapon="ion";d.weaponLevels={rifle=3,rocket=2,ion=4};d.supportReadyAt={turret=os.time()+30,missiles=os.time()+50,ion=os.time()+75,air=os.time()+100,nuke=os.time()+150}
 d.upgrades.armor=40;d.unitLevels.rail=30;d.weaponLevels.ion=30;d.supportLevels.nuke=30
 d.machines.prestige_1=true;d.machines.prestige_4=true;d.unitLevels.elite_4=13;d.productionEnabled.elite_1=false
 d.bestBoss=17;d.bossKills=12;d.damage=91234;d.tutorialSeen=true
 d.jobs={rifle=true,heavy=true,elite_4=true};d.processing.elite_4=2.5;d.processing.rifle=2.75;d.processing.heavy=.35
 d.productionEnabled.rifle=false;d.settings={sound=false,reducedMotion=true}
 check("hints packed",P.Pack(d,os.time()).hintsSeen.shockwave)
 check("cloud autosave",a:Save(key,d,false))
 check("cloud release",a:Save(key,d,true))
 local restored,loadWhy=b:Load(key);assert(restored,tostring(loadWhy))
 check("Paid entitlement and receipt journal persist",restored.doubleDamage and restored.receiptJournal.qa_receipt.productId==3717534205 and restored.paidCreditReserve==75)
 check("credits and resource restoration",restored.credits==7351 and restored.materials.cores==87 and restored.pendingCores==9 and restored.coreCreditRemainder==4)
 check("New prestige station and unique-unit progress restored",restored.machines.prestige_1 and restored.machines.prestige_4 and restored.unitLevels.elite_4==13 and restored.productionEnabled.elite_1==false and restored.jobs.elite_4 and restored.processing.elite_4==2.5)
 check("complete factory restoration",restored.machines.intake and restored.machines.reactor and restored.machines.mech and restored.machines.command)
 check("upgrade restoration",restored.upgrades.weapons==4 and restored.upgrades.armor==40 and restored.upgrades.production==2)
 check("unlock and combat record restoration",restored.bestBoss==17 and restored.bossKills==12 and restored.damage==91234)
 check("fractional manufacturing restoration",restored.processing.rifle==2.75 and restored.processing.heavy==.35 and restored.jobs.rifle and restored.jobs.heavy)
 check("settings and choices restoration",restored.productionEnabled.rifle==false and restored.settings.sound==false and restored.settings.reducedMotion and restored.tutorialSeen)
 check("personal arsenal restored",restored.weapon=="ion" and restored.weaponLevels.rifle==3 and restored.weaponLevels.rocket==2 and restored.weaponLevels.ion==30)
 check("support cooldowns restored",restored.supportReadyAt.turret==d.supportReadyAt.turret and restored.supportReadyAt.missiles==d.supportReadyAt.missiles and restored.supportReadyAt.ion==d.supportReadyAt.ion and restored.supportReadyAt.air==d.supportReadyAt.air)
 check("individual unit upgrades restored",restored.unitLevels.rifle==2 and restored.unitLevels.heavy==3 and restored.unitLevels.tank==4 and restored.unitLevels.drone==1 and restored.unitLevels.mech==5 and restored.unitLevels.rail==30)
 check("support upgrades restored",restored.supportLevels.turret==3 and restored.supportLevels.missiles==2 and restored.supportLevels.ion==4 and restored.supportLevels.air==5)
 check("nuclear strike level and cooldown restored",restored.supportLevels.nuke==30 and restored.supportReadyAt.nuke==d.supportReadyAt.nuke)
 check("one-time hints restored",restored.hintsSeen.shockwave and restored.hintsSeen.lance and not restored.hintsSeen.barrage)
 check("prestige and increased caps restored",restored.prestige==4 and restored.upgrades.armor==40 and restored.unitLevels.rail==30)
 check("login streak and claimed date restored",restored.daily.lastLoginDay==21000 and restored.daily.lastClaimDay==21000 and restored.daily.streak==7 and restored.daily.bestStreak==12)
 check("achievements and lifetime production restored",restored.achievements.first_hit=="claimed" and restored.achievements.mutant=="earned" and restored.stats.unitsProduced==1234 and restored.stats.mutantsProduced==12)
 check("released session cannot overwrite",not a:Save(key,d,false))
 check("restored session releases",b:Save(key,restored,true))
end)
-- This key was created by this test and contains no player data.
local cleaned,cleanupError=pcall(function() store:RemoveAsync(key) end)
local result={passed=ok,checks=checks,cleaned=cleaned,placeId=game.PlaceId,universeId=game.GameId,namespace="EpicBossBattle_QA_v1",error=not ok and tostring(err) or nil,cleanupError=not cleaned and tostring(cleanupError) or nil}
print(Http:JSONEncode(result))
assert(ok,tostring(err));assert(cleaned,tostring(cleanupError))
return result
