-- Ten aligned level columns per page; never allocate one control per lifetime level.
local R={}
function R.PageSize(width) return width<900 and 5 or 10 end
local white=Color3.fromRGB(233,242,255)
function R.Make(row,button,text)
 row.frame.Info.Visible=false;row.isUnitRow=true;row.frame:SetAttribute("UnitRow",true);row.frame.Preview.Position=UDim2.fromOffset(8,25);row.caption.Visible=false;row.fill.Parent.Visible=false
 row.levelText=text(row.frame,"LevelCount","",UDim2.fromOffset(130,22),UDim2.new(),13,white)
 row.cells={}
 for i=1,10 do
  local b=button(row.frame,"Level"..i,"",UDim2.fromOffset(30,34),UDim2.new(),row.color,function() if row.action then row.action() end end)
  b.TextSize=12;local border=Instance.new("UIStroke",b);border.Name="NextLevel";border.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;border.Color=white;border.Thickness=2;border.Enabled=false
  row.cells[i]=b
 end
 function row.layout()
  local w=row.frame.AbsoluteSize.X;local narrow=w<900;row.pageSize=R.PageSize(w)
  row.frame.Preview.Size=UDim2.fromOffset(narrow and 82 or 110,narrow and 64 or 124)
  row.frame.Preview.Position=UDim2.fromOffset(6,narrow and 8 or 30)
  row.name.Position=UDim2.fromOffset(narrow and 96 or 126,12);row.name.Size=UDim2.new(1,narrow and -164 or -420,0,25);row.name.TextSize=14
  row.detail.Position=UDim2.fromOffset(narrow and 96 or 126,42);row.detail.Size=UDim2.new(1,narrow and -164 or -410,0,25);row.detail.TextSize=12
  row.levelText.Position=UDim2.fromOffset(narrow and 96 or 126,narrow and 61 or 127)
  row.toggle.Size=UDim2.fromOffset(44,44);row.toggle.Position=narrow and UDim2.new(1,-56,0,40) or UDim2.fromOffset(36,126)
  local left=narrow and 12 or 126;local available=narrow and w-24 or w-398
  local width=math.min(48,math.floor((available-(row.pageSize-1)*6)/row.pageSize))
  for i,b in ipairs(row.cells) do b.Visible=i<=row.pageSize;b.Size=UDim2.fromOffset(width,44);b.Position=UDim2.fromOffset(left+(i-1)*(width+6),narrow and 86 or 78) end
  local y=narrow and 140 or 25
  if narrow then
   local space=w-34;local one=math.floor(space*.35);local two=math.floor(space*.26)
   row.buy.Position=UDim2.fromOffset(12,y);row.buy.Size=UDim2.fromOffset(one,44)
   row.pay.Position=UDim2.fromOffset(17+one,y);row.pay.Size=UDim2.fromOffset(two,44)
   row.maxPay.Position=UDim2.fromOffset(22+one+two,y);row.maxPay.Size=UDim2.fromOffset(space-one-two,44)
  else
   row.buy.Position=UDim2.new(1,-252,0,y);row.buy.Size=UDim2.fromOffset(112,44)
   row.pay.Position=UDim2.new(1,-132,0,y);row.pay.Size=UDim2.fromOffset(112,44)
   row.maxPay.Position=UDim2.new(1,-252,0,83);row.maxPay.Size=UDim2.fromOffset(232,44)
  end
  row.buy.TextSize=narrow and 11 or 12;row.pay.TextSize=narrow and 11 or 12;row.maxPay.TextSize=narrow and 10 or 12
 end
 row.frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(row.layout);task.defer(row.layout)
end
function R.Update(row,level,cap,page,unlocked)
 if row.layout then row.layout() end
 row.detail.Text=string.gsub(row.detail.Text,"  ·  %d+/%d+$","")
 row.levelText.Text=level.." / "..cap
 for i,b in ipairs(row.cells) do
  local n=page*(row.pageSize or 10)+i;local earned=n<=level;local nextLevel=n==level+1 and unlocked and n<=cap
  b.Text=n<=cap and tostring(n) or "—";b.Active=nextLevel
  b.BackgroundColor3=earned and row.color or Color3.fromRGB(38,49,67);b.BackgroundTransparency=n>cap and .7 or earned and 0 or .3
  b.TextColor3=earned and Color3.fromRGB(12,23,35) or n<=cap and Color3.fromRGB(148,169,194) or Color3.fromRGB(71,84,103)
  b.NextLevel.Enabled=nextLevel;b:SetAttribute("Earned",earned);b:SetAttribute("Level",n)
 end
 end
return R
