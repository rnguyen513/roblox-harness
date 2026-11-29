from pathlib import Path
p=Path('games/prism-palace/src/server/init.server.luau');s=p.read_text().replace('local G=require(RS.Prism.Activities)','local G=require(RS.Prism.Activities)\nlocal Layout=require(RS.Prism.Layout)')
s=s.replace('local nextCombo=os.clock()-(d.lastHost or 0)<4 and math.min((d.combo or 0)+1,10) or 1\n p:SetAttribute("HostReward",math.floor((20+rate(d)*.65)*(1+nextCombo*.05)))','p:SetAttribute("HostReward",math.floor(35+rate(d)*1.8))\n p:SetAttribute("HostReadyAt",d.hostReadyAt or 0)\n p:SetAttribute("MasteryXP",Http:JSONEncode(d.masteryXP))')
s=s.replace('p:SetAttribute("Mastery",Http:JSONEncode(d.mastery));','if d.plot then local b=d.plot.Architecture:FindFirstChild("VaultBalance");if b then b.Sign.Text.Text="THE VAULT\\n"..C.Money(d.cash).."\\n"..(p:GetAttribute("SaveStatus") or "") end end\n p:SetAttribute("Mastery",Http:JSONEncode(d.mastery));')
s=s.replace('Vector3.new(0,5,29)','Layout.Office+Vector3.new(4,4.5,-4)')
s=s.replace('local v=root.Position-d.plot:GetAttribute("Origin");return math.abs(v.X)<48 and v.Z<46 and v.Z> -87','return Layout.Contains(root.Position-d.plot:GetAttribute("Origin"))')
pos=s.index('local function sign(plot,msg)')
s=s[:pos]+'''local function nearPoint(p,point,distance)
 local char=p.Character;local root=char and char:FindFirstChild("HumanoidRootPart");local hum=char and char:FindFirstChildOfClass("Humanoid")
 return root and hum and hum.Health>0 and (root.Position-point).Magnitude<=(distance or 10)
end
local function canAct(p,d)
 return d and not d.leaving and not closing and (not persistence or persistence:Healthy(profileKey(p)))
end
local function updateBlueprints(d)
 if not d.plot then return end
 for _,model in ipairs(d.plot.Blueprints:GetChildren()) do
  local n=model:GetAttribute("ItemIndex");local visible=n==d.count+1
  model:SetAttribute("Available",visible)
  for _,o in ipairs(model:GetDescendants()) do
   if o:IsA("BasePart") then o.Transparency=visible and 0 or 1;o.CanCollide=false
   elseif o:IsA("SurfaceGui") then o.Enabled=visible
   elseif o:IsA("ProximityPrompt") then o.Enabled=visible end
  end
 end
end
'''+s[pos:]
s=s.replace('local d=profiles[p];if not d or d.plot then return end','local d=profiles[p];if not canAct(p,d) or d.plot then return end')
s=s.replace('plot:GetAttribute("OwnerId")==0 and (not requested or requested==plot)','plot:GetAttribute("OwnerId")==0 and (not requested or requested==plot) and (requested=="restore" or nearPoint(p,plot.ClaimPad.Position,12))')
# Restore claims are trusted server lifecycle requests, never supplied by clients.
s=s.replace('(not requested or requested==plot) and (requested=="restore"','(not requested or requested=="restore" or requested==plot) and (requested=="restore"')
s=s.replace('if not chosen then tell(p,"All plots are occupied. Your progress is safe; join another server.");return end','if not chosen then tell(p,"Walk to a vacant palace entrance to claim it. If all four are occupied, your saved progress stays safe.");return end')
s=s.replace('publish(p);home(p);Telemetry.Onboarding','updateBlueprints(d);publish(p);home(p);Telemetry.Onboarding')
s=s.replace('"Your palace is ready. Welcome two guests to open Aurora Slots."','"Your office and vault are ready. Visit guest services, then install Aurora Arcade."')
s=s.replace('local d=profiles[p];if not d or not d.plot then tell(p,"Claim a plot to begin.");return end','local d=profiles[p];if not canAct(p,d) or not d.plot then tell(p,"Claim a palace to begin.");return end')
s=s.replace('if not nearPlot(p,d) then tell(p,"Return to your palace to welcome guests.");return end','if not nearPoint(p,d.plot.HostDesk.Position,10) then tell(p,"Visit guest services in your entrance pavilion.");return end')
s=s.replace('local now=os.clock();if now-(d.lastHost or 0)<.65 then return end\n d.combo=now-(d.lastHost or 0)<4 and math.min((d.combo or 0)+1,10) or 1;d.lastHost=now\n local earned=math.floor((20+rate(d)*.65)*(1+d.combo*.05));','local now=workspace:GetServerTimeNow();if now<(d.hostReadyAt or 0) then return end\n d.hostReadyAt=now+C.HostCooldown;d.lastHost=os.clock();d.combo=0\n local earned=math.floor(35+rate(d)*1.8);')
s=s.replace('if not d or not d.plot or not item then return end','if not canAct(p,d) or not d.plot or not item then return end')
s=s.replace('if not nearPlot(p,d) then tell(p,"Return to your palace before building.");return end','local plan=d.plot.Blueprints:FindFirstChild(id)\n if not plan or not nearPoint(p,plan.Anchor.Position,11) then tell(p,"Walk to the installation marker for "..item.name..".");return end')
s=s.replace('goals(p);publish(p);checkpoint(p)\n tell(p,item.name','updateBlueprints(d);goals(p);publish(p);checkpoint(p)\n tell(p,item.name')
s=s.replace('(root.Position-anchor.Position).Magnitude<=19','nearPoint(p,anchor.Position,11)')
s=s.replace('if not d or not item or not d.plot or item.index>d.count or d.activity then return end','if not canAct(p,d) or not item or not d.plot or item.index>d.count or d.activity then return end')
s=s.replace('local challenge=G.Make(id,seed);','local challenge=G.Make(id,seed,d.mastery[id] or 0);')
s=s.replace('local denominator=s.challenge.mode=="memory" and #s.challenge.sequence or 3','local denominator=G.Length(s.challenge)')
s=s.replace('local old=d.mastery[s.id] or 0;d.mastery[s.id]=math.max(old,stars);d.rounds+=1','local old=d.mastery[s.id] or 0\n local xp=math.max(10,score);d.masteryXP[s.id]=math.min(1e9,(d.masteryXP[s.id] or 0)+xp)\n local earnedStars=0;for i,threshold in ipairs(C.MasteryThresholds) do if d.masteryXP[s.id]>=threshold then earnedStars=i end end\n d.mastery[s.id]=math.max(old,earnedStars);d.rounds+=1')
s=s.replace('(30+rate(d)*5)*(0.35+score/100)','(50+rate(d)*15)*(0.5+score/100)').replace('math.max(0,stars-old)*math.floor(50+rate(d)*2)','math.max(0,d.mastery[s.id]-old)*math.floor(75+rate(d)*8)')
s=s.replace('best=d.mastery[s.id]','best=d.mastery[s.id],xp=xp,totalXP=d.masteryXP[s.id]')
s=s.replace('now-s.started>90','now-s.started>C.ActivityDuration').replace('workspace:GetServerTimeNow()-d.activity.started>90','workspace:GetServerTimeNow()-d.activity.started>C.ActivityDuration')
s=s.replace('local length=mode=="memory" and #s.challenge.sequence or 3','local length=G.Length(s.challenge)')
s=s.replace('if d.plot then home(p) elseif d.count>0 then claim(p) end','if d.plot then home(p) elseif d.count>0 or d.prestige>0 then claim(p,"restore") end')
start=s.index(' elseif verb=="home" then');end=s.index(' elseif verb=="theme"',start)
s=s[:start]+''' elseif verb=="home" or verb=="visit" or verb=="visitPlay" then
  tell(p,"Explore on foot. Use your directory to mark a destination.")
'''+s[end:]
s=s.replace('d.count==#C.Items and nearPlot(p,d) and not d.activity','d.count==#C.Items and starCount(d)>=20 and d.rounds>=25 and d.plot and nearPoint(p,d.plot.Architecture.OfficeTerminal.Position,11) and not d.activity')
s=s.replace('goals(p);publish(p);checkpoint(p);tell(p,C.LuxuryNames','updateBlueprints(d);goals(p);publish(p);checkpoint(p);tell(p,C.LuxuryNames')
s=s.replace('plot.ClaimPad.ClaimPrompt.Enabled=true;sign(plot,','plot.ClaimPad.ClaimPrompt.Enabled=true;for _,plan in ipairs(plot.Blueprints:GetChildren()) do for _,o in ipairs(plan:GetDescendants()) do if o:IsA("ProximityPrompt") then o.Enabled=false end end end;sign(plot,')
s=s.replace(' plot.HostDesk.HostPrompt.Triggered:Connect(function(p) local d=profiles[p];if d and d.plot==plot then host(p) end end)',''' plot.HostDesk.HostPrompt.Triggered:Connect(function(p) local d=profiles[p];if d and d.plot==plot then host(p) end end)
 for _,plan in ipairs(plot.Blueprints:GetChildren()) do
  plan.Anchor.BuildPrompt.Triggered:Connect(function(p) local d=profiles[p];if d and d.plot==plot then buy(p,plan.Name) end end)
 end
 plot.Architecture.OfficeTerminal.OfficePrompt.Triggered:Connect(function(p)
  local d=profiles[p];if canAct(p,d) and d.plot==plot and nearPoint(p,plot.Architecture.OfficeTerminal.Position,11) then tell(p,"Palace operations",true,"office") end
 end)''')
s=s.replace('   publish(p);return true','   updateBlueprints(d);publish(p);return true')
p.write_text(s)
p=Path('games/prism-palace/src/server/ProfileStore.luau');s=p.read_text().replace('schema=2','schema=3').replace('mastery={},goals={}','mastery={},masteryXP={},goals={}')
s=s.replace('for _,item in ipairs(C.Items) do d.mastery[item.id]=number(type(raw.mastery)=="table" and raw.mastery[item.id],0,3) end','''for _,item in ipairs(C.Items) do
  local id=item.id;d.mastery[id]=number(type(raw.mastery)=="table" and raw.mastery[id],0,3)
  local preserved=C.MasteryThresholds[d.mastery[id]] or 0
  d.masteryXP[id]=math.max(preserved,number(type(raw.masteryXP)=="table" and raw.masteryXP[id],0,1e9))
 end''');p.write_text(s)
