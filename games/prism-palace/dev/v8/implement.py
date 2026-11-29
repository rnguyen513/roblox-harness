from pathlib import Path
root=Path('games/prism-palace/src')
def edit(file,a,b):
 p=root/file;s=p.read_text();assert a in s,(file,a);p.write_text(s.replace(a,b))
edit('shared/Config.luau','prism-5.2','prism-5.3')
edit('server/ProfileStore.luau','local d={schema=4,','local d={schema=4,tutorialSeen=raw.tutorialSeen==true,')
edit('server/init.server.luau',' p:SetAttribute("HostReadyAt",',' p:SetAttribute("TutorialSeen",d.tutorialSeen==true)\n p:SetAttribute("HostReadyAt",')
edit('server/init.server.luau','if verb=="claim" then claim(p)','if verb=="tutorialSeen" then d.tutorialSeen=true;publish(p);checkpoint(p)\n elseif verb=="claim" then claim(p)')
# Claim visual state belongs to the same authoritative construction refresh as ownership.
edit('shared/Construction.luau',' local tier=C.Luxury(prestige);plot:SetAttribute', ''' local vacant=plot:GetAttribute('OwnerId')==0
 plot.ClaimPad.Transparency=vacant and 0 or 1;plot.ClaimPad.CanCollide=false;plot.ClaimPad.CanQuery=vacant
 for _,o in ipairs(plot.ClaimPad:GetDescendants()) do if o:IsA('SurfaceGui') or o:IsA('ProximityPrompt') or o:IsA('Light') then o.Enabled=vacant end end
 local tier=C.Luxury(prestige);plot:SetAttribute''')
edit('client/Guests.luau','function M.Start(settings)\n local world=workspace:WaitForChild(\'PrismWorld\')',"function M.Start(settings,previewWorld)\n local world=previewWorld or workspace:WaitForChild('PrismWorld')")
edit('client/Guests.luau',"folder.Name='PrismGuests'","folder.Name=previewWorld and 'PrismTourGuests' or 'PrismGuests'")
edit('client/Guests.luau','local function create(plot,staff)','local function create(plot,staff,station)')
edit('client/Guests.luau',"local suit=staff and", "model:SetAttribute('Dealer',station~=nil);if station then model.Name='Dealer · '..C.ById[station.Name].name;model:SetAttribute('StationId',station.Name) end\n  local suit=staff and")
edit('client/Guests.luau',"  local g={model=model", "  if station then local item=C.ById[station.Name];pos=L.World(plot,Vector3.new(item.x+(item.kind=='roulette' and 2 or 0),L.FloorAt(item)+1.1,item.z-4.7)) end\n  local g={station=station,model=model")
edit('client/Guests.luau',"local shoulder=root*offset(sign*.99,3.1+bob,0)*CFrame.Angles(g.seated and .65 or walking and -wave*.42 or -.08,0,g.staff and i==2 and -.3-math.sin(t*2)*.14 or sign*.04)","local dealing=g.station and not settings.reduceMotion\n   local shoulder=root*offset(sign*.99,3.1+bob,0)*CFrame.Angles(dealing and (-.9+math.sin(t*1.6+i)*.3) or g.seated and .65 or walking and -wave*.42 or -.08,dealing and math.sin(t*.8+i)*.16 or 0,g.staff and not g.station and i==2 and -.3-math.sin(t*2)*.14 or sign*.04)")
edit('client/Guests.luau',"if not g.plot.Parent or (g.plot:GetAttribute", "if not g.plot.Parent or (g.station and not g.station.Parent) or (g.plot:GetAttribute")
edit('client/Guests.luau','if g.staff then staff=true else current+=1 end','if g.staff then if not g.station then staff=true end else current+=1 end')
edit('client/Guests.luau','   while current<desired do', '''   if plot:GetAttribute('OwnerId')~=0 then for _,station in ipairs(plot.Built:GetChildren()) do
    local item=C.ById[station.Name]
    if item and (item.kind=='cards' or item.kind=='craps' or item.kind=='roulette') then
     local found=false;for _,g in ipairs(guests) do if g.station==station then found=true;break end end
     if not found then local g=create(plot,true,station);g.model:SetAttribute('State','Dealing');pose(g,false,0) end
    end
   end end
   while current<desired do''')
edit('client/Guests.luau',' Run.RenderStepped:Connect(function(dt)',' local connection\n connection=Run.RenderStepped:Connect(function(dt)\n  if not world.Parent then connection:Disconnect();folder:Destroy();return end')
edit('client/init.client.luau','if processed or settings.activityOpen then return end','if processed or settings.activityOpen or settings.tourOpen then return end')
edit('client/init.client.luau','require(script.WorldFX).Start(settings)', 'local tour=require(script.Tutorial).Start(gui,settings,guidance)\nrequire(script.WorldFX).Start(settings)')
edit('client/Interaction.luau','local blocked=settings.activityOpen or','local blocked=settings.tourOpen or settings.activityOpen or')
