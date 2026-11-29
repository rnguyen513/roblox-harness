-- A single fullscreen command UI. Every purchase is validated by the server.
local Shared=game.ReplicatedStorage.EpicBossBattle
local C=require(Shared.Config)
local M=require(Shared.Models)
local P=require(Shared.Progression)
local I=require(script.Parent.ButtonIllustrations)
local Shop=require(Shared.Shop)
local ShopClient=require(script.Parent.ShopClient)
local Roster=require(script.Parent.CommandRoster)
local A={}
local pendingPreviews=setmetatable({},{__mode="k"})
local colors={Color3.fromRGB(68,222,247),Color3.fromRGB(255,195,71),Color3.fromRGB(133,232,151),Color3.fromRGB(255,131,103),Color3.fromRGB(179,139,255)}
local white=Color3.fromRGB(231,240,252)
local function frame(parent,name,size,pos,color)
 local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos or UDim2.new();f.BackgroundColor3=color or Color3.fromRGB(23,34,53);f.BorderSizePixel=0;f.Parent=parent;return f
end
local function text(parent,name,value,size,pos,fontSize,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Size=size;t.Position=pos;t.BackgroundTransparency=1;t.Text=value;t.TextColor3=color or white;t.TextSize=fontSize or 16;t.Font=Enum.Font.GothamBold;t.TextXAlignment=Enum.TextXAlignment.Left;t.TextWrapped=true;t.Parent=parent;return t
end
local function button(parent,name,value,size,pos,color,fn)
 local b=Instance.new("TextButton");b.Name=name;b.Size=size;b.Position=pos;b.Text=value;b.TextSize=13;b.Font=Enum.Font.GothamBold;b.TextColor3=Color3.fromRGB(12,23,39);b.BackgroundColor3=color;b.BorderSizePixel=0;b.Parent=parent
 Instance.new("UICorner",b).CornerRadius=UDim.new(0,9);b.Activated:Connect(function() if b.Active then fn() end end);return b
end
local function viewport(parent,build)
 local v=Instance.new("ViewportFrame");v.Name="Preview";v.Position=UDim2.fromOffset(10,36);v.Size=UDim2.new(1,-20,0,126);v.BackgroundTransparency=1;v.Ambient=Color3.fromRGB(193,207,235);v.LightColor=Color3.fromRGB(255,234,192);v.LightDirection=Vector3.new(-1,-1,-1);v.Parent=parent
 pendingPreviews[v]=function()
 local world=Instance.new("WorldModel",v);local model=build(world)
 for _,item in ipairs(model:GetDescendants()) do if item:IsA("ProximityPrompt") or item:IsA("BillboardGui") then item:Destroy() end end
 local cf,size=model:GetBoundingBox();local radius=math.max(size.X,size.Y,size.Z)
 local camera=Instance.new("Camera",v);camera.FieldOfView=38;camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(1,.7,-1.3).Unit*radius*1.6,cf.Position);v.CurrentCamera=camera
 end
