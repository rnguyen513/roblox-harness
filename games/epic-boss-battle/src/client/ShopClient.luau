local Marketplace=game:GetService("MarketplaceService")
local Shared=game.ReplicatedStorage.EpicBossBattle
local Shop=require(Shared.Shop)
local M=require(Shared.Models)
local Client={};Client.__index=Client
function Client.new(net) return setmetatable({net=net,prices={}},Client) end
function Client:Price(id,kind,fallback)
 if id<=0 then return fallback,false end
 local key=kind.Name..":"..id;local cached=self.prices[key]
 if not cached or os.clock()>=cached.expires then
  cached={expires=os.clock()+30,price=cached and cached.price,available=false};self.prices[key]=cached
  task.spawn(function()
   local ok,info=pcall(function() return Marketplace:GetProductInfoAsync(id,kind) end)
   if ok then cached.price=info.PriceInRobux;cached.available=info.IsForSale==true and type(info.PriceInRobux)=="number";cached.expires=os.clock()+300 end
  end)
 end
 return cached.price,cached.available
end
function Client:Product(product) return self:Price(product.id,Enum.InfoType.Product,product.robux) end
function Client:Pass() return self:Price(Shop.Catalog.DamagePassId,Enum.InfoType.GamePass,Shop.Catalog.DamagePassPrice) end
function Client:BuyUpgrade(quote)
 self.net.Action:FireServer("shop",{toMax=quote.toMax,kind=quote.kind,id=quote.id,level=quote.level,prestige=quote.prestige,key=quote.key})
end
function Client.Premium(button)
 button.BackgroundColor3=Color3.fromRGB(16,15,12);button.TextColor3=button.Active and Color3.fromRGB(255,210,89) or Color3.fromRGB(146,126,78)
 local stroke=button:FindFirstChild("PremiumBorder")
 if not stroke then stroke=Instance.new("UIStroke");stroke.Name="PremiumBorder";stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;stroke.Thickness=1.5;stroke.Color=Color3.fromRGB(229,179,57);stroke.Parent=button end
 stroke.Transparency=button.Active and .1 or .65
 local group=button:FindFirstChild("PriceLabel")
 if group then group.Amount.TextColor3=button.TextColor3;group.RobuxIcon.ImageColor3=button.TextColor3 end
end
function Client.SetPrice(button,label,showRobux)
 local group=button:FindFirstChild("PriceLabel")
 if not group then
  group=Instance.new("Frame");group.Name="PriceLabel";group.BackgroundTransparency=1;group.AnchorPoint=Vector2.new(.5,.5);group.Position=UDim2.fromScale(.5,.5);group.Size=UDim2.fromOffset(0,22);group.AutomaticSize=Enum.AutomaticSize.X;group.Parent=button
  local layout=Instance.new("UIListLayout",group);layout.FillDirection=Enum.FillDirection.Horizontal;layout.VerticalAlignment=Enum.VerticalAlignment.Center;layout.Padding=UDim.new(0,5);layout.SortOrder=Enum.SortOrder.LayoutOrder
  local icon=Instance.new("ImageLabel");icon.Name="RobuxIcon";icon.BackgroundTransparency=1;icon.Size=UDim2.fromOffset(18,18);icon.Image="rbxasset://textures/ui/common/robux@3x.png";icon.ImageColor3=button.TextColor3;icon.LayoutOrder=1;icon.Parent=group
  local value=Instance.new("TextLabel");value.Name="Amount";value.BackgroundTransparency=1;value.Size=UDim2.fromOffset(0,22);value.AutomaticSize=Enum.AutomaticSize.X;value.Font=button.Font;value.TextSize=button.TextSize;value.TextColor3=button.TextColor3;value.LayoutOrder=2;value.Parent=group
 end
 button.Text="";group.RobuxIcon.Visible=showRobux;group.Amount.Text=label
end
function Client.CreditModel(parent)
 local model=M.Model(parent,"CreditSupply")
 for i=1,3 do for j=1,i+1 do
  M.Cylinder(model,"CreditChip",Vector3.new(.35,2.3,2.3),CFrame.new((i-2)*2.5,j*.38,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(255,195,55),Enum.Material.Metal)
 end end
 local sign=M.Part(model,"CreditMark",Vector3.new(5,2,.3),CFrame.new(0,3,1),M.Palette.dark)
 M.Surface(sign,"CREDITS",M.Palette.gold)
 model.WorldPivot=CFrame.new();return model
end
return Client
