-- Construct only the trunks and branches serving purchased production machines.
local C=require(script.Parent.Config)
local M=require(script.Parent.Models)
local P=M.Palette
local B={}
function B.Render(plot,d,cf,color)
 local owned={};local signature={};local sides={};local rear
 for _,u in ipairs(C.Units) do if d.machines[u.machine] then
  local def=C.ById[u.machine];table.insert(owned,def);table.insert(signature,def.id)
  local side=math.sign(def.x);sides[side]=math.min(sides[side] or 35,def.z);rear=math.max(rear or -52,def.z+11)
 end end
 for id in pairs(d.machines) do local def=C.ById[id];if def and def.prestige then rear=math.max(rear or -52,24);table.insert(signature,id) end end
 table.sort(signature)
 local key=table.concat(signature,",");local belt=plot.Conveyors
 if belt:GetAttribute("Layout")==key then return end
 belt:ClearAllChildren();belt:SetAttribute("Layout",key)
  local function conveyor(name,a,b,width,color)
   local delta=b-a;local center=(a+b)/2;local localCF=CFrame.lookAt(center,b)
   local railHeight=math.abs(delta.X)>math.abs(delta.Z) and .3 or .22
   local bed=M.Part(belt,name,Vector3.new(width,.45,delta.Magnitude),cf*localCF,P.dark,Enum.Material.DiamondPlate)
   bed:SetAttribute("Conveyor",true);bed:SetAttribute("Length",delta.Magnitude)
   bed.AssemblyLinearVelocity=(cf:VectorToWorldSpace(delta.Unit))*9
   for _,side in ipairs({-1,1}) do
    local rail=M.Part(belt,"ConveyorRail",Vector3.new(.22,.3,delta.Magnitude),cf*localCF*CFrame.new(side*(width/2+.12),railHeight,0),P.edge);rail.CanCollide=false
    local light=M.Glow(belt,"FlowRail",Vector3.new(.1,.06,delta.Magnitude),cf*localCF*CFrame.new(side*(width/2-.3),.4,0),color);light.CanCollide=false
   end
   for z=-delta.Magnitude/2+1,delta.Magnitude/2-1,2 do
    local slat=M.Part(belt,"MovingTread",Vector3.new(width-.5,.08,.3),cf*localCF*CFrame.new(0,.30,z),P.edge)
    slat.CanCollide=false;slat:SetAttribute("Origin",slat.CFrame);slat:SetAttribute("Direction",cf:VectorToWorldSpace(delta.Unit));slat:SetAttribute("Span",2)
   end
   return bed
  end

 local function junction(name,x,z)
  local tile=M.Part(belt,name,Vector3.new(3,.45,3),cf*CFrame.new(x,1.35,z),P.dark,Enum.Material.DiamondPlate);tile:SetAttribute("Conveyor",true)
  M.Glow(belt,"JunctionLight",Vector3.new(.4,.08,.4),cf*CFrame.new(x,1.62,z),P.cyan)
 end
 junction("CoreDropJunction",0,35)
 if rear then conveyor("CentralDeploymentBelt",Vector3.new(0,1.35,rear),Vector3.new(0,1.35,-52),10,color) end
 for _,side in ipairs({-1,1}) do if sides[side] then
  conveyor("CoreDistribution",Vector3.new(side*1.5,1.35,35),Vector3.new(side*34.5,1.35,35),3,P.cyan)
  junction("CoreCorner",side*36,35)
  conveyor("CoreSupplyBelt",Vector3.new(side*36,1.35,33.5),Vector3.new(side*36,1.35,sides[side]-1.5),3,P.cyan)
 end end
 for _,def in ipairs(owned) do
  local side=math.sign(def.x)
  conveyor("Input_"..def.id,Vector3.new(side*34.5,1.35,def.z),Vector3.new(side*33,1.35,def.z),3,P.cyan)
  conveyor("Output_"..def.id,Vector3.new(side*15,1.35,def.z+9),Vector3.new(side*5,1.35,def.z+9),4,color)
  local port=M.Part(belt,"CoreReceiver",Vector3.new(.5,2.5,3.5),cf*CFrame.new(side*32.8,2.5,def.z),P.dark);port.CanCollide=false
  M.Glow(belt,"CoreReceiverLight",Vector3.new(.55,1.2,2),cf*CFrame.new(side*32.8,2.5,def.z),P.cyan)
 end
end
return B
