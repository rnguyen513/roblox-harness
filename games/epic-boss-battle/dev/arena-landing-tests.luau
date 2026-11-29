local Game=require(game.ServerScriptService.EpicBossBattleServer.Game)
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
local effects={};local roots={};local units={}
local positions={Vector3.new(0,1,0),Vector3.new(C.ArenaRadius,100,0),Vector3.new(-C.ArenaRadius,1,0),Vector3.new(0,1,-C.ArenaRadius),Vector3.new(C.ArenaRadius+.01,1,0),Vector3.new(-140,1,140),Vector3.new(0,1,C.ArenaRadius+.01)}
for id,pos in ipairs(positions) do
 local root=Instance.new('Part');root.Name='Unit'..id;root.Parent=game.ServerStorage;roots[id]=root
 units[id]={pos=pos,root=root,health=1e12,def={id=id==2 and 'repair' or 'mech'}}
end
local fake=setmetatable({units=units,net={Effects={FireAllClients=function(_,kind,data) table.insert(effects,{kind=kind,data=data}) end}}},Game)
fake:WipeArenaUnits()
for id=1,4 do check('inside or boundary unit removed '..id,units[id]==nil and roots[id].Parent==nil) end
for id=5,7 do check('outside unit keeps health and instance '..id,units[id]~=nil and units[id].health==1e12 and roots[id].Parent~=nil) end
check('death effects sent only for arena casualties',#effects==4)
-- A surviving convoy entering the arena is eligible on the next impact.
units[5].pos=Vector3.new(0,5,0);fake:WipeArenaUnits()
check('uses current position at impact',units[5]==nil and #effects==5)
fake:WipeArenaUnits();check('no repeated effects for removed units',#effects==5)
for _,root in ipairs(roots) do root:Destroy() end
return {passed=true,count=#checks,checks=checks}
