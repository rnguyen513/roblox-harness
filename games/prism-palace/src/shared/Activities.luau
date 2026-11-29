-- Free, deterministic skill challenges. No wagers, dealer opponents, random wins or payout odds.
local G={}
G.Definitions={
 slots={mode='circuit',title='Aurora Circuit',hint='Choose the pipe that connects both illuminated ports.',symbol='◆'},
 velvet={mode='memory',title='Velvet Sequence',hint='Watch each phrase, then replay its colors in order.',symbol='♥'},
 blackjack={mode='twentyone',title='Twenty-One Workshop',hint='Choose a card to make exactly 21. Faces count as 10; an ace counts as 1 or 11.',symbol='♠'},
 roulette={mode='timing',title='Atelier Precision',hint='Calibrate the instrument. Stop the marker inside the mint zone.',symbol='◎'},
 carpet={mode='service',title='Royal Arrival',hint='Find the smallest table that fits the arriving party.',symbol='♦'},
 poker={mode='patterns',title='Hand Architect',hint='Read all five visible cards and identify their pattern.',symbol='♣'},
 craps={mode='dice',title='Dice Atelier',hint='Choose the visible pair of dice that matches the target total.',symbol='5'},
 bar={mode='recipe',title='Citrus Service',hint='Follow the order ticket, then time a careful pour.',symbol='◈'},
 baccarat={mode='solitaire',title='Gallery Solitaire',hint='Build down by one rank, alternating red and black cards.',symbol='♦'},
 lounge={mode='service',title='Guest Concierge',hint='Seat each party at the smallest suitable table.',symbol='♥'},
 diamond={mode='timing',title='Diamond Precision',hint='A narrower target and a quicker instrument. Nine careful stops.',symbol='◆'},
 columns={mode='blueprint',title="Architect's Eye",hint='Choose the exact mirror image of the mosaic.',symbol='II'},
 fountain={mode='timing',title='Water Ballet',hint='Synchronize nine water jets with the illuminated target.',symbol='◉'},
 stage={mode='rhythm',title='Starlight Performance',hint='Press the matching key as its note reaches the gold line.',symbol='♫'},
 vip={mode='twentyone',title='Reserve Twenty-One',hint='Complete the visible hands. Aces can count as 1 or 11.',symbol='♠'},
 chandelier={mode='memory',title='Crystal Composer',hint='Recreate five growing phrases of crystal light.',symbol='★'},
 garden={mode='circuit',title='Conservatory Flow',hint='Connect both marked ports to water the conservatory.',symbol='✿'},
 penthouse={mode='solitaire',title='Reserve Solitaire',hint='Choose a legal descending card of the opposite color.',symbol='♦'},
 marquee={mode='circuit',title='Palace Illuminations',hint='Complete the light circuits to illuminate the facade.',symbol='★'},
 crown={mode='memory',title='Crown Ceremony',hint='Recreate six royal phrases. A longer test of memory.',symbol='★'},
}
local ranks={'2','3','4','5','6','7','8','9','10','J','Q','K','A'}
G.Suits={'♠','♥','♣','♦'}
function G.Rank(n) return ranks[n-1] or tostring(n) end
function G.Red(suit) return suit==2 or suit==4 end
function G.CanStack(card,top)
 if top.rank==14 then return false end
 local rank=top.rank==2 and 14 or top.rank-1
 return card.rank==rank and G.Red(card.suit)~=G.Red(top.suit)
end
function G.Total21(cards)
 local total,aces=0,0
 for _,card in ipairs(cards) do if card.rank==14 then total+=11;aces+=1 else total+=math.min(10,card.rank) end end
 while total>21 and aces>0 do total-=10;aces-=1 end
 return total
end
function G.Pattern(cards)
 local counts={};local values={};local flush=true;local first=cards[1].suit
 for _,card in ipairs(cards) do counts[card.rank]=(counts[card.rank] or 0)+1;if card.suit~=first then flush=false end end
 for rank in pairs(counts) do table.insert(values,rank) end;table.sort(values)
 local straight=#values==5 and (values[5]-values[1]==4 or values[1]==2 and values[4]==5 and values[5]==14)
 local pairsN,three,four=0,false,false
 for _,n in pairs(counts) do if n==2 then pairsN+=1 elseif n==3 then three=true elseif n==4 then four=true end end
 if straight and flush then return 'STRAIGHT FLUSH' elseif four then return 'FOUR OF A KIND' elseif three and pairsN>0 then return 'FULL HOUSE' elseif flush then return 'FLUSH' elseif straight then return 'STRAIGHT' elseif three then return 'THREE OF A KIND' elseif pairsN==2 then return 'TWO PAIR' elseif pairsN==1 then return 'ONE PAIR' else return 'HIGH CARD' end
