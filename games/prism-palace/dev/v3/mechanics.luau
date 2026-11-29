local RS=game.ReplicatedStorage
local G=require(RS.Prism.Activities)
local C=require(RS.Prism.Config)
local P=require(game.ServerScriptService.PrismServer.ProfileStore)
local function cards(values,suits) local t={};for i,v in ipairs(values) do t[i]={rank=v,suit=suits and suits[i] or (i-1)%4+1} end;return t end
assert(G.Total21(cards({14,14,9}))==21,'multiple aces')
assert(G.Total21(cards({14,10,10}))==21,'hard ace')
assert(G.Total21(cards({14,6}))==17,'soft ace')
assert(G.CanStack({rank=14,suit=1},{rank=2,suit=2}),'ace below a red two')
assert(not G.CanStack({rank=13,suit=2},{rank=14,suit=1}),'ace is the bottom of a tableau')
assert(G.Total21(cards({13,14}))==21,'face card and ace')
local cases={
 {{2,4,7,10,13},nil,'HIGH CARD'},{{7,7,2,10,13},nil,'ONE PAIR'},{{5,5,9,9,13},nil,'TWO PAIR'},
 {{6,6,6,3,12},nil,'THREE OF A KIND'},{{5,6,7,8,9},nil,'STRAIGHT'},{{14,2,3,4,5},nil,'STRAIGHT'},
 {{2,4,7,10,13},{2,2,2,2,2},'FLUSH'},{{4,4,4,11,11},{1,2,3,1,2},'FULL HOUSE'},
 {{8,8,8,8,3},nil,'FOUR OF A KIND'},{{8,9,10,11,12},{2,2,2,2,2},'STRAIGHT FLUSH'},
}
for _,v in ipairs(cases) do assert(G.Pattern(cards(v[1],v[2]))==v[3],v[3]) end
local generated=0
for seed=1,40 do
 for _,id in ipairs({'blackjack','poker','baccarat','craps','columns','slots','bar','crown','stage'}) do
  local ch=G.Make(id,seed,seed%4);local public=G.Public(ch)
  assert(#ch.rounds>=9)
  for i,r in ipairs(ch.rounds) do
   assert(public.rounds[i].answer==nil,'answer leaked to client')
   if r.kind=='twentyone' then
    local valid=0
    for _,card in ipairs(r.options) do local hand=table.clone(r.hand);table.insert(hand,card);if G.Total21(hand)==21 then valid+=1 end end
    assert(valid==1,'21 puzzle must have exactly one solution')
   elseif r.kind=='solitaire' then
    local valid=0;for _,card in ipairs(r.options) do if G.CanStack(card,r.top) then valid+=1 end end
    assert(valid==1,'solitaire has exactly one legal move')
   elseif r.kind=='patterns' then assert(r.options[r.answer]==G.Pattern(r.hand),'hand category mismatch')
   elseif r.kind=='dice' then local valid=0;for _,pair in ipairs(r.options) do if pair.a+pair.b==r.target then valid+=1 end end;assert(valid==1,'dice puzzle ambiguity') end
   generated+=1
  end
 end
end
local old=P.Normalize({schema=2,cash=765432,count=9,prestige=2,mastery={slots=3,blackjack=2},goals={welcome=true},theme=4})
assert(old.cash==765432 and old.count==9 and old.prestige==2 and old.theme==4,'migration lost progress')
assert(old.mastery.slots==3 and old.masteryXP.slots>=800 and old.masteryXP.blackjack>=350,'legacy mastery lost')
assert(old.goals.welcome,'legacy goal lost')
local seconds=0
for i=2,#C.Items do assert(C.Items[i].cost>C.Items[i-1].cost);seconds+=C.Items[i].cost/C.Income(i-1,0) end
assert(seconds>4000 and seconds<7000,'progression pacing out of target band')
assert(C.OfflineMultiplier==.25)
print('[Prism v3 mechanics] '..game.HttpService:JSONEncode({generatedRounds=generated,cardCases=#cases,passivePurchaseSeconds=seconds,legacyMigration=true,publicAnswersHidden=true}))
return true
