local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local W=require(game.ReplicatedStorage.EpicBossBattle.World)
local FactoryPanel=require(script.Parent.FactoryPanel)
local Briefing=require(script.Parent.Briefing)
local EnemyIntel=require(script.Parent.EnemyIntel)
local HUD={};HUD.__index=HUD
local ink=Color3.fromRGB(15,22,29);local edge=Color3.fromRGB(61,80,94);local white=Color3.fromRGB(224,236,240)
local mute=Color3.fromRGB(134,157,172);local cyan=Color3.fromRGB(88,211,224);local gold=Color3.fromRGB(238,174,75)
local function corner(o,r) local x=Instance.new("UICorner");x.CornerRadius=UDim.new(0,r or 4);x.Parent=o end
local function border(o,color) local x=Instance.new("UIStroke");x.Color=color or edge;x.Transparency=.25;x.Parent=o end
local function frame(parent,name,size,pos,color)
 local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos;f.BackgroundColor3=color or ink;f.BorderSizePixel=0;f.Parent=parent;corner(f);return f
end
local function label(parent,name,text,size,pos,fontSize,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Size=size;t.Position=pos;t.BackgroundTransparency=1;t.Text=text;t.TextColor3=color or white
 t.Font=Enum.Font.Gotham;t.TextSize=fontSize or 14;t.TextXAlignment=Enum.TextXAlignment.Left;t.Parent=parent;return t
end
local function button(parent,name,text,size,pos,callback)
 local b=Instance.new("TextButton");b.Name=name;b.Size=size;b.Position=pos;b.Text=text;b.BackgroundColor3=Color3.fromRGB(35,51,61);b.TextColor3=white
 b.Font=Enum.Font.GothamBold;b.TextSize=12;b.BorderSizePixel=0;b.Parent=parent;corner(b);border(b)
 b.Activated:Connect(callback);return b
end
function HUD.new(network)
 local self=setmetatable({net=network,data=nil,noticeId=0,goal=nil},HUD)
 local player=Players.LocalPlayer
 local old=player.PlayerGui:FindFirstChild("BattleHUD");if old then old:Destroy() end
 local gui=Instance.new("ScreenGui");gui.Name="BattleHUD";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=false;gui.DisplayOrder=2;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=player.PlayerGui;self.gui=gui
 local layout=frame(gui,"Layout",UDim2.fromScale(1,1),UDim2.fromScale(0,0));layout.BackgroundTransparency=1
 self.layout=layout
 local scale=Instance.new("UIScale");scale.Parent=layout;self.scale=scale
 local function resize()
  local viewport=workspace.CurrentCamera.ViewportSize;local factor=math.min(1,viewport.X/1200,viewport.Y/720)
  scale.Scale=factor;layout.Size=UDim2.fromScale(1/factor,1/factor)
 end
 resize()
 self.production=FactoryPanel.new(layout,network)
 self.intel=EnemyIntel.new(layout)
 self.briefing=Briefing.new(gui,network)
 local title=frame(layout,"Identity",UDim2.fromOffset(260,74),UDim2.fromOffset(20,14));border(title)
 label(title,"Eyebrow","UNITED FOUNDRIES  /  OPERATIONS",UDim2.new(1,-24,0,18),UDim2.fromOffset(12,8),10,cyan)
 label(title,"Title","EPIC BOSS BATTLE",UDim2.new(1,-24,0,26),UDim2.fromOffset(12,26),20).Font=Enum.Font.GothamBlack
 self.status=label(title,"Status","CONNECTING TO COMMAND…",UDim2.new(1,-24,0,14),UDim2.fromOffset(12,54),10,mute)
 local boss=frame(layout,"BossPanel",UDim2.new(.42,0,0,94),UDim2.new(.5,0,0,14));boss.AnchorPoint=Vector2.new(.5,0);border(boss)
 self.bossName=label(boss,"BossName","AWAITING ENEMY CONTACT",UDim2.new(1,-100,0,24),UDim2.fromOffset(15,10),18);self.bossName.Font=Enum.Font.GothamBold
 button(boss,"Intel","INTEL [J]",UDim2.fromOffset(66,22),UDim2.new(1,-80,0,10),function() self:TogglePanel(self.intel.frame) end)
 self.bossInfo=label(boss,"BossInfo","INITIALIZING BATTLEFIELD",UDim2.new(1,-30,0,18),UDim2.fromOffset(15,35),11,mute)
 local track=frame(boss,"HealthTrack",UDim2.new(1,-30,0,8),UDim2.fromOffset(15,61),Color3.fromRGB(45,43,45))
 self.health=frame(track,"Health",UDim2.fromScale(1,1),UDim2.fromOffset(0,0),Color3.fromRGB(239,104,67))
 self.healthText=label(boss,"HealthText","",UDim2.new(1,-30,0,14),UDim2.fromOffset(15,74),11,mute)
 local wallet=frame(layout,"Resources",UDim2.fromOffset(240,142),UDim2.new(1,-260,0,14));border(wallet)
 label(wallet,"CreditsLabel","COMBAT CREDITS",UDim2.fromOffset(140,16),UDim2.fromOffset(14,8),10,mute)
 self.credits=label(wallet,"Credits","0",UDim2.fromOffset(195,30),UDim2.fromOffset(14,23),25,gold);self.credits.Font=Enum.Font.GothamBold
 self.components=label(wallet,"Components","COMPONENTS  0",UDim2.fromOffset(210,22),UDim2.fromOffset(14,56),14,cyan)
 self.materials=label(wallet,"Materials","ALLOY 0  •  MUNITIONS 0",UDim2.fromOffset(210,16),UDim2.fromOffset(14,81),12,mute)
 self.cells=label(wallet,"Cells","FUSION CELLS 0",UDim2.fromOffset(210,16),UDim2.fromOffset(14,98),12,cyan)
 self.power=label(wallet,"Power","POWER 0  /  ARMY 0",UDim2.fromOffset(210,16),UDim2.fromOffset(14,119),11,mute)
 local order=frame(layout,"Orders",UDim2.fromOffset(294,146),UDim2.new(0,20,1,-218));border(order)
 label(order,"Label","NEXT UNLOCK",UDim2.fromOffset(266,18),UDim2.fromOffset(14,12),10,cyan)
 self.orderTitle=label(order,"OrderTitle","Earn your first 100 CR",UDim2.fromOffset(266,28),UDim2.fromOffset(14,35),17);self.orderTitle.Font=Enum.Font.GothamBold
 self.orderBody=label(order,"OrderBody","Follow the cyan marker to your foundry.",UDim2.fromOffset(266,42),UDim2.fromOffset(14,66),14,mute);self.orderBody.TextWrapped=true
 self.orderButton=button(order,"TrackObjective","DETAILS",UDim2.fromOffset(164,25),UDim2.fromOffset(14,110),function() self:Track() end)
 local dock=frame(layout,"Dock",UDim2.fromOffset(600,46),UDim2.new(.5,0,1,-62));dock.AnchorPoint=Vector2.new(.5,0);border(dock)
 button(dock,"Home","BOSSES",UDim2.fromOffset(140,32),UDim2.fromOffset(7,7),function() self:Track("home") end)
 button(dock,"Armory","UPGRADES",UDim2.fromOffset(140,32),UDim2.fromOffset(161,7),function() self:ToggleArmory() end)
 button(dock,"Production","FACTORY",UDim2.fromOffset(140,32),UDim2.fromOffset(315,7),function() self:TogglePanel(self.production.frame) end)
 button(dock,"Rifle","RIFLE",UDim2.fromOffset(124,32),UDim2.fromOffset(469,7),function() if self.onRifle then self.onRifle() end end)
 button(order,"Guide","GUIDE",UDim2.fromOffset(92,25),UDim2.fromOffset(188,110),function() self:TogglePanel(self.guide) end)
 self.hint=label(layout,"CombatHint","1  EQUIP RIFLE     •     CLICK / HOLD FIRE NEAR THE BOSS",UDim2.fromOffset(600,22),UDim2.new(.5,-300,1,-90),13,mute);self.hint.TextXAlignment=Enum.TextXAlignment.Center;self.hint.TextStrokeTransparency=.4
 self.toast=frame(layout,"Notice",UDim2.fromOffset(560,45),UDim2.new(.5,0,0,130));self.toast.AnchorPoint=Vector2.new(.5,0);self.toast.Visible=false;border(self.toast,cyan)
 self.toastText=label(self.toast,"Text","",UDim2.new(1,-24,1,0),UDim2.fromOffset(12,0),14,white);self.toastText.TextXAlignment=Enum.TextXAlignment.Center
 local armory=frame(layout,"ArmoryPanel",UDim2.fromOffset(470,420),UDim2.fromScale(.5,.5));armory.AnchorPoint=Vector2.new(.5,.5);armory.Visible=false;border(armory);self.armory=armory
 label(armory,"Label","FOUNDRY COMMAND  /  ARMORY",UDim2.fromOffset(390,20),UDim2.fromOffset(22,16),11,cyan)
 label(armory,"Title","Armory & engineering",UDim2.fromOffset(390,30),UDim2.fromOffset(22,40),23).Font=Enum.Font.GothamBold
 button(armory,"Close","×",UDim2.fromOffset(28,28),UDim2.new(1,-40,0,12),function() armory.Visible=false end)
 self.upgradeRows={}
 local upgrades=Instance.new("ScrollingFrame");upgrades.Name="UpgradeList";upgrades.Position=UDim2.fromOffset(22,88);upgrades.Size=UDim2.new(1,-44,1,-142);upgrades.CanvasSize=UDim2.fromOffset(0,276);upgrades.BackgroundTransparency=1;upgrades.BorderSizePixel=0;upgrades.ScrollBarThickness=3;upgrades.ScrollBarImageColor3=cyan;upgrades.Parent=armory
 for i,u in ipairs(C.Upgrades) do
  local y=(i-1)*92;local row=frame(upgrades,u.id,UDim2.fromOffset(426,82),UDim2.fromOffset(0,y),Color3.fromRGB(24,35,44))
  local titleText=label(row,"Name",u.name,UDim2.fromOffset(380,20),UDim2.fromOffset(12,9),12,white);titleText.Font=Enum.Font.GothamBold
  label(row,"Description",u.description,UDim2.fromOffset(390,18),UDim2.fromOffset(12,31),11,mute)
  local b=button(row,"Buy","UPGRADE",UDim2.fromOffset(210,24),UDim2.fromOffset(204,52),function() self.net.Action:FireServer("upgrade",u.id) end)
  self.upgradeRows[u.id]={name=titleText,buy=b}
 end
 self.armoryHint=label(armory,"LocationHint","Weapons: arsenal pads. Support: command terminal.",UDim2.fromOffset(426,38),UDim2.fromOffset(22,374),12,gold);self.armoryHint.TextWrapped=true
 self.armoryHint.Position=UDim2.new(0,22,1,-46)
 local guide=frame(layout,"GuidePanel",UDim2.fromOffset(540,464),UDim2.fromScale(.5,.5));guide.AnchorPoint=Vector2.new(.5,.5);guide.Visible=false;border(guide);self.guide=guide
 local banner=Instance.new("ImageLabel");banner.Name="BriefingArt";banner.Size=UDim2.new(1,0,0,88);banner.BackgroundTransparency=1;banner.Image=require(game.ReplicatedStorage.EpicBossBattle.Assets).Briefing;banner.ImageTransparency=.72;banner.ScaleType=Enum.ScaleType.Crop;banner.Parent=guide
 label(guide,"Label","FIELD MANUAL  /  FIRST DEPLOYMENT",UDim2.fromOffset(470,18),UDim2.fromOffset(24,18),11,cyan)
 label(guide,"Title","Build the war machine.",UDim2.fromOffset(470,36),UDim2.fromOffset(24,43),25).Font=Enum.Font.GothamBold
 button(guide,"Close","×",UDim2.fromOffset(28,28),UDim2.new(1,-40,0,12),function() guide.Visible=false end)
 local text="01   Equip your weapon and enter the central arena.\n        Hits start at 10 CR; +10% each boss level.\n\n02   Collect glowing credit caches around the arena.\n        Buy the infantry assembler to begin production.\n\n03   Every 10 CR from boss hits drops one fusion core.\n        Cores feed the machines. Units deploy down the middle.\n\n04   Defeat bosses to unlock stronger units.\n        Thermal burns; explosives, plasma and ions hit differently.\n\n05   Dodge attacks, upgrade your army, and cooperate.\n        Boss clears unlock personal weapons in the armory."

 local body=label(guide,"Instructions",text,UDim2.fromOffset(490,280),UDim2.fromOffset(24,95),14,white);body.TextYAlignment=Enum.TextYAlignment.Top
 self.soundButton=button(guide,"Sound","SOUND: ON",UDim2.fromOffset(232,28),UDim2.fromOffset(24,380),function()
  if self.data then self.net.Action:FireServer("setting",{id="sound",value=not self.data.profile.settings.sound}) end
 end)
 self.motionButton=button(guide,"ReducedMotion","REDUCED MOTION: OFF",UDim2.fromOffset(232,28),UDim2.fromOffset(278,380),function()
  if self.data then self.net.Action:FireServer("setting",{id="reducedMotion",value=not self.data.profile.settings.reducedMotion}) end
 end)
 label(guide,"Footer","FACTORIES ARE SAFE  •  FALLEN UNITS ARE REPLACED",UDim2.fromOffset(490,18),UDim2.fromOffset(24,430),10,mute)
 local manual=Instance.new("ScrollingFrame");manual.Name="ManualContents";manual.Position=UDim2.fromOffset(0,88);manual.Size=UDim2.new(1,0,1,-100);manual.CanvasSize=UDim2.fromOffset(0,364);manual.BackgroundTransparency=1;manual.BorderSizePixel=0;manual.ScrollBarThickness=3;manual.ScrollBarImageColor3=cyan;manual.Parent=guide
 for _,name in ipairs({"Instructions","Sound","ReducedMotion","Footer"}) do local item=guide:FindFirstChild(name);item.Position-=UDim2.fromOffset(0,88);item.Parent=manual end
 for _,panel in ipairs({armory,guide,self.production.frame,self.intel.frame}) do
  panel.ZIndex=10;panel.Active=true
  local close=panel:FindFirstChild("Close")
  if close then close.Size=UDim2.fromOffset(44,44);close.Position=UDim2.new(1,-52,0,6);close.ZIndex=5 end
 end
 title.Visible=false
 boss.Size=UDim2.new(.76,0,0,76);boss.BackgroundTransparency=.12
 self.bossName.Size=UDim2.new(1,-30,0,28);self.bossName.Position=UDim2.fromOffset(15,8);self.bossName.TextXAlignment=Enum.TextXAlignment.Center;self.bossName.TextSize=24
 track.Position=UDim2.fromOffset(15,44);track.Size=UDim2.new(1,-30,0,18)
 self.bossInfo.Visible=false;self.healthText.Visible=false;boss.Intel.Visible=false
 wallet.Size=UDim2.fromOffset(185,78);wallet.Position=UDim2.fromOffset(20,104)
 wallet.CreditsLabel.Visible=false;self.credits.Position=UDim2.fromOffset(14,12)
 self.bossCount=label(wallet,"BossCount","BOSSES BEATEN  0",UDim2.fromOffset(165,18),UDim2.fromOffset(14,49),11,mute)
 self.components.Visible=false;self.materials.Visible=false;self.cells.Visible=false;self.power.Visible=false
 order.Size=UDim2.fromOffset(260,116);order.Position=UDim2.new(0,20,1,-190)
 order.Label.Visible=false;self.orderTitle.Position=UDim2.fromOffset(12,10);self.orderTitle.TextSize=14;self.orderTitle.Size=UDim2.fromOffset(236,24)
 self.orderBody.Position=UDim2.fromOffset(12,36);self.orderBody.Size=UDim2.fromOffset(236,24);self.orderBody.TextSize=12
 self.orderButton.Position=UDim2.fromOffset(12,75);self.orderButton.Size=UDim2.fromOffset(135,28)
 order.Guide.Position=UDim2.fromOffset(155,75);order.Guide.Size=UDim2.fromOffset(92,28)
 self.hint.Visible=false
 Input.InputBegan:Connect(function(key,processed)
  if processed or self.cinematic then return end
  if key.KeyCode==Enum.KeyCode.One then if self.onRifle then self.onRifle() end
  elseif key.KeyCode==Enum.KeyCode.F then self:TogglePanel(self.production.frame)
  elseif key.KeyCode==Enum.KeyCode.J then self:TogglePanel(self.intel.frame)
  elseif key.KeyCode==Enum.KeyCode.B then self:ToggleArmory() elseif key.KeyCode==Enum.KeyCode.H then self:Track("home") elseif key.KeyCode==Enum.KeyCode.G then self:TogglePanel(guide) end
 end)
 self.net.State.OnClientEvent:Connect(function(data) self:Update(data) end)
 self.net.Notice.OnClientEvent:Connect(function(message) if type(message)=="table" and message.kind=="unit" then self:TogglePanel(self.armory,true);if self.focusUnit then self.focusUnit(message.unit) end elseif type(message)=="table" and message.kind=="arsenal" then self:TogglePanel(self.armory,true);if self.focusWeapon then self.focusWeapon(message.weapon) end elseif message=="armory" then self:TogglePanel(self.armory,true) else self:Notice(message) end end)
 self.net.Action:FireServer("sync")
 return self
end
function HUD:TogglePanel(target,show)
 local visible=show;if visible==nil then visible=not target.Visible end
 for _,panel in ipairs({self.armory,self.guide,self.production.frame,self.intel.frame}) do panel.Visible=panel==target and visible end
end
function HUD:ToggleArmory() if self.armory.Visible then self.armory.Visible=false else self.net.Action:FireServer("openCommand") end end
function HUD:Notice(text)
 self.noticeId+=1;local id=self.noticeId;self.toast.Visible=true;self.toastText.Text=text
 task.delay(3.5,function() if self.noticeId==id then self.toast.Visible=false end end)
end
function HUD:Track(kind)
 self:TogglePanel(kind=="home" and self.intel.frame or self.production.frame)
end
function HUD:Update(data)
 self.data=data;local d=data.profile
 self.production:Update(data)
 self.intel:Update(data)
 self.soundButton.Text="SOUND: "..(d.settings.sound and "ON" or "OFF")
 self.motionButton.Text="REDUCED MOTION: "..(d.settings.reducedMotion and "ON" or "OFF")
 if not d.tutorialSeen then self.briefing:Show() end
 self.status.Text="FOUNDRY 0"..data.plot.."  /  "..string.upper(data.saving)
 self.credits.Text=C.Format(d.credits).."  CR";self.bossCount.Text="BOSSES BEATEN  "..C.Format(d.bossKills)
 self.power.Text="POWER "..C.Format(data.power).."   /   ARMY "..data.army
 local b=data.boss
 if self.healthTween then self.healthTween:Cancel();self.healthTween=nil end
 if b then
  self.health.BackgroundColor3=b.color or gold
  self.bossName.Text=b.name.."  •  LV "..data.wave..((b.stage or 1)>1 and "  /  PHASE "..b.stage or "")
  self.bossInfo.Text=b.subtitle.."   •   "..b.phase
  self.healthTween=Tween:Create(self.health,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromScale(math.clamp(b.health/b.maxHealth,0,1),1)});self.healthTween:Play()
  self.healthText.Text=C.Format(b.health).." / "..C.Format(b.maxHealth).." HP     •     YOUR DAMAGE "..C.Format(data.contribution)
 else
  self.bossName.Text=data.wave==0 and "FIRST CONTACT INBOUND" or "SECTOR CLEARED"
  self.bossInfo.Text="NEXT WAR ENGINE ARRIVES IN "..data.remaining.."s";self.health.Size=UDim2.fromScale(0,1)
  self.healthText.Text="REINFORCE YOUR PRODUCTION LINE"
 end
 self.goal=nil
 for _,m in ipairs(C.Machines) do if not d.machines[m.id] then
  self.goal=m.id;self.orderTitle.Text=m.name;self.orderBody.Text=d.bestBoss<(m.boss or 0) and "Defeat boss "..m.boss.." to unlock" or C.Format(m.cost).." CR"
  break
 end end
 if not self.goal then self.orderTitle.Text="FOUNDRY COMPLETE";self.orderBody.Text="Boss record: "..d.bestBoss end
 for id,row in pairs(self.upgradeRows) do
  local cost=C.UpgradeCost(d,id);row.name.Text=C.UpgradeById[id].name.."  /  LV "..d.upgrades[id]
  row.buy.Text=d.upgrades[id]>=20 and "MAXIMUM LEVEL" or C.Format(cost).." CR"
  row.buy.TextColor3=d.credits>=cost and cyan or mute
 end
end
return HUD
