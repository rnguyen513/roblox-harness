local P=require(game.ServerScriptService.EpicBossBattleServer.ProfileStore)
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local H=game:GetService('HttpService')
local function copy(x) return x and H:JSONDecode(H:JSONEncode(x)) end
local data={};local now=1000;local failures=0;local committedError=false;local writes=0
local store={}
function store:UpdateAsync(key,fn)
 writes+=1
 if failures>0 then failures-=1;error('transient unavailable') end
 local value=fn(copy(data[key]))
 if value then data[key]=copy(value) end
 if committedError then committedError=false;error('write committed but response lost') end
 return copy(value)
end
local a=P.new(store,'a',function() return now end,function() end)
local b=P.new(store,'b',function() return now end,function() end)
local count=0
local function check(name,condition) assert(condition,name);count+=1 end
local fresh=a:Load('new')
check('new profile defaults',fresh.credits==0 and fresh.ore==nil and fresh.machines.intake and not fresh.machines.barracks)
check('session lock excludes second server',b:Load('new')==nil)
fresh.credits=1234;fresh.materials.cores=89;fresh.machines.mech=true;fresh.upgrades.weapons=4;fresh.bestBoss=12
check('atomic save retains lease',a:Save('new',fresh,false))
check('save releases lease',a:Save('new',fresh,true))
check('release clears local lease',not a:Healthy('new'))
check('released writer cannot save again',not a:Save('new',fresh,true))
now+=86400
local restored=b:Load('new')
check('no offline income or resources',restored.credits==1234 and restored.materials.cores==89)
check('upgrades and boss unlocks persist',restored.upgrades.weapons==4 and restored.bestBoss==12)
check('existing factory purchases migrate to achievement stats',P.Normalize({machines={command=true}}).stats.machinesBought==7)
check('dependencies repaired',restored.machines.intake and restored.machines.reactor and restored.machines.mech)
check('lock expires after crash',a:Load('new')==nil)
now+=P.LeaseSeconds+1
local takeover=a:Load('new')
check('expired lock reclaimed',takeover~=nil)
restored.credits=999999
check('stale session cannot overwrite',not b:Save('new',restored,true) and data.new.credits==1234)
check('current session remains healthy',a:Healthy('new'))
local bad=P.Normalize({credits=0/0,ore=-10,upgrades={weapons=math.huge,armor=999,production='injected'},machines={unknown=true},bestBoss='bad'})
check('nonfinite and negative values sanitized',bad.credits==0 and bad.ore==nil and bad.upgrades.weapons==0)
check('upgrade limits enforced',bad.upgrades.armor==20 and bad.upgrades.production==0)
check('unknown definitions dropped',not bad.machines.unknown and bad.bestBoss==0)
failures=2
check('transient load retries',a:Load('retry')~=nil)
committedError=true
local ambiguous=a:Load('ambiguous')
check('ambiguous load does not reset profile',ambiguous and ambiguous.credits==0)
ambiguous.credits=555;committedError=true
check('ambiguous release succeeds idempotently',a:Save('ambiguous',ambiguous,true) and data.ambiguous.credits==555 and data.ambiguous.lock==nil)
failures=4
check('failed load does not create profile',a:Load('offline')==nil and data.offline==nil)
now+=P.LeaseSeconds+1
check('expired writer loses permission',not a:Save('new',takeover,false))
local solo=C.BossHealth(5,100);local team=C.BossHealth(5,400)
check('cooperation improves time to kill',team<solo*4 and team>solo)
check('later bosses grow stronger',C.BossHealth(6,100)>solo)
local old=C.Power(P.Normalize(nil));local stronger=P.Normalize({machines={vehicle=true},upgrades={weapons=3}})
check('factory upgrades increase power',C.Power(stronger)>old)
local partial=P.Normalize({schema=3,jobs={rifle=true,heavy=true},processing={rifle=2.75,heavy=.35},settings={sound=false,reducedMotion=true},productionEnabled={rifle=false}})
local packed=P.Pack(partial,now)
check('fractional manufacturing progress survives save',packed.processing.rifle==2.75 and packed.processing.heavy==.35)
check('preferences and production choices survive save',packed.settings.sound==false and packed.settings.reducedMotion and packed.productionEnabled.rifle==false)
print('Profile, economy and scaling checks passed: '..count)
return true
