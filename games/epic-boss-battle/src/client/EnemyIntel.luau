local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local Intel={};Intel.__index=Intel
local white=Color3.fromRGB(224,236,240);local muted=Color3.fromRGB(157,178,191)
local function text(parent,name,value,x,y,w,h,size,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Text=value;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h)
 t.BackgroundTransparency=1;t.Font=Enum.Font.Gotham;t.TextSize=size;t.TextColor3=color or white;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Top;t.TextWrapped=true;t.Parent=parent;return t
end
function Intel.new(parent)
 local self=setmetatable({},Intel)
 local f=Instance.new("Frame");f.Name="EnemyIntel";f.Size=UDim2.fromOffset(740,516);f.Position=UDim2.fromScale(.5,.5);f.AnchorPoint=Vector2.new(.5,.5);f.BackgroundColor3=Color3.fromRGB(15,22,29);f.BorderSizePixel=0;f.Visible=false;f.Parent=parent;self.frame=f
 local edge=Instance.new("UIStroke");edge.Color=Color3.fromRGB(61,80,94);edge.Parent=f
 text(f,"Eyebrow","UNITED FOUNDRIES  /  ENEMY INTELLIGENCE",22,18,650,18,11,M.Palette.cyan)
 self.name=text(f,"EnemyName","WAR ENGINE DOSSIER",22,46,650,32,25);self.name.Font=Enum.Font.GothamBlack
 self.subtitle=text(f,"Class","AWAITING IDENTIFICATION",22,83,650,20,11,muted)
 local close=Instance.new("TextButton");close.Name="Close";close.Text="×";close.TextSize=25;close.Font=Enum.Font.Gotham;close.TextColor3=white;close.BackgroundTransparency=1;close.Size=UDim2.fromOffset(44,44);close.Position=UDim2.new(1,-52,0,6);close.Parent=f
 close.Activated:Connect(function() f.Visible=false end)
 local view=Instance.new("ViewportFrame");view.Name="WarEnginePreview";view.Size=UDim2.new(.39,-8,1,-174);view.Position=UDim2.fromOffset(22,118);view.BackgroundColor3=Color3.fromRGB(22,32,42);view.BorderSizePixel=0
 view.Ambient=Color3.fromRGB(177,186,205);view.LightColor=Color3.fromRGB(255,221,188);view.LightDirection=Vector3.new(-1,-1,-1);view.Parent=f;self.view=view
 local world=Instance.new("WorldModel");world.Parent=view;self.world=world
 local camera=Instance.new("Camera");camera.FieldOfView=38;camera.Parent=view;view.CurrentCamera=camera;self.camera=camera
 local detail=Instance.new("ScrollingFrame");detail.Name="TacticalNotes";detail.Position=UDim2.new(.43,6,0,118);detail.Size=UDim2.new(.57,-28,1,-174);detail.CanvasSize=UDim2.fromOffset(0,344);detail.BackgroundTransparency=1;detail.BorderSizePixel=0;detail.ScrollBarThickness=3;detail.ScrollBarImageColor3=M.Palette.cyan;detail.Parent=f
 self.weapon=text(detail,"Weapon","",0,2,390,24,15,M.Palette.gold);self.weapon.Font=Enum.Font.GothamBold
 self.threat=text(detail,"Threat","",0,35,390,68,14,white)
 text(detail,"CounterLabel","COMMANDER RESPONSE",0,111,390,20,11,M.Palette.cyan)
 self.counter=text(detail,"Counter","",0,137,390,89,14,white)
 text(detail,"SupportLabel","FACTORY DOCTRINE",0,235,390,20,11,M.Palette.cyan)
 self.support=text(detail,"Support","",0,262,390,82,13,muted)
 for _,item in ipairs(detail:GetChildren()) do if item:IsA("TextLabel") then item.Size=UDim2.new(1,-10,0,item.Size.Y.Offset) end end
 self.footer=text(f,"Footer","",22,478,696,20,11,muted);self.footer.Position=UDim2.new(0,22,1,-38);self.footer.Size=UDim2.new(1,-44,0,24)
 local elapsed=0;local pending=0
 game:GetService("RunService").RenderStepped:Connect(function(dt)
  if not f.Visible or not self.center or self.reducedMotion then return end
  elapsed+=dt;pending+=dt;if pending<.1 then return end;pending=0;self:SetCamera(-.25+math.sin(elapsed*.22)*.28)
 end)
 return self
end
function Intel:SetCamera(angle)
 self.camera.CFrame=CFrame.lookAt(self.center+Vector3.new(math.sin(angle)*self.distance,self.height*.05,-math.cos(angle)*self.distance),self.center)
end
function Intel:Update(data)
 self.reducedMotion=data.profile.settings.reducedMotion
 local wave=math.max(1,data.wave);local index=(wave-1)%#C.Bosses+1;local def=C.Bosses[index];local intel=C.BossIntel[def.attack]
 self.name.Text=string.format("%02d  /  %s",wave,def.name);self.name.TextColor3=def.color;self.subtitle.Text=def.subtitle
 self.weapon.Text=intel.weapon;self.threat.Text=intel.threat;self.counter.Text=intel.counter;self.support.Text=intel.support
 self.footer.Text=data.boss and "LIVE CONTACT  •  "..data.boss.phase.."  •  HEALTH "..C.Format(data.boss.health).." / "..C.Format(data.boss.maxHealth) or "NO ACTIVE CONTACT  /  REVIEWING LAST IDENTIFIED WAR ENGINE"
 if self.index~=index then
  self.index=index;self.world:ClearAllChildren()
  local model=M.Boss(self.world,1,def);model.Name="DossierModel"
  -- The first boss's generated torso faces +Z; its model helper already corrects it.
  local cf,size=model:GetBoundingBox();self.center=cf.Position;self.height=size.Y
  self.distance=math.max(size.Y*1.6,size.X*1.8);self:SetCamera(-.25)
 end
end
return Intel
