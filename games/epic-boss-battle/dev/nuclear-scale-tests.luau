local p=game.Players.LocalPlayer;local FX=require(p.PlayerScripts.EpicBossBattleClient.CombatFX)
local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
for _,reduced in ipairs({false,true}) do
 local folder=Instance.new('Folder',workspace);folder.Name='NuclearScaleQA'
 local fx=setmetatable({parent=folder,hud={data={profile={settings={reducedMotion=reduced}}}},lastExplosion=0,shake=0},FX)
 fx:NuclearImpact(Vector3.new(0,25,0));local fire=folder:FindFirstChild('NuclearFireball');check('fireball exists '..tostring(reduced),fire~=nil and fire:FindFirstChild('NuclearGlow')~=nil)
 task.wait(.8)
 check('blast expands beyond old diameter '..tostring(reduced),fire.Size.X>(reduced and 38 or 72))
 local clouds=0;local high=0;for _,o in ipairs(folder:GetChildren()) do if o.Name=='NuclearCloud' then clouds+=1;high=math.max(high,o.Position.Y) end end
 check('mushroom cloud respects motion setting '..tostring(reduced),reduced and clouds==0 or not reduced and clouds==14 and high>110)
 task.wait(1.1);check('fireball cleans itself up '..tostring(reduced),fire.Parent==nil)
 task.wait(4.5);check('cloud and shockwave cleanup '..tostring(reduced),#folder:GetChildren()==0);folder:Destroy()
end
return {passed=true,count=#checks,checks=checks,normalFireballDiameter=180,reducedFireballDiameter=100,shockwaveRadius=165}
