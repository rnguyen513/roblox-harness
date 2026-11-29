local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local qa=game.ServerScriptService.EpicBossBattleServer.StudioQA
local p=game.Players:GetPlayers()[1];local checks={}
local function check(name,v) assert(v,name);table.insert(checks,name) end
local function snap() return qa:Invoke('snapshot',p) end
local disabled={};for _,u in ipairs(C.Units) do disabled[u.id]=false end
local function fixture(data)
 data.schema=3;data.tutorialSeen=true;data.productionEnabled=disabled
 qa:Invoke('fixture',p,data);qa:Invoke('removeArmy',p)
end
local plot=workspace.Battlefield.Factories['Factory'..p:GetAttribute('Plot')]
local cf=W.PlotFrame(p:GetAttribute('Plot'))
local c=p.Character;local root=c.HumanoidRootPart;root.Anchored=true
c:PivotTo(cf*CFrame.new(-35,5,35))
qa:Invoke('spawnBoss',p);qa:Invoke('configureBoss',p,{kind=1,health=1000000,delay=120})
fixture({})
check('new revision retains existing reset namespace',C.ProfileStoreName=='EpicBossBattle_FusionReset_20261008')
check('starter arsenal contains only rifle',snap().weapon=='rifle' and snap().weaponLevels.rifle==0 and snap().supportReadyAt.turret==0)
check('unbuilt turret rejected',not qa:Invoke('support',p,'turret'))
check('unknown support rejected',not qa:Invoke('support',p,'injected'))
check('malformed support rejected',not qa:Invoke('support',p,{id='turret'}))
check('boss-locked personal weapon rejected',not qa:Invoke('weapon',p,'rocket'))
fixture({bestBoss=15,machines={command=true},credits=10000})
check('five visible support mounts',#plot.FireSupport:GetChildren()==5)
local other=(p:GetAttribute('Plot')%4)+1;c:PivotTo(W.PlotFrame(other)*CFrame.new(0,5,0))
check('support can activate from anywhere',qa:Invoke('support',p,'turret'))
fixture({bestBoss=15,machines={command=true},credits=10000})
c:PivotTo(cf*CFrame.new(-35,5,35))
local before=snap().credits
for _,def in ipairs(C.SupportAbilities) do
 check(def.id..' activates from factory',qa:Invoke('support',p,def.id))
 check(def.id..' duplicate activation rejected',not qa:Invoke('support',p,def.id))
end
local deadline=os.clock()+20
repeat task.wait(.2) until snap().credits>=before+106*C.HitCredits(qa:Invoke("inspect",p).wave) or os.clock()>deadline
check('106 support hits earn wave-scaled credits',snap().credits==before+106*C.HitCredits(qa:Invoke("inspect",p).wave))
check('support damage conserves scaled hit cores',snap().pendingCores+snap().materials.cores==math.floor(106*C.HitCredits(qa:Invoke('inspect',p).wave)/10))
check('support damages shared boss',qa:Invoke('inspect',p).boss.health<1000000)
local packed=P.Pack(snap(),os.time());local restored=P.Normalize(packed)
check('all cooldowns survive save and rejoin',restored.supportReadyAt.turret>workspace:GetServerTimeNow() and restored.supportReadyAt.missiles>workspace:GetServerTimeNow() and restored.supportReadyAt.ion>workspace:GetServerTimeNow())
fixture(restored);check('rejoining cannot reset support cooldown',not qa:Invoke('support',p,'turret'))
-- Casts target their original boss and never spill into its successor.
fixture({bestBoss=15,machines={command=true}})
check('missile cast accepted for old boss',qa:Invoke('support',p,'missiles'))
qa:Invoke('spawnBoss',p);qa:Invoke('configureBoss',p,{kind=1,health=1000000,delay=120})
task.wait(2)
check('old missiles cannot damage new boss',qa:Invoke('inspect',p).boss.health==1000000 and snap().credits==0)
-- Weapon upgrade authority and selection persistence.
fixture({bestBoss=5,credits=10000})
c:PivotTo(CFrame.new(workspace.Battlefield.BossAnchor.Position+Vector3.new(0,15,55)));check('personal upgrade requires own armory',not qa:Invoke('weaponUpgrade',p,'rifle'))
c:PivotTo(plot.UpgradeTerminal.CFrame+Vector3.new(0,3,4))
local oldDamage=C.PersonalDamage(snap(),'rifle')
check('rifle upgrade purchased',qa:Invoke('weaponUpgrade',p,'rifle'))
check('rifle upgrade charges correct credits',snap().credits==9900 and snap().weaponLevels.rifle==1)
check('rifle upgrade affects rifle alone',C.PersonalDamage(snap(),'rifle')>oldDamage and snap().weaponLevels.rocket==0 and snap().weaponLevels.ion==0)
check('rocket unlock selects physical launcher',qa:Invoke('weapon',p,'rocket') and c:FindFirstChild('Rocket Launcher')~=nil)
local roundtrip=P.Normalize(P.Pack(snap(),os.time()))
check('selected weapon and levels survive rejoin',roundtrip.weapon=='rocket' and roundtrip.weaponLevels.rifle==1)
c:PivotTo(CFrame.new(workspace.Battlefield.BossAnchor.Position+Vector3.new(0,15,55)));task.wait(.35)
local credits=snap().credits
check('rocket fires within its range',qa:Invoke('fire',p))
check('rocket fire rate enforced',not qa:Invoke('fire',p))
check('switch to rifle succeeds',qa:Invoke('weapon',p,'rifle'))
check('switching cannot bypass prior weapon cooldown',not qa:Invoke('fire',p))
task.wait(.8);check('rocket impact pays once',snap().credits==credits+C.HitCredits(qa:Invoke("inspect",p).wave))
-- Boss movement is authoritative and attack warnings use its held position.
qa:Invoke('configureBoss',p,{kind=1,delay=120})
local start=workspace.Battlefield.BossAnchor.Position;task.wait(1.5)
local moved=workspace.Battlefield.BossAnchor.Position
check('boss patrol moves across arena', (moved-start).Magnitude>2 and Vector3.new(moved.X,0,moved.Z).Magnitude<=41)
local attack=qa:Invoke('attack',p);local center=Vector3.new(moved.X,0,moved.Z)
check('slam telegraph follows boss position',(attack.zones[1].position-center).Magnitude<.3)
local held=workspace.Battlefield.BossAnchor.Position;task.wait(.5)
check('boss holds position during warning',(workspace.Battlefield.BossAnchor.Position-held).Magnitude<.01)
qa:Invoke('configureBoss',p,{kind=1,delay=120})
local ruins=workspace.Battlefield.Arena.WarzoneRuins;local vehicles=0;local structures=0
for _,item in ipairs(ruins:GetChildren()) do if string.find(item.Name,'WreckedVehicle') then vehicles+=1 elseif string.find(item.Name,'CollapsedStructure') then structures+=1 end end
check('eight wrecked cars and four ruined structures',vehicles==8 and structures==4)
check('front gate lettering removed',not plot.Infrastructure:FindFirstChild('ExteriorDeploymentSign') and not plot.DeploymentArch:FindFirstChild('Sign'))
local malformed=P.Normalize({bestBoss=0,weapon='ion',weaponLevels={rifle=math.huge,rocket=-50,ion=300},supportReadyAt={turret=0/0}})
check('arsenal profile fields sanitized',malformed.weapon=='rifle' and malformed.weaponLevels.rifle==0 and malformed.weaponLevels.rocket==0 and malformed.weaponLevels.ion==10 and malformed.supportReadyAt.turret==0)
return {passed=true,checks=checks,count=#checks,version=C.Version}