end
local function shuffle(rng,t) for i=#t,2,-1 do local j=rng:NextInteger(1,i);t[i],t[j]=t[j],t[i] end;return t end
local function options(rng,answer,pool)
 local t={answer};local available=table.clone(pool);shuffle(rng,available)
 for _,v in ipairs(available) do if v~=answer and #t<4 then table.insert(t,v) end end
 shuffle(rng,t);return t,table.find(t,answer)
end
function G.Make(id,seed,level)
 local def=G.Definitions[id];if not def then return nil end
 local rng=Random.new(seed);local ch={id=id,mode=def.mode,rounds={}};level=level or 0
 local function add(r) r.kind=r.kind or def.mode;table.insert(ch.rounds,r) end
 if def.mode=='memory' then
  local waves=id=='crown' and 6 or 5
  for wave=1,waves do
   local seq={};for j=1,math.min(8,wave+2+(level>=2 and 1 or 0)) do seq[j]=rng:NextInteger(1,4) end
   for j,value in ipairs(seq) do add({wave=wave,waves=waves,step=j,sequence=seq,answer=value,options={1,2,3,4}}) end
  end
 elseif def.mode=='timing' then
  for i=1,9 do add({target=rng:NextNumber(.24,.76),period=id=='diamond' and 2.9 or 3.8,tolerance=id=='diamond' and .032 or .045}) end
 elseif def.mode=='rhythm' then
  for i=1,16 do add({lane=rng:NextInteger(1,4),beat=1.75+(i%3)*.18,options={1,2,3,4}}) end
 elseif def.mode=='recipe' then
  for wave=1,4 do
   local recipe={};for i=1,4 do recipe[i]=rng:NextInteger(1,4) end
   for j,value in ipairs(recipe) do add({kind='recipe',wave=wave,step=j,recipe=recipe,answer=value,options={'CITRUS','MINT','BERRY','ICE'}}) end
   add({kind='timing',wave=wave,pour=true,target=rng:NextNumber(.35,.65),period=4.5,tolerance=.05})
  end
 else
  local patterns={'HIGH CARD','ONE PAIR','TWO PAIR','THREE OF A KIND','STRAIGHT','FLUSH','FULL HOUSE','FOUR OF A KIND','STRAIGHT FLUSH'}
  local templates={{2,4,7,10,13},{7,7,2,10,13},{5,5,9,9,13},{6,6,6,3,12},{5,6,7,8,9},{2,4,7,10,13},{4,4,4,11,11},{8,8,8,8,3},{8,9,10,11,12}}
  for i=1,9 do
   if def.mode=='twentyone' then
    local a,b=rng:NextInteger(2,10),rng:NextInteger(2,10)
    if a+b<11 then b=11-a end
    if i%3==0 then a=14;b=rng:NextInteger(2,8) end
    if a==10 then a=rng:NextInteger(10,13) end;if b==10 then b=rng:NextInteger(10,13) end
    local hand={{rank=a,suit=rng:NextInteger(1,4)},{rank=b,suit=rng:NextInteger(1,4)}}
    local answer=21-G.Total21(hand);if answer==1 then answer=14 end;local opts,index=options(rng,answer,{2,3,4,5,6,7,8,9,10,14})
    local cards={};for _,rank in ipairs(opts) do table.insert(cards,{rank=rank==10 and rng:NextInteger(10,13) or rank,suit=rng:NextInteger(1,4)}) end
    add({hand=hand,options=cards,answer=index})
   elseif def.mode=='patterns' then
    local pattern=((i+rng:NextInteger(0,8))%9)+1;local hand={}
    for j,rank in ipairs(templates[pattern]) do table.insert(hand,{rank=rank,suit=(pattern==6 or pattern==9) and 2 or (j-1)%4+1}) end
    -- A full house uses distinct suits for its pair as well as its triple.
    if pattern==7 then hand[4].suit=1;hand[5].suit=2 end
    shuffle(rng,hand);local opts,index=options(rng,G.Pattern(hand),patterns)
    add({hand=hand,options=opts,answer=index})
   elseif def.mode=='solitaire' then
    local top={rank=rng:NextInteger(2,13),suit=rng:NextInteger(1,4)}
    local correct={rank=top.rank==2 and 14 or top.rank-1,suit=G.Red(top.suit) and 1 or 2};local opts={correct}
    while #opts<4 do
     local card={rank=rng:NextInteger(2,14),suit=rng:NextInteger(1,4)}
     if not G.CanStack(card,top) then table.insert(opts,card) end
    end
    shuffle(rng,opts);add({top=top,options=opts,answer=table.find(opts,correct),foundation=i})
   elseif def.mode=='dice' then
    local a,b=rng:NextInteger(1,6),rng:NextInteger(1,6);local sum=a+b;local correct={a=a,b=b};local opts={correct};local used={[a..':'..b]=true}
    while #opts<4 do local x,y=rng:NextInteger(1,6),rng:NextInteger(1,6);local key=x..':'..y;if x+y~=sum and not used[key] then used[key]=true;table.insert(opts,{a=x,b=y}) end end
    shuffle(rng,opts);add({target=sum,options=opts,answer=table.find(opts,correct)})
   elseif def.mode=='service' then
    local party=rng:NextInteger(1,8);local sizes={2,4,6,8};local answer=math.ceil(party/2)*2
    local opts,index=options(rng,answer,sizes);add({party=party,options=opts,answer=index,guest=({'PEARL','JADE','RUBY','ONYX'})[(i-1)%4+1]})
   elseif def.mode=='circuit' then
    -- An elbow has two adjacent ports. Choices show the four genuine rotations.
    local answer=rng:NextInteger(1,4);local ports={{'N','E'},{'E','S'},{'S','W'},{'W','N'}}
    local opts={1,2,3,4};shuffle(rng,opts);add({ports=ports[answer],options=opts,answer=table.find(opts,answer),circuit=i})
   elseif def.mode=='blueprint' then
    local pattern={};for n=1,9 do pattern[n]=rng:NextInteger(0,1) end
    if pattern[1]==pattern[3] and pattern[4]==pattern[6] and pattern[7]==pattern[9] then pattern[1]=1-pattern[3] end
    local mirrored={};for row=0,2 do for column=1,3 do mirrored[row*3+column]=pattern[row*3+4-column] end end
    local opts={mirrored};for n=1,3 do local wrong=table.clone(mirrored);wrong[n*2]=1-wrong[n*2];table.insert(opts,wrong) end
    shuffle(rng,opts);add({pattern=pattern,options=opts,answer=table.find(opts,mirrored)})
   end
  end
 end
 return ch
