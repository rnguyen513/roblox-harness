local p=game.Players.LocalPlayer;local checks={};local function check(n,v) assert(v,n);table.insert(checks,n) end
local fires,flares,lights,fill=0,0,0,0
for _,o in ipairs(workspace.Battlefield:GetDescendants()) do
 if o.Name=='BurningEngine' then fires+=1 end
 if o.Name=='RoadFlare' then flares+=1 end
 if o.Name=='WarzoneGlow' and o:IsA('Light') then lights+=1;check('warm light stays local '..lights,o.Range<=26 and o.Enabled) end
 if o.Name=='FloorFill' and o:IsA('Light') then fill+=1;check('modest downward floor fill '..fill,math.abs(o.Brightness-2.2)<.001 and o.Face==Enum.NormalId.Bottom) end
end
check('four burning wrecks and eight flares',fires==4 and flares==8 and lights==12 and fill==4)
local Audio=require(p.PlayerScripts.EpicBossBattleClient.Audio)
local effects=Instance.new('Folder',workspace)
local world={Effects=effects,Factories=workspace.Battlefield.Factories,BossAnchor=workspace.Battlefield.BossAnchor}
local hud={data={profile={settings={sound=true}}}};local a=Audio.new(hud,world);a:Step()
local s=a:BossCue(world.BossAnchor.Position,Audio.Sounds.blast,.9,.8,360)
check('boss cue reaches commander',s~=nil)
check('boss cues have their own louder bus',s.SoundGroup==a.bossGroup and a.bossGroup.Volume==1 and math.abs(a.group.Volume-.7)<.001)
check('boss attenuation carries across arena',s.RollOffMinDistance==140 and s.RollOffMaxDistance>=460 and s.RollOffMode==Enum.RollOffMode.Linear)
game.ContentProvider:PreloadAsync({s});s:Play();task.wait(.1)
check('boss impact loads and plays',s.IsLoaded and s.IsPlaying and s.TimeLength>0)
for i=1,52 do a:OneShot(p.Character.HumanoidRootPart.Position,Audio.Sounds.shot,.01,1,165) end
check('ordinary weapon voices cannot evict boss audio',s.Parent~=nil and s.IsPlaying)
hud.data.profile.settings.sound=false;a:Step();check('sound toggle mutes both buses',a.group.Volume==0 and a.bossGroup.Volume==0)
for _,entry in ipairs(a.loops) do entry.sound:Destroy() end
a.group:Destroy();a.bossGroup:Destroy();effects:Destroy()
return {passed=true,count=#checks,checks=checks}
