local C = {}
C.Version = "prism-5.3"
C.MaxGuests = 12
function C.OfflineMultiplier(prestige) return (1+math.max(0,math.floor(prestige or 0)))*.01 end
C.MaxCash = 1e15
C.LuxuryNames = {"Signature", "Gilded", "Platinum", "Royal Prism"}
C.StartCash = 250
C.HostCooldown = 8
C.ActivityDuration = 240
C.MasteryThresholds = {100,350,800}
C.Colors = {Gold=Color3.fromRGB(255,204,112), Teal=Color3.fromRGB(71,235,214), Pink=Color3.fromRGB(255,92,185), Violet=Color3.fromRGB(156,124,255), Dark=Color3.fromRGB(20,24,44), Cream=Color3.fromRGB(223,219,209)}
C.StyleNames={"Jade","Rose","Amethyst","Champagne"}
C.StyleColors={C.Colors.Teal,C.Colors.Pink,C.Colors.Violet,C.Colors.Gold}
-- Longer resort progression: early wins, then 2½–7 minute passive purchase intervals.
-- Activities and concierge service provide a steady active-play bonus.
C.Items = {
 {id="slots",name="Aurora Arcade",kind="slots",income=5,color="Teal",desc="Precision cabinets in the jewel-lit arcade salon."},
 {id="velvet",name="Velvet Arcade",kind="slots",income=9,color="Pink",desc="A color-sequence challenge in the west salon."},
 {id="blackjack",name="Twenty-One Salon",kind="cards",income=18,color="Teal",desc="A card-combination puzzle at a velvet table."},
 {id="roulette",name="Roulette Atelier",kind="roulette",income=32,color="Pink",desc="A display wheel and a precision instrument challenge."},
 {id="carpet",name="Royal Promenade",kind="carpet",income=48,color="Gold",desc="A jewel-toned carpet and sculpted palms."},
 {id="poker",name="Card Club",kind="cards",income=72,color="Violet",desc="Identify the pattern in a visible five-card hand."},
 {id="craps",name="Emerald Dice Salon",kind="craps",income=115,color="Teal",desc="Choose a visible pair of dice with the exact sum."},
 {id="bar",name="The Citrus Bar",kind="bar",income=175,color="Gold",desc="Fresh mocktails beneath a luminous canopy."},
 {id="baccarat",name="Nine Gallery",kind="cards",income=260,color="Gold",desc="Alternating-color solitaire in the upper card gallery."},
 {id="lounge",name="Velvet Lounge",kind="lounge",income=380,color="Pink",desc="Curved seating, orchids and warm light."},
 {id="diamond",name="Diamond Arcade",kind="slots",income=550,color="Violet",desc="An advanced precision showcase upstairs."},
 {id="columns",name="Palace Colonnade",kind="columns",income=800,color="Gold",desc="Grand columns and illuminated cornices."},
 {id="fountain",name="Crystal Fountain",kind="fountain",income=1150,color="Teal",desc="A sparkling centerpiece for the atrium."},
 {id="stage",name="Starlight Stage",kind="stage",income=1650,color="Pink",desc="A glowing stage with a grand piano."},
 {id="vip",name="VIP Sky Lounge",kind="vip",income=2400,color="Violet",desc="An intimate lounge overlooking the grand atrium."},
 {id="chandelier",name="Prism Chandelier",kind="chandelier",income=3400,color="Gold",desc="A floating constellation of cut crystal."},
 {id="garden",name="Moonlight Gardens",kind="garden",income=4800,color="Teal",desc="A tranquil conservatory with a flowing water puzzle."},
 {id="penthouse",name="Private Reserve",kind="penthouse",income=6800,color="Gold",desc="Your luxurious upstairs reading and card room."},
 {id="marquee",name="Palace Marquee",kind="marquee",income=9600,color="Pink",desc="Put your palace's name in lights."},
 {id="crown",name="The Prism Crown",kind="crown",income=14000,color="Gold",desc="Five-star status. An icon on the boulevard."},
}
local layout=require(script.Parent.Layout)
local waits={0,150,150,170,180,190,200,210,220,230,240,250,260,280,300,320,340,360,380,420}
local total=0
for i,item in ipairs(C.Items) do
 local place=layout.Places[item.id]
 item.x=place.x;item.y=place.y or 0;item.z=place.z;item.zone=place.zone
 item.cost=i==1 and 300 or math.ceil(total*waits[i]/50)*50
 total+=item.income
end
C.ById={}; for i,item in ipairs(C.Items) do item.index=i; C.ById[item.id]=item end
function C.Income(count,prestige)
 local total=0;for i=1,math.clamp(count,0,#C.Items) do total+=C.Items[i].income end
 return math.floor(total*(1+prestige*.25))
end
function C.Luxury(prestige) return math.min(4,1+prestige) end
function C.Money(n)
 if n>=1e12 then return string.format("$%.2fT",n/1e12) elseif n>=1e9 then return string.format("$%.2fB",n/1e9) elseif n>=1e6 then return string.format("$%.2fM",n/1e6) elseif n>=1e3 then return string.format("$%.1fK",n/1e3) else return "$"..tostring(math.floor(n)) end
end
function C.Rank(count)
 if count>=20 then return "FIVE-STAR PALACE" elseif count>=15 then return "ICONIC RESORT" elseif count>=10 then return "GRAND CASINO" elseif count>=5 then return "BOUTIQUE CASINO" else return "RISING STAR" end
end
return C