end
function G.Public(ch)
 local result={id=ch.id,mode=ch.mode,rounds={}}
 for _,round in ipairs(ch.rounds) do local r=table.clone(round);r.answer=nil;table.insert(result.rounds,r) end
 return result
end
function G.Length(ch) return #ch.rounds end
function G.ReadyDelay(round)
 if round.kind=='memory' then return #round.sequence*.72+.65 end
 return round.kind=='timing' and 1 or round.kind=='rhythm' and .25 or .7
end
function G.NextStart(ch,index,now,previous)
 local r=ch.rounds[index];local old=ch.rounds[index-1]
 if r and old and r.kind=='memory' and old.kind=='memory' and r.wave==old.wave then return previous end
 return now+.55
end
function G.Position(elapsed,period) return .5-.5*math.cos(math.max(0,elapsed)*math.pi*2/period) end
function G.TimingScore(position,target,tolerance)
 local distance=math.abs(position-target);local width=tolerance or .045
 if distance<=width then return 100 elseif distance<=width*2.3 then return 75 elseif distance<=width*4.2 then return 40 else return 10 end
end
function G.Score(round,choice,at,startAt)
 if round.kind=='timing' then return G.TimingScore(G.Position(at-startAt,round.period),round.target,round.tolerance)
 elseif round.kind=='rhythm' then
  if choice~=round.lane then return 0 end
  local error=math.abs(at-startAt-round.beat)
  return error<=.12 and 100 or error<=.25 and 75 or error<=.48 and 40 or 0
 end
 return choice==round.answer and 100 or 0
end
function G.Stars(score) return score>=85 and 3 or score>=55 and 2 or score>=20 and 1 or 0 end
return G
