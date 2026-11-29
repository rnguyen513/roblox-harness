local P=require(game.ServerScriptService.PrismServer.ProfileStore)
local C=require(game.ReplicatedStorage.Prism.Config)
local H=game.HttpService
local count=0
for _,prestige in ipairs({0,1,2,3,9,99,100}) do
 local saved;local now=100000
 local store={};function store:UpdateAsync(_,fn) local v=fn(saved and H:JSONDecode(H:JSONEncode(saved)));if v then saved=v end;return v end
 local a=P.new(store,'A',function() return now end,function() end);local d=a:Load('test');d.count=1;d.prestige=prestige;d.cash=100;d.hosted=11
 assert(a:Save('test',d,true));now+=3600
 local b=P.new(store,'B',function() return now end,function() end);local back,why,receipt=b:Load('test')
 local expected=math.floor(C.Income(1,prestige)*(prestige+1)*36)
 assert(not why and receipt.amount==expected,'Offline rate '..prestige..' got '..receipt.amount..' expected '..expected)
 assert(back.cash==100+expected and back.hosted==11);assert(math.abs(receipt.rate-C.Income(1,prestige)*(prestige+1)/100)<1e-6)
 local repeated=b:Load('test');assert(repeated.cash==back.cash,'Duplicate offline credit')
 count+=1
end
print('[Prism offline] '..count..' prestige levels verified; 1% base + 1 percentage point per prestige; saved welcomes restored.')
return true
