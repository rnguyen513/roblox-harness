local player=game.Players.LocalPlayer
local A=require(player.PlayerScripts.EpicBossBattleClient.Audio)
local checks={};local function check(name,value) assert(value,name);table.insert(checks,name) end
local loaded={}
for _,key in ipairs({'roar','growl','snarl','laugh'}) do
 local s=Instance.new('Sound');s.SoundId=A.Sounds[key];s.Parent=workspace;game.ContentProvider:PreloadAsync({s})
 check(key..' audio loads',s.IsLoaded and s.TimeLength>0);loaded[key]={id=s.SoundId,seconds=s.TimeLength};s:Destroy()
end
local effects=Instance.new('Folder',workspace);local anchor=Instance.new('Part');anchor.Position=player.Character.HumanoidRootPart.Position;anchor:SetAttribute('Alive',true)
local world={Effects=effects,Factories=workspace.Battlefield.Factories,BossAnchor=anchor}
local hud={data={profile={settings={sound=true}}}};local a=A.new(hud,world);a:Step()
local voices={}
for kind=1,4 do
 anchor:SetAttribute('Wave',kind)
 local s=a:BossVoice('phase',anchor.Position);check('boss '..kind..' has spatial processed voice',s and s.Name=='BossVocal' and s.RollOffMaxDistance>=460 and s:FindFirstChildOfClass('ReverbSoundEffect') and s:FindFirstChildOfClass('EqualizerSoundEffect'))
 voices[kind]=s.PlaybackSpeed
 check('boss '..kind..' uses proper vocal',s.SoundId==(kind==4 and A.Sounds.laugh or A.Sounds.roar))
 check('boss '..kind..' does not overlap voices',#effects:GetChildren()==1)
 check('boss '..kind..' throttles repeated growls',a:BossVoice('attack',anchor.Position)==nil and #effects:GetChildren()==1)
end
check('all bosses have distinct registers',voices[1]~=voices[2] and voices[2]~=voices[3] and voices[3]~=voices[4])
hud.data.profile.settings.sound=false;a:Step();check('sound setting mutes boss voice group',a.group.Volume==0 and a.bossGroup.Volume==0 and a:BossVoice('defeat',anchor.Position)==nil)
for _,entry in ipairs(a.loops) do entry.sound:Destroy() end
a.group:Destroy();a.bossGroup:Destroy();effects:Destroy();anchor:Destroy()
local layout=player.PlayerGui.BattleHUD.Layout
for _,name in ipairs({'BossPanel','Resources','Orders','Dock','FireSupport','CommanderHealth','GatlingControl'}) do
 local panel=layout[name];local stroke=panel:FindFirstChildOfClass('UIStroke');check(name..' has no background box',panel.BackgroundTransparency==1 and (not stroke or stroke.Transparency==1))
end
return {passed=true,count=#checks,checks=checks,loaded=loaded}
