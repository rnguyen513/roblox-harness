local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local Panel={};Panel.__index=Panel
local function text(parent,str,x,y,w,h,size,color)
 local t=Instance.new("TextLabel");t.BackgroundTransparency=1;t.Position=UDim2.fromOffset(x,y);t.Size=UDim2.fromOffset(w,h);t.Text=str;t.TextColor3=color or M.Palette.white;t.TextSize=size or 12;t.Font=Enum.Font.Gotham;t.TextXAlignment=Enum.TextXAlignment.Left;t.Parent=parent;return t
end
function Panel:AddRow(u,i,prestige)
 local list=self.list
  local y=(i-1)*74
  local row=Instance.new("Frame");row.Name=u.id;row.Size=UDim2.new(1,0,0,66);row.Position=UDim2.fromOffset(0,y);row.BackgroundColor3=Color3.fromRGB(24,35,44);row.BorderSizePixel=0;row.Parent=list
  local view=Instance.new("ViewportFrame");view.Name="Preview";view.Size=UDim2.fromOffset(78,64);view.Position=UDim2.fromOffset(0,0);view.BackgroundTransparency=1
  view.Ambient=Color3.fromRGB(166,181,197);view.LightColor=Color3.fromRGB(236,226,207);view.LightDirection=Vector3.new(-1,-1,-1);view.Parent=row
  local world=Instance.new("WorldModel");world.Parent=view
  local model=M.Unit(world,u.id,Color3.fromRGB(80,138,156),prestige);local cf,size=model:GetBoundingBox()
  local camera=Instance.new("Camera");camera.FieldOfView=36;camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(size.Magnitude*.8,size.Y*.35,-size.Magnitude*1.2),cf.Position);camera.Parent=view;view.CurrentCamera=camera
  table.insert(self.views,{row=row,camera=camera,center=cf.Position,distance=size.Magnitude*1.35,height=size.Y*.35})
  local title=text(row,string.upper(u.name),90,7,270,18,13);title.Font=Enum.Font.GothamBold;title.Size=UDim2.new(1,-210,0,18);title.TextTruncate=Enum.TextTruncate.AtEnd
  local recipe="";for _,m in ipairs(C.Materials) do if u.materials[m.id] then recipe..=(recipe=="" and "" or " + ")..u.materials[m.id].." "..string.lower(m.name) end end
  local ingredients=text(row,recipe,90,27,345,16,10,Color3.fromRGB(142,165,177));ingredients.Size=UDim2.new(1,-210,0,16)
  local status=text(row,"LOCKED",90,45,340,15,10,M.Palette.gold);status.Size=UDim2.new(1,-210,0,15);status.TextTruncate=Enum.TextTruncate.AtEnd
  local toggle=Instance.new("TextButton");toggle.Name="Toggle";toggle.Size=UDim2.fromOffset(104,44);toggle.Position=UDim2.new(1,-112,0,2);toggle.BackgroundColor3=Color3.fromRGB(42,62,74);toggle.Text="LOCKED";toggle.TextColor3=M.Palette.white;toggle.TextSize=11;toggle.Font=Enum.Font.GothamBold;toggle.BorderSizePixel=0;toggle.Parent=row
  toggle.Activated:Connect(function() self.net.Action:FireServer("production",u.id) end)
  local stats=text(row,"",443,45,190,16,10,M.Palette.white);stats.Name="UnitStats";stats.Size=UDim2.fromOffset(106,16);stats.Position=UDim2.new(1,-114,0,47);stats.TextXAlignment=Enum.TextXAlignment.Right
  local progress=Instance.new("Frame");progress.Name="Progress";progress.Position=UDim2.new(1,-112,0,63);progress.Size=UDim2.fromOffset(0,3);progress.BackgroundColor3=M.Palette.cyan;progress.BorderSizePixel=0;progress.Parent=row
  self.rows[u.id]={status=status,toggle=toggle,progress=progress,stats=stats}

