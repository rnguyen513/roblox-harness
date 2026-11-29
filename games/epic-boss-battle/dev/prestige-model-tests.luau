local shared=game.ReplicatedStorage.EpicBossBattle
local M=require(shared.Models);local C=require(shared.Config);local Energy=require(shared.PrestigeEnergy)
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
local folder=Instance.new('Folder');folder.Name='ModelTest';folder.Parent=workspace
local templates={};local bounds={}
for i=1,12 do
 local def=C.UnitById['elite_'..i]
 local model=M.Unit(folder,def.id,def.color,i)
 local assembly=model:FindFirstChild('EliteArmorAssembly')
 check('Detailed template used at prestige '..i,assembly~=nil and model:GetAttribute('PolishedTemplate')~=nil)
 local meshes=0;local textures=0;local badPhysics=0;local scripts=0
 for _,item in ipairs(model:GetDescendants()) do
  if item:IsA('MeshPart') then meshes+=1;local surface=item:FindFirstChildOfClass('SurfaceAppearance');if item.TextureID~='' or surface and surface.ColorMap~='' then textures+=1 end end
  if item:IsA('BasePart') and (not item.Anchored or item.CanCollide or item.CanQuery) then badPhysics+=1 end
  if item:IsA('LuaSourceContainer') then scripts+=1 end
 end
 check('Textured visual-only geometry '..i,meshes>0 and meshes==textures and badPhysics==0 and scripts==0)
 local cf,size=assembly:GetBoundingBox()
 check('Fits elite deployment envelope '..i,size.X<=15.01 and size.Y<=13.01 and size.Z<=18.01 and cf.Position.Y-size.Y/2>=-.01)
 check('Muzzle and prestige effects retained '..i,model.Muzzle and model.PrestigeEnergy and model.Muzzle.PrestigeAura and model.Muzzle.ReactorTrail)
 Energy.Pulse(model,1,true,true);check('Reduced motion respected '..i,not model.Muzzle.PrestigeAura.Enabled and not model.Muzzle.ReactorTrail.Enabled)
 Energy.Pulse(model,1,false,false);check('Distant effect culling respected '..i,not model.Muzzle.PrestigeAura.Enabled and not model.Muzzle.PrestigeReactorLight.Enabled)
 Energy.Pulse(model,1,false,true);check('Nearby effects restored '..i,model.Muzzle.PrestigeAura.Enabled and model.Muzzle.PrestigeReactorLight.Enabled)
 if i<=6 then check('Distinct archetype '..i,not templates[model:GetAttribute('PolishedTemplate')]);templates[model:GetAttribute('PolishedTemplate')]=true;bounds[i]={name=def.name,size=tostring(size),meshParts=meshes} end
 local mutated=M.Unit(folder,def.id,def.color,i,true);local _,normalSize=model:GetBoundingBox();local _,mutantSize=mutated:GetBoundingBox()
 check('Mutation doubles model and preserves aura '..i,math.abs(mutantSize.Y/normalSize.Y-2)<.01 and mutated:FindFirstChild('MutationAura',true)~=nil)
 model:Destroy();mutated:Destroy()
end
folder:Destroy()
return {passed=true,count=#checks,checks=checks,bounds=bounds}
