local C=require(script.Parent.Config)
local M=require(script.Parent.Models)
local P=M.Palette
local S={}
function S.Build(parent)
 for i=1,16 do
  local quadrant=math.floor((i-1)/4);local a=math.pi/4+quadrant*math.pi/2+(i%4-1.5)*.13
  local radius=120+(i%4)*30;local cf=CFrame.new(math.sin(a)*radius,0,math.cos(a)*radius)*CFrame.Angles(0,a,0)
  local def=C.Salvage.credits
  local node=M.Model(parent,"Deposit"..i);node:SetAttribute("Charges",def.charges);node:SetAttribute("ResourceKind","credits")
  local target=M.Part(node,"CreditCore",Vector3.one,cf*CFrame.new(0,4,0),P.dark);target.Transparency=1;target.CanCollide=false;target.CanQuery=false
  M.Part(node,"CacheBase",Vector3.new(6,1,6),cf*CFrame.new(0,.5,0),P.dark)
  for _,x in ipairs({-2.6,2.6}) do M.Part(node,"CacheGuard",Vector3.new(.5,4,5),cf*CFrame.new(x,2,0),P.steel) end
  for j=1,5 do
   local block=M.Glow(node,"CreditBlock",Vector3.new(1.7,1.1,1.7),cf*CFrame.new((j%2-.5)*2,1.4+math.floor(j/2)*1.2,0)*CFrame.Angles(0,j*.25,0),def.color)
   block.CanCollide=false
  end
  M.Prompt(target,"Collect +30 CR","CREDIT CACHE",.45)
  M.Label(target,"+30 CR",def.color,130).Parent.MaxDistance=85
  local light=Instance.new("PointLight");light.Color=def.color;light.Brightness=1.2;light.Range=18;light.Parent=target
 end
end
return S
