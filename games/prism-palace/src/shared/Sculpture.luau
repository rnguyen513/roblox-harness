-- A source-authored Art Deco centerpiece. No external asset or generation service required.
local S={}
function S.Peacock(A,parent,position,scale)
 local model=Instance.new("Model");model.Name="Jewel Peacock";model.Parent=parent
 local gold=Color3.fromRGB(222,182,105);local teal=Color3.fromRGB(52,208,190);local purple=Color3.fromRGB(149,88,198)
 local function ellipsoid(name,size,offset,color,angle,material)
  local part=A.Part(model,name,size*scale,CFrame.new(position+offset*scale)*CFrame.Angles(0,0,angle or 0),color,material or Enum.Material.Metal)
  local mesh=Instance.new("SpecialMesh");mesh.MeshType=Enum.MeshType.Sphere;mesh.Parent=part
  part.CanCollide=false;part.Reflectance=.12;return part
 end
 for j=-6,6 do
  local angle=j*math.rad(12)
  local unit=Vector3.new(math.sin(angle),math.cos(angle),0)
  ellipsoid("Engraved gold feather",Vector3.new(.95,6.5,.24),unit*3.3+Vector3.new(0,.7,0),gold,-angle)
  ellipsoid("Feather inlay",Vector3.new(.67,4.8,.11),unit*3.8+Vector3.new(0,.7,.14),j%2==0 and teal or purple,-angle)
  ellipsoid("Jewel setting",Vector3.new(1.05,1.35,.3),unit*5.8+Vector3.new(0,.7,.21),gold,-angle)
  ellipsoid("Peacock eye jewel",Vector3.new(.68,.88,.35),unit*5.8+Vector3.new(0,.7,.4),j%2==0 and teal or purple,-angle,Enum.Material.Glass)
  ellipsoid("Feather shaft",Vector3.new(.07,5.7,.08),unit*3.0+Vector3.new(0,.7,.24),gold,-angle)
 end
 ellipsoid("Sculpted body",Vector3.new(1.8,2.8,1.8),Vector3.new(0,1.7,1.1),gold)
 for _,side in ipairs({-1,1}) do
  ellipsoid("Folded wing",Vector3.new(.48,2.4,1.35),Vector3.new(side*.73,1.7,1.42),teal,side*.2)
  ellipsoid("Bird leg",Vector3.new(.19,1.3,.19),Vector3.new(side*.42,.15,1.1),gold)
  ellipsoid("Bird foot",Vector3.new(.48,.14,.9),Vector3.new(side*.42,-.43,1.38),gold)
 end
 for j=1,8 do ellipsoid("Curved neck",Vector3.new(.62,.7,.65),Vector3.new(.12*math.sin(j*.5),2.6+j*.32,1.15+math.sin(j*.32)*.45),gold) end
 ellipsoid("Peacock head",Vector3.new(.9,.85,1.12),Vector3.new(0,5.34,1.5),gold)
 ellipsoid("Sculpted beak",Vector3.new(.43,.31,.88),Vector3.new(0,5.22,2.19),gold)
 for _,side in ipairs({-1,1}) do ellipsoid("Obsidian eye",Vector3.new(.12,.16,.17),Vector3.new(side*.43,5.4,1.66),Color3.fromRGB(17,26,38)) end
 for j=-1,1 do
  ellipsoid("Crest stem",Vector3.new(.06,.6,.06),Vector3.new(j*.23,5.92,1.44),gold,-j*.3)
  ellipsoid("Crest jewel",Vector3.new(.24,.32,.2),Vector3.new(j*.31,6.22,1.44),teal,-j*.3,Enum.Material.Glass)
 end
 return model
end
return S
