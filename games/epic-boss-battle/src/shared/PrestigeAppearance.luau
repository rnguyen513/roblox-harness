local C=require(script.Parent.Config)
local A={}
local function tint(root,color,fraction)
 for _,p in ipairs(root:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<1 then
   local original=p:GetAttribute("BaseColor") or p.Color;p:SetAttribute("BaseColor",original)
   if p.Material~=Enum.Material.Neon and p.Material~=Enum.Material.Glass then p.Color=original:Lerp(color,fraction) end
   local surface=p:FindFirstChildOfClass("SurfaceAppearance")
   if surface then local base=surface:GetAttribute("BaseTint") or surface.Color;surface:SetAttribute("BaseTint",base);surface.Color=base:Lerp(color,fraction*.8) end
  end
 end
end
function A.Factory(plot,d)
 local p=d.prestige or 0;plot:SetAttribute("Prestige",p)
 local color=p>0 and C.PrestigeTier(p).color or Color3.fromRGB(109,123,137)
 for _,name in ipairs({"Built","CommandCenter","UpgradeTerminal","MasterTerminalDetails"}) do local part=plot:FindFirstChild(name);if part then tint(part,color,p>0 and .65 or 0) end end
 -- Architectural trim carries the tier color without flooding the arena with light.
 local old=plot:FindFirstChild("PrestigeLighting")
 if p==0 then if old then old:Destroy() end
 elseif not old or old:GetAttribute("Tier")~=p then
  if old then old:Destroy() end
  local M=require(script.Parent.Models);local cf=require(script.Parent.World).PlotFrame(plot:GetAttribute("Index"));local fx=M.Model(plot,"PrestigeLighting");fx:SetAttribute("Tier",p)
  local function glow(name,size,pos,light)
   local part=M.Glow(fx,name,size,cf*CFrame.new(pos),color);part.CanQuery=false
   if light then local l=Instance.new("PointLight");l.Color=color;l.Brightness=p>=3 and 1.3 or .7;l.Range=22;l.Shadows=false;l.Parent=part end
   return part
  end
  for _,x in ipairs({-46.7,46.7}) do
   glow("PrestigeEave",Vector3.new(.35,.35,103),Vector3.new(x,32.2,0))
   glow("PrestigeFoundation",Vector3.new(.4,.3,103),Vector3.new(x,1.8,0))
   for _,z in ipairs({-49,49}) do glow("PrestigePillar",Vector3.new(.3,29,.3),Vector3.new(x,16,z));glow("PrestigeBeacon",Vector3.new(.9,.7,.9),Vector3.new(x,32.8,z),true) end
  end
  glow("PrestigeCrown",Vector3.new(24,.4,.4),Vector3.new(0,14.8,-49.8))
  for floor=0,math.ceil(p/6)-1 do local y=8+floor*32
   for _,z in ipairs({79.4,136.6}) do glow("FoundryEdge",Vector3.new(199,.35,.35),Vector3.new(0,y,z)) end
   for _,x in ipairs({-99.5,99.5}) do glow("FoundryEdge",Vector3.new(.35,.35,56),Vector3.new(x,y,108)) end
   for _,x in ipairs({-92,0,92}) do glow("FoundryTierLight",Vector3.new(1,.3,1),Vector3.new(x,y+5,132),true) end
  end
 end
 for _,item in ipairs(plot:GetDescendants()) do
  if item:IsA("BasePart") and (item.Name=="GateStrip" or item.Name=="GuideLight" or item.Name=="ConsoleBeacon" or item.Name=="PrestigeFlowRail") then
   local base=item:GetAttribute("PrestigeBaseColor") or item.Color;item:SetAttribute("PrestigeBaseColor",base);item.Color=p>0 and color or base
  end
 end
 local sign=plot:FindFirstChild("PrestigePlaque",true)
 if sign then sign.Sign.TextLabel.Text=p>0 and C.PrestigeTier(p).name.." • PRESTIGE "..p or "FOUNDRY COMMAND";sign.Sign.TextLabel.TextColor3=color end
end
function A.Unit(model,kind,prestige,mutated)
 prestige=prestige or 0
 -- Keep the new armor textures readable; emissive effects carry the bold tier color.
 if prestige>0 then tint(model,C.PrestigeTier(prestige).color,model:GetAttribute("PolishedTemplate") and .28 or .75) end
 local special,rank=C.Specialty({prestige=prestige},kind)
 if special then
  tint(model,special.color,model:GetAttribute("PolishedTemplate") and .3 or .7);model:SetAttribute("Specialty",special.name)
 end
 if mutated then
  model:ScaleTo(model:GetScale()*2)
  for _,p in ipairs(model:GetDescendants()) do
   for _,key in ipairs({"HipHeight","ShoulderHeight","ShoulderWidth"}) do local n=p:GetAttribute(key);if n then p:SetAttribute(key,n*2) end end
  end
  tint(model,Color3.fromRGB(255,166,31),.8)
  local h=Instance.new("Highlight");h.Name="MutationGlow";h.FillColor=Color3.fromRGB(255,168,31);h.FillTransparency=.72;h.OutlineColor=Color3.fromRGB(255,234,89);h.OutlineTransparency=.12;h.DepthMode=Enum.HighlightDepthMode.Occluded;h.Parent=model
  local light=Instance.new("PointLight");light.Color=h.FillColor;light.Brightness=1.2;light.Range=18;light.Parent=model.PrimaryPart
  local aura=Instance.new("ParticleEmitter");aura.Name="MutationAura";aura.Texture="rbxasset://textures/particles/sparkles_main.dds";aura.Color=ColorSequence.new(Color3.fromRGB(255,240,80),Color3.fromRGB(255,116,19));aura.LightEmission=1;aura.Rate=14;aura.Lifetime=NumberRange.new(.6,1.2);aura.Speed=NumberRange.new(2,5);aura.SpreadAngle=Vector2.new(180,180);aura.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.5),NumberSequenceKeypoint.new(1,0)});aura.Parent=model.PrimaryPart
 end
end
return A
