local M=require(game.ReplicatedStorage.EpicBossBattle.Models)
local C=require(game.ReplicatedStorage.EpicBossBattle.Config)
local fixture=Instance.new('Folder');fixture.Name='GeometryQA';fixture.Parent=game.ServerStorage
for i,u in ipairs(C.Units) do M.Unit(fixture,u.id,Color3.new(1,1,1)):PivotTo(CFrame.new(i*300,0,1000)) end
for i=1,4 do M.Boss(fixture,i,C.Bosses[i]):PivotTo(CFrame.new(i*300,0,2000)) end
local groups={};local parts=0
for _,container in ipairs({workspace.Battlefield.Factories.Factory1,fixture}) do for _,p in ipairs(container:GetDescendants()) do
 if p:IsA('Part') and p.Shape==Enum.PartType.Block and p.Transparency<.99 then
  parts+=1
  local axes={p.CFrame.RightVector,p.CFrame.UpVector,-p.CFrame.LookVector};local sizes={p.Size.X,p.Size.Y,p.Size.Z}
  for axis=1,3 do for _,sign in ipairs({-1,1}) do
   local n=axes[axis]*sign;local pos=p.Position+n*sizes[axis]/2;local a=axis%3+1;local b=a%3+1
   local key=string.format('%.3f,%.3f,%.3f',n.X+0,n.Y+0,n.Z+0)
   groups[key]=groups[key] or {};table.insert(groups[key],{p=p,n=n,d=pos:Dot(n),pos=pos,a=axes[a],b=axes[b],w=sizes[a],h=sizes[b]})
  end end
 end
end end
local counts={};local samples={}
for _,faces in pairs(groups) do
 table.sort(faces,function(a,b) return a.d<b.d end)
 for i,a in ipairs(faces) do for j=i+1,#faces do local b=faces[j];if b.d-a.d>.016 then break end
  local straight=math.abs(a.a:Dot(b.a))>.9999;local swapped=math.abs(a.a:Dot(b.b))>.9999
  if a.p~=b.p and a.n:Dot(b.n)>.99999 and (straight or swapped) then
   local bw=straight and b.w or b.h;local bh=straight and b.h or b.w
   local x=b.pos:Dot(a.a)-a.pos:Dot(a.a);local y=b.pos:Dot(a.b)-a.pos:Dot(a.b)
   local w=math.min(a.w/2,x+bw/2)-math.max(-a.w/2,x-bw/2);local h=math.min(a.h/2,y+bh/2)-math.max(-a.h/2,y-bh/2)
   if w>.06 and h>.06 then local key=a.p.Parent.Name..'.'..a.p.Name..' / '..b.p.Parent.Name..'.'..b.p.Name;counts[key]=(counts[key] or 0)+1
    if #samples<150 then table.insert(samples,{a=a.p:GetFullName(),b=b.p:GetFullName(),area=w*h,normal=tostring(a.n)}) end
   end
  end
 end end
end
fixture:Destroy()
return {passed=next(counts)==nil,counts=counts,parts=parts,samples=samples}
