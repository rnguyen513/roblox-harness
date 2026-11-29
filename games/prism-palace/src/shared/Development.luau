-- Persistent, physical construction and optional furnishing catalogue.
local D={}
D.Structures={
 {id='foundation',name='Palace foundations',cost=0,requires=nil,count=0,pos=Vector3.new(0,2,48),desc='Lay the stepped marble footprint and open guest services.'},
 {id='walls',name='Glass facade & walls',cost=650,requires='foundation',count=1,pos=Vector3.new(20,2,43),desc='Enclose your first salons in glass, velvet and stone.'},
 {id='office',name='Owner office & vault',cost=1500,requires='walls',count=2,pos=Vector3.new(-55,2,15),desc='Build your private operations suite and secure vault.'},
 {id='floor2',name='Second floor gallery',cost=12000,requires='walls',count=8,pos=Vector3.new(40,2,26),desc='A mezzanine overlooking the grand atrium.'},
 {id='stairs2',name='Grand staircase',cost=6500,requires='floor2',count=8,pos=Vector3.new(52,2,24),desc='Walk upstairs to your second-floor attractions.'},
 {id='floor3',name='Third floor salons',cost=110000,requires='stairs2',count=14,pos=Vector3.new(40,21,-28),desc='A full new level for sky lounges and optional furnishings.'},
 {id='stairs3',name='Sky salon staircase',cost=60000,requires='floor3',count=14,pos=Vector3.new(35,21,-25),desc='Connect the gallery to the sky salons.'},
 {id='floor4',name='Fourth floor penthouse',cost=360000,requires='stairs3',count=17,pos=Vector3.new(40,45,26),desc='Your private reserve and crown ceremony level.'},
 {id='stairs4',name='Penthouse staircase',cost=180000,requires='floor4',count=17,pos=Vector3.new(52,45,25),desc='Complete the walkable four-floor palace.'},
 {id='roof',name='Palace rooftop & cornice',cost=250000,requires='stairs4',count=17,pos=Vector3.new(40,65,-28),desc='Finish the skyline silhouette with an illuminated crown roof.'},
 {id='elevator',name='Panoramic express lift',cost=220000,requires='stairs4',count=17,pos=Vector3.new(0,2,-56),desc='A glass lift with floor selection at every landing.'},
 {id='forecourt',name='Arrival garden & canopy',cost=4200,requires='walls',count=4,pos=Vector3.new(-20,2,60),desc='Landscape your entrance with colorful planters and lights.'},
}
D.Decorations={}
local kinds={
 {'orchids','Orchid arrangement',700}, {'sculpture','Prism sculpture',1800}, {'seating','Velvet conversation set',2400},
 {'lamp','Jewel floor lantern',900}, {'planter','Botanical planter',1200}, {'art','Gallery art display',2600},
 {'seating','Champagne reading nook',3200}, {'sculpture','Celestial mobile',3400}, {'orchids','Moonlight flowers',1700},
 {'lamp','Aurora light column',2100}, {'planter','Sculpted topiary',2800}, {'art','Founder collection',4400},
}
local positions={Vector3.new(-51,0,5),Vector3.new(-51,0,-15),Vector3.new(-50,0,-61),Vector3.new(-34,0,-65),Vector3.new(-10,0,-65),Vector3.new(39,0,-65),Vector3.new(51,0,-57),Vector3.new(57,0,-45),Vector3.new(-56,0,19),Vector3.new(34,0,26),Vector3.new(5,0,26),Vector3.new(-20,0,26)}
for floor=1,4 do
 for i,k in ipairs(kinds) do
  -- Mezzanine has a U footprint: its furnishings stay on the west/rear galleries.
  local pos=positions[i]
  if floor==2 then pos=({Vector3.new(-59,0,15),Vector3.new(-59,0,2),Vector3.new(-58,0,-12),Vector3.new(-59,0,-26),Vector3.new(-58,0,-62),Vector3.new(-36,0,-65),Vector3.new(-10,0,-65),Vector3.new(12,0,-65),Vector3.new(35,0,-65),Vector3.new(59,0,-63),Vector3.new(59,0,-30),Vector3.new(-31,0,-39)})[i] end
  local y=({0,19,43,63})[floor]
  table.insert(D.Decorations,{id='decor'..floor..'_'..i,name=k[2]..' · L'..floor,kind=k[1],cost=k[3]*({1,12,80,260})[floor],requires=({'walls','stairs2','stairs3','stairs4'})[floor],floor=floor,pos=pos+Vector3.new(0,y+1.1,0),desc='Optional furnishing. Saved through prestige; restores when this floor is rebuilt.'})
 end
end
-- Larger optional salon ensembles give the two new levels their own social spaces.
for floor=3,4 do
 for i,pos in ipairs({Vector3.new(-26,0,5),Vector3.new(0,0,5),Vector3.new(18,0,5),Vector3.new(-26,0,-23),Vector3.new(0,0,-23),Vector3.new(18,0,-23),Vector3.new(-48,0,5),Vector3.new(-48,0,-23)}) do
  table.insert(D.Decorations,{id='suite'..floor..'_'..i,name=({'Jade conversation salon','Rose tea lounge','Champagne social suite','Prism reading salon'})[(i-1)%4+1]..' · L'..floor,kind='suite',cost=(5500+i*700)*(floor==3 and 80 or 260),requires=floor==3 and 'stairs3' or 'stairs4',floor=floor,pos=pos+Vector3.new(0,(floor==3 and 43 or 63)+1.1,0),desc='Optional furnished salon with sofas, tables, flowers and an inlaid rug.'})
 end
end
D.ById={};D.All={}
for _,list in ipairs({D.Structures,D.Decorations}) do for _,v in ipairs(list) do D.ById[v.id]=v;table.insert(D.All,v) end end
function D.Required(item)
 if item.id=='crown' then return 'roof' end
 local y=item.y or 0
 return y>=63 and 'stairs4' or y>=43 and 'stairs3' or y>=19 and 'stairs2' or item.index>1 and 'walls' or 'foundation'
end
function D.Missing(owned,id)
 local def=D.ById[id];if not def or owned[id] then return nil end
 if def.requires and not owned[def.requires] then return D.Missing(owned,def.requires) end
 return def
end
return D
