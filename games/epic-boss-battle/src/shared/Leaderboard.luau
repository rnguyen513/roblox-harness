local C=require(script.Parent.Config)
local L={}
function L.Rows(sessions)
 local rows={}
 for p,s in pairs(sessions) do if not s.closing then table.insert(rows,{name=p.DisplayName,userId=p.UserId,prestige=s.data.prestige or 0,bosses=s.data.bossKills,damage=s.data.damage}) end end
 table.sort(rows,function(a,b) if a.prestige~=b.prestige then return a.prestige>b.prestige elseif a.bosses~=b.bosses then return a.bosses>b.bosses elseif a.damage~=b.damage then return a.damage>b.damage else return a.userId<b.userId end end)
 return rows
end
function L.Build(world)
 local M=require(script.Parent.Models);local model=M.Model(world,"Leaderboard")
 local cf=CFrame.lookAt(Vector3.new(105,0,105),Vector3.new(0,0,0))
 for _,x in ipairs({-17,17}) do M.Part(model,"Pylon",Vector3.new(2,27,2),cf*CFrame.new(x,12,1.7),M.Palette.steel) end
 local board=M.Part(model,"Board",Vector3.new(40,18,1),cf*CFrame.new(0,19,0),M.Palette.dark)
 M.Glow(model,"HeaderLight",Vector3.new(40,.3,1.2),cf*CFrame.new(0,28.2,0),M.Palette.cyan)
 local gui=Instance.new("SurfaceGui");gui.Name="Rankings";gui.Face=Enum.NormalId.Front;gui.CanvasSize=Vector2.new(1200,540);gui.LightInfluence=0;gui.Parent=board
 local function label(name,y,height,size,text,color)
  local t=Instance.new("TextLabel");t.Name=name;t.Position=UDim2.fromOffset(30,y);t.Size=UDim2.new(1,-60,0,height);t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold;t.TextSize=size;t.TextColor3=color;t.TextXAlignment=Enum.TextXAlignment.Left;t.Text=text;t.Parent=gui;return t
 end
 label("Title",20,65,40,"COMMANDER RANKINGS",M.Palette.cyan)
 label("Subtitle",85,35,22,"THIS SERVER • LIFETIME RECORDS",M.Palette.white)
 label("Columns",135,40,23,"COMMANDER                      PRESTIGE     BOSSES     DAMAGE",M.Palette.gold)
 for i=1,4 do label("Row"..i,190+(i-1)*78,65,25,"—",M.Palette.white).Font=Enum.Font.Code end
 return model
end
function L.Update(world,sessions)
 local rows=L.Rows(sessions);local gui=world.Leaderboard.Board.Rankings
 for i=1,4 do local r=rows[i];gui["Row"..i].Text=r and string.format("%d. %-24s    %d       %s       %s",i,string.sub(r.name,1,20),r.prestige,C.Format(r.bosses),C.Format(r.damage)) or "—" end
 for p,s in pairs(sessions) do
  local stats=p:FindFirstChild("leaderstats")
  if not stats then stats=Instance.new("Folder");stats.Name="leaderstats";stats.Parent=p end
  for name,value in pairs({Prestige=s.data.prestige or 0,Bosses=s.data.bossKills,Damage=s.data.damage}) do
   local v=stats:FindFirstChild(name) or Instance.new("NumberValue");v.Name=name;v.Value=value;v.Parent=stats
  end
 end
end
return L
