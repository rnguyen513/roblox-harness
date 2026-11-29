local world=workspace.Battlefield;local checks={}
local function check(name,value) assert(value,name);table.insert(checks,name) end
world:SetAttribute('CycleEpoch',workspace:GetServerTimeNow()-204);task.wait(.5)
check('dark midnight keeps shadows',game.Lighting.ClockTime<.2 and game.Lighting.Ambient.R<60/255 and game.Lighting.GlobalShadows)
local lights={};for _,o in ipairs(workspace.LocalPresentation:GetDescendants()) do if o:IsA('Light') and o.Name:find('Boss') then table.insert(lights,o) end end
check('eight tower spotlights active',#lights==8)
for _,light in ipairs(lights) do check(light.Name..' enabled',light.Enabled and light.Range==60 and not light.Shadows) end
local aircraft=workspace.LocalPresentation:FindFirstChild('AC130');local planes={};for _,o in ipairs(workspace.LocalPresentation:GetChildren()) do if o.Name:find('AC') or o.Name:find('Gunship') then table.insert(planes,o) end end
check('one permanent orbiting aircraft',#planes==1);local air=planes[1];local airBefore=air:GetPivot().Position
local before=lights[1].Parent.Position;task.wait(1)
check('inactive aircraft moves', (air:GetPivot().Position-airBefore).Magnitude>1)
check('lighting follows patrol',(lights[1].Parent.Position-before).Magnitude>.1)
world:SetAttribute('CycleEpoch',workspace:GetServerTimeNow()-564);task.wait(.4)
check('daytime shadows retained',game.Lighting.ClockTime>12 and game.Lighting.ClockTime<12.2 and game.Lighting.GlobalShadows)
local icons=0;for _,o in ipairs(game.Players.LocalPlayer.PlayerGui.BattleHUD:GetDescendants()) do if o:IsA('ViewportFrame') and o.Name=='Illustration' then icons+=1;check('illustration camera exists '..icons,o.CurrentCamera~=nil) end end
check('all main buttons and weapon rows illustrated',icons==17)
check('launcher display uses cylindrical tube',world.Factories.Factory1.CommandCenter.Display_rocket.LaunchTube.Shape==Enum.PartType.Cylinder)
world:SetAttribute('CycleEpoch',workspace:GetServerTimeNow()-204)
return {passed=true,checks=checks,count=#checks,icons=icons}
