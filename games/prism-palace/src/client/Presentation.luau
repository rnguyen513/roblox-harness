local Run=game:GetService('RunService')
local Tween=game:GetService('TweenService')
local U=require(script.Parent.UI)
local Icons=require(script.Parent.Icons)
local C=require(game.ReplicatedStorage.Prism.Config)
local M={}
function M.Start(canvas,settings)
 local c=U.Colors;local nav=canvas.Navigation
 nav.Position=UDim2.fromOffset(1090,78);nav.Size=UDim2.fromOffset(166,224)
 local entries={{'Catalog','Collection','columns'},{'Home','My office','penthouse'},{'Goals','Milestones','crown'},{'Settings','Settings','chandelier'},{'Construction','Build & decor','columns'}}
 for _,entry in ipairs(entries) do
  local button=nav[entry[1]];button.Text='';button.Size=UDim2.fromOffset(148,43)
  local art=U.Frame(button,'Icon',9,8,27,27);art.BackgroundTransparency=1
  Icons.Draw(art,entry[3],entry[1]=='Catalog' and c.Ink or c.Teal,27)
  U.Text(button,'Label',entry[2],44,9,99,26,12,entry[1]=='Catalog' and c.Ink or c.White,Enum.Font.GothamBold)
 end
 local function arrange()
  local n=0;for _,entry in ipairs(entries) do local b=nav[entry[1]];if b.Visible then b.Position=UDim2.fromOffset(9,9+n*51);n+=1 end end
  nav.Size=UDim2.fromOffset(166,n*51+10)
 end
 nav.Home:GetPropertyChangedSignal('Visible'):Connect(arrange);arrange()
 canvas.Wallet.Eyebrow.Text='RESORT BALANCE'
 canvas.Wallet.Balance.Size=UDim2.fromOffset(230,34)
 local title=canvas.Objective.Eyebrow;title.Text='YOUR NEXT MILESTONE'
 -- A live progress line communicates accumulation without requiring another menu.
 local objectiveTrack=U.Frame(canvas.Objective,'ObjectiveTrack',15,96,235,3,c.Ink)
 local objectiveFill=U.Frame(objectiveTrack,'Fill',0,0,0,3,c.Teal)
 local unlock=U.Frame(canvas,'UnlockCard',417,99,446,94,c.Panel);unlock.Visible=false;unlock.ZIndex=35;U.Stroke(unlock,c.Teal,.15,2)
 local art=U.Frame(unlock,'Art',13,13,66,66,c.Ink)
 local heading=U.Text(unlock,'Heading','NOW OPEN',95,12,326,18,10,c.Teal,Enum.Font.GothamBold)
 local name=U.Text(unlock,'Name','',95,33,326,26,19,c.White,Enum.Font.GothamBold)
 local reward=U.Text(unlock,'Reward','',95,64,326,18,12,c.Gold)
 local number=canvas.Wallet.Balance;local displayed=game.Players.LocalPlayer:GetAttribute('Cash') or 250;local target=displayed
 local timer=0;local serial=0
 Run.RenderStepped:Connect(function(dt)
  if settings.reduceMotion then displayed=target else displayed+=(target-displayed)*math.min(1,dt*11) end
  if math.abs(target-displayed)<.5 then displayed=target end
  timer+=dt;if timer>.06 then timer=0;number.Text=C.Money(math.floor(displayed+.5)) end
 end)
 return {
  SetCash=function(value) target=value;if value<displayed or settings.reduceMotion then displayed=value end end,
  SetObjective=function(ratio) objectiveFill.Size=UDim2.fromOffset(math.clamp(ratio or 0,0,1)*235,3) end,
  ShowUnlock=function(id)
   local item=C.ById[id];if not item then return end
   serial+=1;local token=serial;art:ClearAllChildren();U.Corner(art,14);Icons.Draw(art,item.kind,C.Colors[item.color],66)
   name.Text=item.name;reward.Text='+'..C.Money(item.income)..' / sec base income  ·  Visit to play'
   unlock.Visible=true;unlock.Position=UDim2.fromOffset(417,settings.reduceMotion and 99 or 89)
   for _,o in ipairs(unlock:GetDescendants()) do if o:IsA('GuiObject') then o.ZIndex=36 end end
   if not settings.reduceMotion then Tween:Create(unlock,TweenInfo.new(.3,Enum.EasingStyle.Quart),{Position=UDim2.fromOffset(417,99)}):Play() end
   task.delay(4,function() if serial==token then unlock.Visible=false end end)
  end,
 }
end
return M
