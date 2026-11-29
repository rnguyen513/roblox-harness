local P=require(game.ServerScriptService.PrismServer.ProfileStore)
local C=require(game.ReplicatedStorage.Prism.Config)
local Http=game:GetService("HttpService")
local function clone(v) return v and Http:JSONDecode(Http:JSONEncode(v)) or nil end
local now=100000
local data={};local calls=0;local failures=0;local ambiguous=false
local store={}
function store:UpdateAsync(key,fn)
 calls+=1
 if failures>0 then failures-=1;error("simulated transient network error") end
 local value=fn(clone(data[key]))
 if value~=nil then data[key]=clone(value) end
 if ambiguous then ambiguous=false;error("simulated lost acknowledgement after committed write") end
 return clone(value)
end
local checks={}
local function check(name,truth) assert(truth,name);table.insert(checks,name) end
local function session(id) return P.new(store,id,function() return now end,function() end) end
local a=session("A")
local fresh,why,receipt=a:Load("new")
check("new profiles start at $250 without offline credit",fresh.cash==250 and receipt.amount==0 and not why)
check("exclusive active lease blocks a second server",select(2,session("B"):Load("new"))=="locked")
fresh.cash=120;fresh.count=1;fresh.theme=4;fresh.mastery.slots=3;fresh.goals.firstgame=true;fresh.rounds=1
check("save and release succeeds",a:Save("new",fresh,true))
check("record stores progress and no active lease",data.new.cash==120 and data.new.count==1 and not data.new.lock)
now+=3600
local b=session("B");local back,_,idle=b:Load("new")
check("one hour offline earns exactly 1 percent of $5/sec",idle.amount==180 and back.cash==300 and idle.seconds==3600)
check("mastery and goals survive a new session",back.mastery.slots==3 and back.goals.firstgame and back.rounds==1)
check("house style persists across sessions",back.theme==4)
local twice=b:Load("new")
check("repeated load cannot double-credit away income",twice.cash==300)
check("stale session cannot overwrite current owner",not a:Save("new",fresh,false) and data.new.cash==300)
back.cash=5000;back.prestige=1
check("checkpoint refreshes lease",b:Save("new",back,false))
check("checkpoint leaves lease held",data.new.lock.owner=="B")
now+=40
check("lease is healthy before expiry",b:Healthy("new"))
check("release writes latest cash",b:Save("new",back,true))
now+=100
local c=session("C");local crowned,_,away=c:Load("new")
check("prestige is included in offline rate with final integer rounding",away.amount==12 and crowned.cash==5012 and C.Income(1,1)==6)
c:Save("new",crowned,true)
data.legacy={cash=222,count=3,prestige=2,hosted=10}
local migrated,_,oldReceipt=session("legacy"):Load("legacy")
check("legacy v1 profiles migrate without invented time away",migrated.cash==222 and oldReceipt.amount==0 and migrated.schema==4)
data.future={cash=80,count=1,lastSeen=now+500}
local future,_,futureReceipt=session("future"):Load("future")
check("clock rollback grants no negative income",future.cash==80 and futureReceipt.amount==0)
data.corrupt={cash="bad",count=999,prestige=-3,mastery={slots=99,poker=-2}}
local safe=session("safe"):Load("corrupt")
check("corrupt fields are sanitized",safe.cash==250 and safe.count==20 and safe.prestige==0 and safe.mastery.slots==3 and safe.mastery.poker==0)
data.retry={cash=100,count=1,lastSeen=now-100}
failures=2
local retry=session("retry");local retried,_,retryReceipt=retry:Load("retry")
check("transient load failures retry without data loss",retried.cash==105 and retryReceipt.amount==5)
retry:Save("retry",retried,true)
data.ambiguous={cash=500,count=1,lastSeen=now-80};ambiguous=true
local amb,_,ambReceipt=session("amb"):Load("ambiguous")
check("ambiguous committed load credits offline income exactly once",amb.cash==504 and ambReceipt.amount==4 and data.ambiguous.cash==504)
local releaseSession=session("release-retry");local releaseData=releaseSession:Load("release-retry")
releaseData.cash=777;ambiguous=true
check("ambiguous committed release is idempotent",releaseSession:Save("release-retry",releaseData,true) and data["release-retry"].cash==777 and data["release-retry"].lock==nil)
check("released writer stays released after a retry",not releaseSession:Save("release-retry",releaseData,false))
data.expired={cash=100,count=1,lastSeen=now-200,lock={owner="dead-server",expires=now-1}}
local recovered=session("recovery"):Load("expired")
check("expired crashed-server lease can be recovered",recovered.cash==110 and data.expired.lock.owner=="recovery")
local dead=session("dead");local dd=dead:Load("dead");now+=181
check("expired local lease is unhealthy",not dead:Healthy("dead"))
check("expired writer cannot save",not dead:Save("dead",dd,false))
failures=4;local nilData,errorKind=session("outage"):Load("outage")
check("persistent service outage fails closed without overwriting",nilData==nil and errorKind=="unavailable" and data.outage==nil)
print("[Prism persistence] "..Http:JSONEncode({passed=#checks,checks=checks,storeCalls=calls}));return #checks==25
