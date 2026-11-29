local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore);local F=require(game.ServerScriptService.EpicBossBattleServer.Production)
local q=game.ServerScriptService.EpicBossBattleServer.StudioQA;local p=game.Players:GetPlayers()[1];local c=p.Character;local plot=workspace.Battlefield.Factories['Factory'..p:GetAttribute('Plot')]
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local off={};for _,u in ipairs(C.Units) do off[u.id]=false end
local function fixture(d) d.productionEnabled=d.productionEnabled or off;d.tutorialSeen=true;q:Invoke('fixture',p,d) end
local function snap() return q:Invoke('snapshot',p) end
q:Invoke('removeArmy',p);fixture({bestBoss=15,machines={command=true},materials={cores=10000},upgrades={production=20}})
q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600});c:PivotTo(plot.HomeSpawn.CFrame+Vector3.new(0,3,0));c.HumanoidRootPart.Anchored=true
for i=1,40 do q:Invoke('spawnUnit',p,'rifle') end
check('40 deployed units survive above both original caps',q:Invoke('inspect',p).army==40)
local enabled=table.clone(off);enabled.rifle=true;fixture({bestBoss=15,machines={command=true},materials={cores=10000},upgrades={production=20},productionEnabled=enabled})
task.wait(3)
check('actual production continues above 40 units',q:Invoke('inspect',p).army>40)
check('uncapped production still consumes cores',snap().materials.cores<10000)
check('production reports full at the new fifty-unit cap',F.Status(snap(),50,{rifle=50}).rifle.status=='ARMY FULL')
q:Invoke('removeArmy',p)
fixture({bestBoss=11,machines={artillery=true}});q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600})
check('nuclear strike requires boss twelve clear',not q:Invoke('support',p,'nuke'))
fixture({bestBoss=12});check('nuclear strike requires railgun works',not q:Invoke('support',p,'nuke'))
fixture({bestBoss=12,machines={artillery=true},credits=10000})
c:PivotTo(plot.UpgradeTerminal.CFrame+Vector3.new(0,3,0));check('nuke upgrade buys at command terminal',q:Invoke('supportUpgrade',p,'nuke') and snap().supportLevels.nuke==1 and snap().credits==8200)
c:PivotTo(CFrame.new(20,5,65));q:Invoke('configureBoss',p,{kind=1,health=1e12,delay=600,damageScale=C.BattleDamageMultiplier(7)})
local before=snap().credits;check('nuke activates from arena',q:Invoke('support',p,'nuke'))
check('nuke cannot bypass cooldown',not q:Invoke('support',p,'nuke'))
task.wait(7)
local damage=1e12-q:Invoke('inspect',p).boss.health
local expected=math.floor(C.SupportDamage(snap(),'nuke')*C.BattleDamageMultiplier(7)*1.25)
check('nuclear strike applies one scaled explosive hit',math.abs(damage-expected)<=1)
check('nuke earns one hit reward',snap().credits==before+C.HitCredits(q:Invoke('inspect',p).wave))
local restored=P.Normalize(P.Pack(snap(),os.time()));check('nuke upgrade and cooldown persist',restored.supportLevels.nuke==1 and restored.supportReadyAt.nuke>workspace:GetServerTimeNow()+130)
q:Invoke('configureBoss',p,{kind=1,health=1000000,delay=600,damageScale=3.7})
check('scaled crit applied once',q:Invoke('typedDamage',p,{amount=100,kind='kinetic',critical=true})==592)
check('burn scaling applied once without crit',q:Invoke('typedDamage',p,{amount=100,kind='thermal',tick=true,critical=true})==370)
check('all four bomber paths pass over release target', (C.BomberFrame(4,4,Vector3.zero).Position-Vector3.new(0,170,0)).Magnitude<.01)
return {passed=true,count=#checks,checks=checks,nuclearDamage=damage}