end
function Panel.new(parent,net)
 local self=setmetatable({net=net,rows={},views={}},Panel)
 local height=178+#C.Units*74
 local frame=Instance.new("Frame");frame.Name="ProductionPanel";frame.Size=UDim2.fromOffset(690,height);frame.Position=UDim2.fromScale(.5,.5);frame.AnchorPoint=Vector2.new(.5,.5)
 frame.BackgroundColor3=Color3.fromRGB(15,22,29);frame.BorderSizePixel=0;frame.Visible=false;frame.Parent=parent;self.frame=frame
 local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(65,88,103);stroke.Parent=frame
 text(frame,"FOUNDRY COMMAND  /  PRODUCTION",22,16,600,18,11,M.Palette.cyan)
 text(frame,"The assembly floor",22,42,600,30,24).Font=Enum.Font.GothamBold
 local close=Instance.new("TextButton");close.Name="Close";close.Text="×";close.Size=UDim2.fromOffset(44,44);close.Position=UDim2.new(1,-52,0,6);close.BackgroundTransparency=1;close.TextColor3=M.Palette.white;close.TextSize=24;close.Parent=frame;close.Activated:Connect(function() frame.Visible=false end)
 self.flow=text(frame,"BOSS HITS → FUSION CORES → ASSEMBLERS → ARMY",22,80,646,25,12,M.Palette.gold)
 local list=Instance.new("ScrollingFrame");list.Name="AssemblyLines";list.Position=UDim2.fromOffset(22,118);list.Size=UDim2.new(1,-44,1,-178);list.CanvasSize=UDim2.fromOffset(0,#C.Units*74);list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=3;list.ScrollBarImageColor3=M.Palette.cyan;list.Parent=frame
 self.list=list
 for i,u in ipairs(C.Units) do self:AddRow(u,i,0) end
 local footer=text(frame,"Enabled lines share your army's field slots. Pause a line at the terminal to specialize.\nFallen units are replaced automatically; your production choices are saved.",22,height-54,646,42,11,Color3.fromRGB(142,165,177));footer.TextWrapped=true;footer.Position=UDim2.new(0,22,1,-54);footer.Size=UDim2.new(1,-44,0,42)
 local t=0;local pending=0
 game:GetService("RunService").RenderStepped:Connect(function(dt)
  if not frame.Visible or self.reducedMotion then return end;t+=dt;pending+=dt;if pending<.1 then return end;pending=0
  for _,v in ipairs(self.views) do
   if v.row.AbsolutePosition.Y+v.row.AbsoluteSize.Y<list.AbsolutePosition.Y or v.row.AbsolutePosition.Y>list.AbsolutePosition.Y+list.AbsoluteSize.Y then continue end
   local a=-.6+math.sin(t*.25)*.35
   v.camera.CFrame=CFrame.lookAt(v.center+Vector3.new(math.sin(a)*v.distance,v.height,-math.cos(a)*v.distance),v.center)
  end
 end)
 return self
end
function Panel:Update(data)
 local d=data.profile
 self.reducedMotion=d.settings.reducedMotion
 self.flow.Text="FUSION CORES  "..C.Format(d.materials.cores).."   /   INCOMING  "..C.Format(d.pendingCores).."   /   ARMY "..(data.army or 0).." / "..C.UnitLimit

 local units=C.UnitsFor(d)
 if self.prestige~=d.prestige then
  self.prestige=d.prestige;self.list:ClearAllChildren();self.rows={};self.views={}
  for i,u in ipairs(units) do self:AddRow(u,i,d.prestige) end
  self.list.CanvasSize=UDim2.fromOffset(0,#units*74)
 end
 for _,u in ipairs(units) do
  local row=self.rows[u.id];local production=data.production and data.production[u.id]
  local health=math.floor(C.UnitHealth(d,u))
  row.stats.Text=health.." HP  /  "..(u.heal and string.format("%.1f HEAL/s",C.UnitHeal(d,u)/u.interval) or string.format("%.1f DMG/s",C.UnitDamage(d,u)*C.BattleDamageMultiplier(data.wave)/u.interval))
  if production and C.UnitUnlocked(d,u) then
   row.status.Text=string.format("FIELD %d  •  %s  •  %.1fs",production.count or 0,production.status,C.BuildTime(d,u))
   row.toggle.Text=d.productionEnabled[u.id]~=false and "PAUSE LINE" or "RESUME LINE"
   row.toggle.TextColor3=d.productionEnabled[u.id]~=false and M.Palette.cyan or M.Palette.gold
   row.progress.Size=UDim2.fromOffset(104*production.progress,3)
  else row.status.Text=not C.UnitUnlocked(d,u) and "LOCKED" or "BUILD "..C.ById[u.machine].name;row.toggle.Text="LOCKED";row.progress.Size=UDim2.fromOffset(0,3) end
 end
end
return Panel
