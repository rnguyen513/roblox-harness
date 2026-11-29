local C=require(game.ReplicatedStorage.EpicBossBattle.Config);local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
check('first boss starts at seventy percent',math.abs(C.BossScale(1)-.7)<.001)
local previous=0;for wave=1,10 do check('size grows at level '..wave,C.BossScale(wave)>previous);previous=C.BossScale(wave) end
check('full size is capped at level ten',C.BossScale(10)==1 and C.BossScale(1000)==1)
local parent=Instance.new('Folder',workspace)
for i,def in ipairs(C.Bosses) do
 local small=M.Boss(parent,1,def);local full=M.Boss(parent,10,def);local capped=M.Boss(parent,1000,def)
 local _,s=small:GetBoundingBox();local _,f=full:GetBoundingBox();local _,c=capped:GetBoundingBox()
 check('boss '..i..' geometry scales proportionally',(s-f*.7).Magnitude<.1)
 check('boss '..i..' cannot exceed current full size',(c-f).Magnitude<.01)
 small:Destroy();full:Destroy();capped:Destroy()
end
parent:Destroy();return {passed=true,count=#checks,checks=checks}
