-- Inset only overlapping, coplanar block faces. Meshes and non-overlapping joins stay intact.
-- This runs when geometry is constructed, never per frame.
local G={}
local function separate(root)
 local groups={};local order={};local serial=0
 for _,p in ipairs(root:GetDescendants()) do
  if p:IsA("Part") and p.Shape==Enum.PartType.Block and p.Transparency<.99 then
   serial+=1;order[p]=serial
   local axes={p.CFrame.RightVector,p.CFrame.UpVector,-p.CFrame.LookVector};local sizes={p.Size.X,p.Size.Y,p.Size.Z}
   for axis=1,3 do for _,sign in ipairs({-1,1}) do
    local n=axes[axis]*sign;local pos=p.Position+n*sizes[axis]/2;local a=axis%3+1;local b=a%3+1
    local key=string.format("%d,%d,%d",math.round(n.X*1000),math.round(n.Y*1000),math.round(n.Z*1000))
    groups[key]=groups[key] or {}
    table.insert(groups[key],{p=p,n=n,d=pos:Dot(n),pos=pos,a=axes[a],b=axes[b],w=sizes[a],h=sizes[b],axis=axis,sign=sign})
   end end
  end
 end
 local changes={}
 for _,faces in pairs(groups) do
  table.sort(faces,function(a,b) return a.d<b.d end)
  for i,a in ipairs(faces) do for j=i+1,#faces do
   local b=faces[j];if b.d-a.d>.018 then break end
   local straight=math.abs(a.a:Dot(b.a))>.9999;local swapped=math.abs(a.a:Dot(b.b))>.9999
   if a.p~=b.p and a.n:Dot(b.n)>.99999 and (straight or swapped) then
    local bw=straight and b.w or b.h;local bh=straight and b.h or b.w
    local x=(b.pos-a.pos):Dot(a.a);local y=(b.pos-a.pos):Dot(a.b)
    local w=math.min(a.w/2,x+bw/2)-math.max(-a.w/2,x-bw/2);local h=math.min(a.h/2,y+bh/2)-math.max(-a.h/2,y-bh/2)
    if w>.04 and h>.04 then
     local va=a.p.Size.X*a.p.Size.Y*a.p.Size.Z;local vb=b.p.Size.X*b.p.Size.Y*b.p.Size.Z
     local target=va<vb or va==vb and order[a.p]>order[b.p] and true or false
     local face=target and a or b
     local size=face.axis==1 and face.p.Size.X or face.axis==2 and face.p.Size.Y or face.p.Size.Z
     if size<=.14 then
      face=face==a and b or a
      size=face.axis==1 and face.p.Size.X or face.axis==2 and face.p.Size.Y or face.p.Size.Z
     end
     if size>.14 then changes[face.p]=changes[face.p] or {};changes[face.p][face.axis..":"..face.sign]=face end
    end
   end
  end end
 end
 local count=0
 for p,faces in pairs(changes) do
  local size=p.Size;local delta=Vector3.zero
  for _,face in pairs(faces) do
   local axis=face.axis==1 and Vector3.xAxis or face.axis==2 and Vector3.yAxis or Vector3.zAxis
   size-=axis*.045;delta-=axis*face.sign*.0225;count+=1
  end
  p.Size=size;p.CFrame*=CFrame.new(delta)
 end
 return count
end
function G.Separate(root)
 local total=0
 for _=1,3 do local n=separate(root);total+=n;if n==0 then break end end
 return total
end
return G