end
function A.Attach(hud,net)
 local store=ShopClient.new(net)
 hud.armory:Destroy();hud.upgradeRows={};hud.commandMenu=true
 local gui=Instance.new("ScreenGui");gui.Name="CommandHUD";gui.IgnoreGuiInset=false;gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.ResetOnSpawn=false;gui.DisplayOrder=12;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.Parent=game.Players.LocalPlayer.PlayerGui
 local shell=frame(gui,"MasterCommand",UDim2.fromScale(1,1),nil,Color3.fromRGB(10,17,30));shell.Visible=false;shell.Active=true;hud.armory=shell
 local gradient=Instance.new("UIGradient",shell);gradient.Color=ColorSequence.new(Color3.fromRGB(42,63,92),Color3.fromRGB(12,17,32));gradient.Rotation=35
 frame(shell,"Accent",UDim2.new(1,0,0,4),nil,colors[1])
 local heading=text(shell,"Title","COMMAND",UDim2.new(.65,-25,0,34),UDim2.fromOffset(24,54),25)
 heading.TextScaled=true;local limit=Instance.new("UITextSizeConstraint",heading);limit.MaxTextSize=25;limit.MinTextSize=12
 local wallet=text(shell,"Wallet","",UDim2.new(.7,-28,0,26),UDim2.fromOffset(24,89),14,colors[2])
 wallet.TextScaled=true;local walletLimit=Instance.new("UITextSizeConstraint",wallet);walletLimit.MaxTextSize=14;walletLimit.MinTextSize=10
 button(shell,"Close","×",UDim2.fromOffset(44,44),UDim2.new(1,-66,0,57),colors[1],function() shell.Visible=false end)
 local nav=Instance.new("ScrollingFrame");nav.Name="Tabs";nav.Position=UDim2.fromOffset(20,123);nav.Size=UDim2.new(1,-40,0,73);nav.BackgroundTransparency=1;nav.BorderSizePixel=0;nav.ScrollBarThickness=3;nav.ScrollingDirection=Enum.ScrollingDirection.X;nav.AutomaticCanvasSize=Enum.AutomaticSize.X;nav.CanvasSize=UDim2.new();nav.Parent=shell
 local navLayout=Instance.new("UIListLayout",nav);navLayout.SortOrder=Enum.SortOrder.LayoutOrder;navLayout.FillDirection=Enum.FillDirection.Horizontal;navLayout.Padding=UDim.new(0,8)
 local content=Instance.new("ScrollingFrame");content.Name="Cards";content.Position=UDim2.fromOffset(20,209);content.Size=UDim2.new(1,-40,1,-252);content.BackgroundTransparency=1;content.BorderSizePixel=0;content.ScrollBarThickness=5;content.ScrollBarImageColor3=colors[1];content.AutomaticCanvasSize=Enum.AutomaticSize.Y;content.CanvasSize=UDim2.new();content.Parent=shell
 local grid=Instance.new("UIGridLayout",content);grid.CellPadding=UDim2.fromOffset(16,16);grid.SortOrder=Enum.SortOrder.LayoutOrder
 local selected="Machines";local unitPage=0;local pageSize=10;local update;local buttons={};local rows={}
 local function resize()
  local compact=shell.AbsoluteSize.Y<500;local left=compact and 96 or 20
  heading.Position=UDim2.fromOffset(compact and 96 or 24,6);heading.Size=UDim2.fromOffset(125,32)
  wallet.Position=UDim2.fromOffset(compact and 230 or 164,10);wallet.Size=UDim2.new(1,compact and -298 or -244,0,25)
  shell.Close.Position=UDim2.new(1,-56,0,2)
  nav.Position=UDim2.fromOffset(compact and 8 or 20,50)
  nav.Size=compact and UDim2.new(0,74,1,-62) or UDim2.new(1,-40,0,73)
  nav.ScrollingDirection=compact and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
  nav.AutomaticCanvasSize=compact and Enum.AutomaticSize.Y or Enum.AutomaticSize.X
  navLayout.FillDirection=compact and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
  for _,b in pairs(buttons) do
   b.Size=UDim2.fromOffset(compact and 66 or 82,compact and 58 or 65)
   b.Illustration.Size=UDim2.fromOffset(compact and 32 or 43,compact and 32 or 43);b.Illustration.Position=UDim2.new(.5,compact and -16 or -21,0,1)
   b.Caption.Position=UDim2.fromOffset(0,compact and 36 or 44)
  end
  local pager=shell:FindFirstChild("LevelPages");if pager then pager.Position=UDim2.fromOffset(left,compact and 48 or 128);pager.Size=UDim2.new(1,-left-12,0,44) end
  local top=selected=="Units" and (compact and 100 or 180) or (compact and 52 or 132)
  content.Position=UDim2.fromOffset(left,top);content.Size=UDim2.new(1,-left-(compact and 12 or 20),1,-top-26)
  local footer=shell:FindFirstChild("Status");if footer then footer.Position=UDim2.new(0,left,1,-24);footer.Size=UDim2.new(1,-left-16,0,22);footer.TextSize=11 end
  local w=content.AbsoluteSize.X-8;local columns=selected=="Units" and 1 or math.max(1,math.floor((w+16)/270))
  grid.CellSize=UDim2.fromOffset(math.floor((w-(columns-1)*16)/columns),selected=="Units" and (w<900 and 196 or 176) or 328)
  local nextSize=Roster.PageSize(w)
  if nextSize~=pageSize then unitPage=math.floor(unitPage*pageSize/nextSize);pageSize=nextSize;if update then task.defer(function() update(hud.data) end) end end
 end
 content:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize);task.defer(resize)
 local footer=text(shell,"Status","",UDim2.new(1,-48,0,34),UDim2.new(0,24,1,-42),13,colors[1])
 local tabs={"Machines","Engineering","Units","Weapons","Support","Shop","Daily","Achievements","Prestige","Rankings"};local lastPrestige=-1;local confirm
 local pager=frame(shell,"LevelPages",UDim2.new(1,-40,0,32),UDim2.fromOffset(20,201));pager.BackgroundTransparency=1;pager.Visible=false
 local pageText=text(pager,"Range","1–10",UDim2.fromOffset(90,44),UDim2.new(1,-142,0,0),13,colors[1]);pageText.TextXAlignment=Enum.TextXAlignment.Center
 text(pager,"Label","LEVELS",UDim2.fromOffset(90,44),UDim2.fromOffset(4,0),11,Color3.fromRGB(149,170,192))
 button(pager,"Previous","‹",UDim2.fromOffset(44,44),UDim2.new(1,-192,0,0),colors[1],function() unitPage=math.max(0,unitPage-1);update(hud.data) end)
 button(pager,"Next","›",UDim2.fromOffset(44,44),UDim2.new(1,-48,0,0),colors[1],function() unitPage=math.min(math.ceil(C.MaxLevel(hud.data.profile)/pageSize)-1,unitPage+1);update(hud.data) end)
 local info=frame(shell,"ItemInfo",UDim2.new(1,-40,0,210),UDim2.new(.5,0,.5,-105),Color3.fromRGB(21,32,49));info.AnchorPoint=Vector2.new(.5,0);info.ZIndex=10;info.Visible=false;Instance.new("UICorner",info).CornerRadius=UDim.new(0,14)
 local infoTitle=text(info,"Title","",UDim2.new(1,-76,0,44),UDim2.fromOffset(18,12),17,colors[1]);infoTitle.ZIndex=11
 local infoBody=text(info,"Body","",UDim2.new(1,-36,1,-66),UDim2.fromOffset(18,52),14);infoBody.ZIndex=11
 local closeInfo=button(info,"Close","×",UDim2.fromOffset(44,44),UDim2.new(1,-56,0,8),colors[1],function() info.Visible=false end);closeInfo.ZIndex=11
 local function card(id,title,index,build,icon)
  local color=colors[(index-1)%#colors+1];local f=frame(content,id,UDim2.new());f.LayoutOrder=index;Instance.new("UICorner",f).CornerRadius=UDim.new(0,14)
  local stroke=Instance.new("UIStroke",f);stroke.Color=color;stroke.Transparency=.55
  local name=text(f,"Name",title,UDim2.new(1,-80,0,29),UDim2.fromOffset(14,8),13,color)
  if build then viewport(f,build) elseif icon then local v=I.Icon(f,icon,125);v.Position=UDim2.new(.5,-62,0,38) end
  local detail=text(f,"Details","",UDim2.new(1,-28,0,28),UDim2.fromOffset(14,165),13)
  local bar=frame(f,"LevelTrack",UDim2.new(1,-28,0,5),UDim2.fromOffset(14,202),Color3.fromRGB(49,60,80))
  local fill=frame(bar,"Fill",UDim2.fromScale(0,1),nil,color)
  local buy=button(f,"Buy","",UDim2.new(1,-28,0,44),UDim2.fromOffset(14,218),color,function() local row=rows[id];if row and row.action then row.action() end end)
  local sub=text(f,"Caption","",UDim2.new(1,-28,0,19),UDim2.fromOffset(14,367),10,Color3.fromRGB(152,174,200))
  local pay=button(f,"Robux","",UDim2.new(.39,-18,0,44),UDim2.new(.61,4,0,218),Color3.fromRGB(125,235,139),function() local row=rows[id];if row and row.paidAction then row.paidAction() end end);pay.Visible=false
  local maxPay=button(f,"MaxRobux","",UDim2.new(1,-28,0,44),UDim2.fromOffset(14,270),Color3.new(),function() local row=rows[id];if row and row.maxAction then row.maxAction() end end);maxPay.Visible=false
  sub.Visible=false
  button(f,"Info","i",UDim2.fromOffset(44,44),UDim2.new(1,-54,0,6),Color3.fromRGB(54,72,93),function() local row=rows[id];if row then infoTitle.Text=row.name.Text;infoBody.Text=(row.info or row.detail.Text).."\n\n"..row.caption.Text;info.Visible=true end end)
  ShopClient.Premium(pay);ShopClient.Premium(maxPay)
  rows[id]={maxPay=maxPay,pay=pay,frame=f,name=name,detail=detail,buy=buy,fill=fill,caption=sub,color=color};return rows[id]
 end
 local function fire(action,arg) net.Action:FireServer(action,arg) end
 local function choose(tab)
  selected=tab;confirm=nil;info.Visible=false;rows={};pendingPreviews={};content.CanvasPosition=Vector2.zero
  pager.Visible=tab=="Units";content.Position=UDim2.fromOffset(20,tab=="Units" and 241 or 209);content.Size=UDim2.new(1,-40,1,tab=="Units" and -284 or -252);resize()
  for _,v in ipairs(content:GetChildren()) do if v~=grid then v:Destroy() end end
  for name,b in pairs(buttons) do b.BackgroundColor3=name==tab and colors[1] or Color3.fromRGB(50,65,86);b.TextColor3=name==tab and Color3.fromRGB(10,25,40) or white;if b:FindFirstChild("Caption") then b.Caption.TextColor3=b.TextColor3 end end
  local d=hud.data and hud.data.profile;if not d then return end
  if tab=="Machines" then for i,m in ipairs(C.MachinesFor(d,true)) do card(m.id,m.name,i,function(w) return M.Machine(w,m,CFrame.new()) end) end
  elseif tab=="Engineering" then for i,u in ipairs(C.Upgrades) do card(u.id,u.name,i,nil,({"rifle","turret","factory"})[i]) end
  elseif tab=="Units" then for i,u in ipairs(C.UnitsFor(d,true)) do
   local row=card(u.id,C.UnitName(d,u),i,function(w) return M.Unit(w,u.id,colors[3],d.prestige) end)
   row.toggle=button(row.frame,"Toggle","Ⅱ",UDim2.fromOffset(95,25),UDim2.new(1,-109,0,150),colors[2],function() fire("production",u.id) end)
   Roster.Make(row,button,text)
  end
  elseif tab=="Weapons" then for i,u in ipairs(C.PersonalWeapons) do
   local row=card(u.id,u.name,i,function(w) return require(Shared.ServiceRifle).Display(w,u.id) end)
   row.equip=button(row.frame,"Equip","EQUIP",UDim2.fromOffset(86,44),UDim2.new(1,-100,0,106),colors[2],function() fire("weapon",u.id) end)
  end
  elseif tab=="Support" then for i,u in ipairs(C.SupportAbilities) do card(u.id,u.name,i,nil,u.id) end
  elseif tab=="Shop" then
   card("damage_pass","PERMANENT 2× DAMAGE",1,nil,"ion")
   local index=1;for _,product in ipairs(Shop.Catalog.Products) do if product.featured then index+=1;card(product.key,C.Format(product.credits).." CREDITS",index,ShopClient.CreditModel) end end
  elseif tab=="Daily" then for i,reward in ipairs(P.DailyRewards) do card(tostring(i),"DAY "..i,i,nil,"home") end
  elseif tab=="Achievements" then for i,a in ipairs(P.Achievements) do card(a.id,a.name,i,nil,a.icon=="production" and "factory" or a.icon) end
  elseif tab=="Prestige" then
   local nextLevel=d.prestige+1;local specialty=C.Specialties[(nextLevel-1)%#C.Specialties+1]
   card("ascend","PRESTIGE "..nextLevel,1,function(w) local _,unit=C.PrestigeDefinition(nextLevel);return M.Unit(w,unit.id,colors[2],nextLevel) end)
   for i,g in ipairs(P.Requirements(d).groups) do card(g.name,g.name,i+1,nil,({"factory","rifle","turret","rocket","air"})[i]) end
  elseif tab=="Rankings" then for i=1,C.MaxPlayers do card(tostring(i),"COMMANDER "..i,i,nil,"home") end end
 end
 local function upgrade(row,level,cap,cost,unlocked,action,id,description)
  row.info=description.."\nLevel "..level.." / "..cap;row.detail.Text=description.."  ·  "..level.."/"..cap;row.fill.Size=UDim2.fromScale(level/cap,1)
  row.buy.Text=not unlocked and "LOCKED" or level>=cap and "✓ MAX" or "+ "..C.Format(cost).." CR"
  row.buy.Active=unlocked and level<cap;row.buy.BackgroundColor3=row.buy.Active and row.color or Color3.fromRGB(81,94,113)
  row.caption.Text=unlocked and "NEXT PRESTIGE: MAX LEVEL +5" or "Unlock the boss tier and production station"
  row.action=function() fire(action,id) end
 end
 update=function(data)
  if not data then return end;local d=data.profile;local creator=data.creatorBenefits==true
  wallet.Text=C.Format(d.credits).." CR   ·   "..C.PrestigeTier(d.prestige).name.." "..d.prestige..(d.doubleDamage and "   ·   2×" or "");if d.prestige==0 then wallet.Text=C.Format(d.credits).." CR"..(d.doubleDamage and "   ·   2×" or "") end
  unitPage=math.min(unitPage,math.ceil(C.MaxLevel(d)/pageSize)-1);pageText.Text=(unitPage*pageSize+1).."–"..math.min((unitPage+1)*pageSize,C.MaxLevel(d));pager.Previous.Active=unitPage>0;pager.Next.Active=(unitPage+1)*pageSize<C.MaxLevel(d)
  if lastPrestige~=d.prestige then lastPrestige=d.prestige;choose(selected) end
  if not shell.Visible then return end
  for id,row in pairs(rows) do
   if selected=="Machines" then
    local m=C.ById[id];local owned=d.machines[id];local unlocked=C.MachineUnlocked(d,m) and (not m.requires or d.machines[m.requires]);row.info=m.subtitle;row.detail.Text=owned and "✓ ONLINE" or m.prestige and "PRESTIGE "..m.prestige or "BOSS "..(m.boss or 0);row.fill.Size=UDim2.fromScale(owned and 1 or 0,1);row.buy.Text=owned and "OWNED" or unlocked and "+ "..C.Format(m.cost).." CR" or "LOCKED";row.buy.Active=not owned and unlocked;row.action=function() fire("machine",id) end
   elseif selected=="Engineering" then local u=C.UpgradeById[id];upgrade(row,d.upgrades[id],C.MaxLevel(d,"engineering"),C.UpgradeCost(d,id),true,"upgrade",id,({weapons="⚡ +20%",armor="♥ +25%",production="» +12%"})[id]);row.info=u.description
   elseif selected=="Units" then local u=C.UnitById[id];upgrade(row,d.unitLevels[id] or 0,C.MaxLevel(d),C.UnitUpgradeCost(d,id),d.machines[u.machine] and C.UnitUnlocked(d,u),"unitUpgrade",id,C.Format(C.UnitHealth(d,u)).." ♥   "..C.Format(u.heal and C.UnitHeal(d,u) or C.UnitDamage(d,u)*C.BattleDamageMultiplier(data.wave))..(u.heal and " +" or " ⚡"));row.caption.Text="1% MUTATION CHANCE • 10× COMBAT STATS";row.toggle.Text=d.productionEnabled[id]~=false and "Ⅱ" or "▶";row.toggle.Active=d.machines[u.machine] and C.UnitUnlocked(d,u) or false
   elseif selected=="Weapons" then local u=C.WeaponById[id];upgrade(row,d.weaponLevels[id],C.MaxLevel(d),C.PersonalUpgradeCost(d,id),d.bestBoss>=u.boss,"weaponUpgrade",id,C.Format(C.PersonalDamage(d,id)*C.BattleDamageMultiplier(data.wave)).." ⚡  ·  "..u.interval.."s");row.equip.Text=d.weapon==id and "EQUIPPED" or "EQUIP";row.equip.Active=d.bestBoss>=u.boss
   elseif selected=="Support" then local u=C.SupportById[id];upgrade(row,d.supportLevels[id],C.MaxLevel(d),C.SupportUpgradeCost(d,id),d.bestBoss>=u.boss and d.machines[u.machine],"supportUpgrade",id,C.Format(C.SupportDamage(d,id)*C.BattleDamageMultiplier(data.wave)).." ⚡  ·  "..u.cooldown.."s")
   elseif selected=="Shop" then
    if id=="damage_pass" then
     local price,available=store:Pass();row.detail.Text="2× DAMAGE  ·  ∞";row.info="Doubles all outgoing damage permanently. Survives prestige."
     row.fill.Size=UDim2.fromScale(d.doubleDamage and 1 or 0,1);row.buy.Active=(creator or available) and not d.doubleDamage
     ShopClient.SetPrice(row.buy,d.doubleDamage and "OWNED" or creator and "FREE" or price and C.Format(price) or "UNAVAILABLE",not creator and not d.doubleDamage and price~=nil)
     row.caption.Text=creator and "CREATOR BENEFIT • PERMANENT" or available and "ONE-TIME PURCHASE • ROBLOX CONFIRMATION" or "NOT AVAILABLE YET"
     row.action=function() fire("shop",{kind="damagePass"}) end
    else
     local product=Shop.ByKey[id];local price,available=store:Product(product)
     row.detail.Text=C.Format(product.credits).." CR";row.info="Credits for any unlocked upgrade. Credits reset on prestige."
     row.buy.Active=creator or available;ShopClient.SetPrice(row.buy,creator and "FREE" or price and C.Format(price) or "UNAVAILABLE",not creator and price~=nil)
     row.caption.Text=creator and "CREATOR BENEFIT • NO ROBUX CHARGE" or available and "REPEATABLE • CREDITS RESET ON PRESTIGE" or "NOT AVAILABLE YET"
     row.action=function() fire("shop",{kind="credits",key=id}) end
    end
   elseif selected=="Daily" then
    local slot=tonumber(id);local today=data.daily or P.Daily(d,os.time());row.detail.Text=C.Format(P.DailyRewards[slot]).." CR";row.fill.Size=UDim2.fromScale(slot<=today.slot and 1 or 0,1);row.buy.Active=slot==today.slot and today.available;row.buy.Text=slot==today.slot and (today.available and "CLAIM" or "CLAIMED") or slot<today.slot and "✓" or "…";row.action=function() fire("daily") end;row.caption.Text="UTC DAILY RESET • MISSED DAY RESTARTS STREAK"
   elseif selected=="Achievements" then
    local a=P.ById[id];local value=P.Value(d,a.stat);local status=d.achievements[id];row.detail.Text=C.Format(value).." / "..C.Format(a.goal).."   ·   +"..C.Format(a.reward).." CR";row.fill.Size=UDim2.fromScale(math.clamp(value/a.goal,0,1),1);row.buy.Active=status=="earned";row.buy.Text=status=="claimed" and "CLAIMED" or status=="earned" and "CLAIM" or "…";row.action=function() fire("achievement",id) end;row.caption.Text="PERMANENT • SURVIVES PRESTIGE"
   elseif selected=="Prestige" then
    local req=P.Requirements(d)
    if id=="ascend" then
     local nextLevel=d.prestige+1;local spec=C.Specialties[(nextLevel-1)%#C.Specialties+1]
     row.detail.Text="1.5× ⚡   ·   +5 LEVELS";row.info="Unlock "..spec.name.." and its own machine. 50% more damage; all upgrade caps increase by 5."
     row.fill.Size=UDim2.fromScale(req.done/req.total,1);row.buy.Text=req.ready and (confirm and "CONFIRM RESET" or "PRESTIGE →") or req.done.." / "..req.total.." MAXED";row.buy.Active=req.ready
     row.caption.Text=confirm and "Reset credits, boss unlocks, factory, upgrades & army" or "Keeps achievements, streak, settings & prestige rewards"
     row.action=function() if confirm then confirm=nil;fire("prestige") else confirm=true;footer.Text="RESET: credits, boss unlocks, machines, upgrades, cores and army. Permanent rewards stay.";update(hud.data) end end
    else for _,g in ipairs(req.groups) do if g.name==id then row.detail.Text=g.done.." / "..g.total.." ✓";row.fill.Size=UDim2.fromScale(g.done/g.total,1);row.buy.Text=g.done==g.total and "READY" or "INCOMPLETE";row.buy.Active=false end end end
   elseif selected=="Rankings" then
    local r=(data.leaderboard or {})[tonumber(id)];row.name.Text=r and "#"..id.."  "..r.name or "AWAITING COMMANDER";row.detail.Text=r and "PRESTIGE "..r.prestige.." • "..C.Format(r.bosses).." BOSSES\n"..C.Format(r.damage).." TOTAL DAMAGE" or "Join forces with other commanders";row.buy.Text="THIS SERVER";row.buy.Active=false;row.caption.Text="SORTED BY PRESTIGE, BOSSES, THEN DAMAGE"
   end
   local category=({Machines="machine",Engineering="engineering",Units="unit",Weapons="weapon",Support="support"})[selected]
   if category then
    local quote=Shop.Quote(d,category,id)
    row.pay.Visible=true;if not row.isUnitRow then row.buy.Size=UDim2.new(.61,-14,0,44) end
    row.pay.Active=false;ShopClient.SetPrice(row.pay,"—",false)
    if quote then
     local product=Shop.ByKey[quote.key];local price,available=store:Product(product)
     ShopClient.SetPrice(row.pay,creator and "FREE" or price and C.Format(price) or "LOADING",not creator and price~=nil);row.pay.Active=creator or available
     row.caption.Text=creator and "CREATOR BENEFIT • NO CREDITS OR ROBUX CHARGED" or not available and "ROBUX PURCHASE NOT AVAILABLE YET" or quote.partial and "Adds "..C.Format(product.credits).." CR toward this upgrade" or C.Format(product.credits).." CR included • "..C.Format(product.credits-quote.cost).." CR left over"
     row.paidAction=function() store:BuyUpgrade(quote) end
    end
    ShopClient.Premium(row.pay)
    row.maxPay.Visible=category~="machine";row.maxPay.Active=false;ShopClient.SetPrice(row.maxPay,"MAX LEVEL",false)
    local maxQuote=category~="machine" and Shop.Quote(d,category,id,true)
    if maxQuote then
     local price,available=store:Product(Shop.ByKey[maxQuote.key]);row.maxPay.Active=creator or available
     ShopClient.SetPrice(row.maxPay,creator and "FREE MAX" or price and ((maxQuote.partial and "TOP UP • " or "MAX • ")..C.Format(price)) or "LOADING",not creator and price~=nil)
     row.maxAction=function() store:BuyUpgrade(maxQuote) end
     row.caption.Text=creator and "CREATOR BENEFIT • NO CREDITS OR ROBUX CHARGED" or maxQuote.partial and "MAX exceeds this pack • credits added toward upgrades" or "MAX: "..C.Format(maxQuote.cost).." CR total • "..C.Format(maxQuote.credits-maxQuote.cost).." CR left over"
    end
    ShopClient.Premium(row.maxPay)
   end
   if row.isUnitRow then local u=C.UnitById[id];Roster.Update(row,d.unitLevels[id] or 0,C.MaxLevel(d),unitPage,d.machines[u.machine] and C.UnitUnlocked(d,u)) end
   row.buy.BackgroundColor3=row.buy.Active and row.color or Color3.fromRGB(74,88,107)
   if selected=="Shop" then ShopClient.Premium(row.buy) end
  end
 end
 -- Forward-declared via local binding so confirmation handlers refresh the same UI.
 local tabIcons={Machines="factory",Engineering="turret",Units="units",Weapons="rifle",Support="air",Shop="shop",Daily="daily",Achievements="medal",Prestige="prestige",Rankings="ranks"}
 local tabNames={Machines="Build",Engineering="Tech",Units="Units",Weapons="Arsenal",Support="Support",Shop="Shop",Daily="Daily",Achievements="Medals",Prestige="Prestige",Rankings="Ranks"}
 for i,tab in ipairs(tabs) do
  local b=button(nav,tab,"",UDim2.fromOffset(82,65),UDim2.new(),colors[1],function() choose(tab);resize();update(hud.data) end);buttons[tab]=b;b.LayoutOrder=i
  local icon=I.Icon(b,tabIcons[tab],43);icon.Position=UDim2.new(.5,-21,0,1)
  local label=text(b,"Caption",tabNames[tab],UDim2.new(1,0,0,18),UDim2.fromOffset(0,44),11);label.TextXAlignment=Enum.TextXAlignment.Center
 end
 shell:GetPropertyChangedSignal("Visible"):Connect(function() if shell.Visible then choose(selected);update(hud.data) end end)
 hud.focusWeapon=function() choose("Weapons");update(hud.data) end;hud.focusUnit=function() choose("Units");update(hud.data) end
 net.State.OnClientEvent:Connect(update)
 net.Notice.OnClientEvent:Connect(function(message) if type(message)=="string" and message~="armory" then footer.Text=message end end)
 game:GetService("UserInputService").InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Escape then shell.Visible=false end end)
 local player=game.Players.LocalPlayer
 task.spawn(function() while gui.Parent do task.wait(.25);if shell.Visible then
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart");local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  local world=workspace:FindFirstChild("Battlefield");local plot=world and hud.data and world.Factories:FindFirstChild("Factory"..hud.data.plot)
  if not root or not h or h.Health<=0 or not plot or (root.Position-plot.UpgradeTerminal.Position).Magnitude>19 then shell.Visible=false end
 end end end)
 local elapsed=0
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.1 or not shell.Visible then return end;elapsed=0
  local top=content.AbsolutePosition.Y;local bottom=top+content.AbsoluteSize.Y;local budget=2
  for view,build in pairs(pendingPreviews) do
   if view:IsDescendantOf(content) and view.Parent.AbsolutePosition.Y<bottom and view.Parent.AbsolutePosition.Y+view.Parent.AbsoluteSize.Y>top then
    pendingPreviews[view]=nil;build();budget-=1;if budget==0 then break end
   end
  end
 end)
 choose(selected);resize();update(hud.data)
end
return A
