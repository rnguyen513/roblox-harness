local U=require(script.Parent.UI)
local D=require(game.ReplicatedStorage.Prism.Development)
local C=require(game.ReplicatedStorage.Prism.Config)
local M={}
function M.Start(canvas,openMenu,closeMenus,guidance,send)
 local player=game.Players.LocalPlayer;local c=U.Colors
 local function decoded(key) local ok,result=pcall(game.HttpService.JSONDecode,game.HttpService,player:GetAttribute(key) or '{}');return ok and result or {} end
 local nav=U.Button(canvas.Navigation,'Construction','BUILD & DECORATE',9,215,148,43,c.Raised)
 local panel=U.Frame(canvas.MenuShade,'DevelopmentPanel',225,83,830,558,c.Panel);panel.Visible=false;U.Stroke(panel,c.Teal,.25)
 U.Text(panel,'Title','Build your palace',24,19,700,35,27,c.Gold,Enum.Font.GothamBold)
 local subtitle=U.Text(panel,'Subtitle','12 projects · 64 optional furnishings · 4 floors',24,58,750,25,13,c.Muted)
 local close=U.Button(panel,'Close','×',772,16,36,36,c.Raised);close.TextColor3=c.White;close.Activated:Connect(closeMenus)
 local filters={};local selected=0
 local list=U.New('ScrollingFrame',panel,{Name='Projects',Position=UDim2.fromOffset(22,136),Size=UDim2.fromOffset(786,366),CanvasSize=UDim2.fromOffset(0,0),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=c.Teal})
 U.Text(panel,'Hint','Mark a destination, then walk there and hold E to purchase. Decorations persist through prestige.',24,515,770,28,12,c.Muted).TextWrapped=true
 local function refresh()
  local structures,decor=decoded('Structures'),decoded('Decorations');local count=player:GetAttribute('BuiltCount') or 0;local cash=player:GetAttribute('Cash') or 0
  local have=0;for _ in pairs(decor) do have+=1 end;local secrets=0;for _ in pairs(decoded('Secrets')) do secrets+=1 end
  subtitle.Text='4 floors  /  '..have..' of 64 furnishings collected  /  '..(player:GetAttribute('PlotId')==0 and 'Claim an empty plot to begin' or secrets..'/5 hidden visitors found')
  list:ClearAllChildren();local row=0
  for _,def in ipairs(D.All) do
   if (selected==0 and not def.kind) or def.floor==selected then
    local owned=def.kind and decor[def.id] or not def.kind and structures[def.id]
    local missing=def.requires and D.Missing(structures,def.requires)
    local unlocked=not missing and count>=(def.count or 0)
    local button=U.Button(list,def.id,'',0,row*82,774,74,c.Raised);button:SetAttribute('ProjectId',def.id)
    local color=owned and c.Teal or def.kind and c.Pink or c.Gold
    local stripe=U.Frame(button,'Accent',0,9,4,56,color)
    U.Text(button,'Title',def.name,18,8,530,24,16,c.White,Enum.Font.GothamBold)
    local status=owned and (def.kind and 'COLLECTED · restores when its floor is rebuilt' or 'BUILT') or missing and 'Requires '..missing.name or count<(def.count or 0) and 'Unlocks after '..def.count..' attractions' or C.Money(def.cost)..'  ·  '..(cash>=def.cost and 'Ready to build' or 'Save '..C.Money(def.cost-cash)..' more')
    U.Text(button,'Status',status,18,39,550,23,12,owned and c.Teal or c.Muted)
    U.Text(button,'Action',owned and 'OWNED' or 'LOCATE  →',611,24,148,24,12,color,Enum.Font.GothamBold)
    button.Activated:Connect(function()
     if owned then return end
     guidance.Mark(missing and missing.id or def.id);closeMenus()
    end)
    row+=1
   end
  end
  list.CanvasSize=UDim2.fromOffset(0,row*82)
  for i,button in pairs(filters) do button.BackgroundColor3=i==selected and c.Teal or c.Raised;button.TextColor3=i==selected and c.Ink or c.White end
  for _,o in ipairs(panel:GetDescendants()) do if o:IsA('GuiObject') then o.ZIndex=9 end end
 end
 for i=0,4 do
  local button=U.Button(panel,'Floor'..i,i==0 and 'STRUCTURES' or 'FLOOR '..i,24+i*155,95,146,31,i==0 and c.Teal or c.Raised);button.TextSize=12;filters[i]=button
  button.Activated:Connect(function() selected=i;list.CanvasPosition=Vector2.zero;refresh() end)
 end
 nav.Activated:Connect(function() refresh();openMenu(panel) end)
 for _,key in ipairs({'Structures','Decorations','BuiltCount','PlotId','Secrets'}) do player:GetAttributeChangedSignal(key):Connect(function() if panel.Visible then refresh() end end) end
 local lift=U.Frame(canvas.MenuShade,'LiftPanel',430,190,420,333,c.Panel);lift.Visible=false;U.Stroke(lift,c.Teal,.2)
 U.Text(lift,'Title','Panoramic express',22,18,370,35,24,c.Gold,Enum.Font.GothamBold)
 local names={'Grand casino','Upper gallery','Sky salons','Private reserve'}
 for i=1,4 do local button=U.Button(lift,'Floor'..i,i..'  /  '..names[i],22,66+(i-1)*49,376,40,i%2==0 and c.Gold or c.Teal);button.Activated:Connect(function() send('lift',i);closeMenus() end) end
 local cancel=U.Button(lift,'Close','Stay on this floor',22,278,376,32,c.Raised);cancel.TextColor3=c.White;cancel.Activated:Connect(closeMenus)
 refresh()
 return {OpenLift=function() openMenu(lift) end}
end
return M
