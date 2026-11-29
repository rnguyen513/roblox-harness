import json
from pathlib import Path
r=Path('games/prism-palace')
def L(name,lua,model='Server',timeout=0):return dict(name=name,lua=lua,model=model,timeout=timeout)
def T(name,tool,**arguments):return dict(name=name,tool=tool,arguments=arguments)
def key(name,key='F',wait=1100):return T(name,'user_keyboard_input',datamodel_type='Client',actions=[dict(action='wait',wait_time_ms=wait),dict(action='keyDown',key_code=key),dict(action='wait',wait_time_ms=1100),dict(action='keyUp',key_code=key)])
def guests(n):return "local count=0;for _,m in ipairs(workspace.PrismGuests:GetChildren()) do if m:GetAttribute('PlotId')==1 and not m:GetAttribute('Staff') then count+=1 end end;return count=="+str(n)
setup=json.loads((r/'walking-v6.playtest.json').read_text())['steps'][:5]
s=setup+[L('Prepare only built foundation with no hosted guests',"local p=game.Players:GetPlayers()[1];game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',p,{schema=4,count=0,hosted=0,structures={foundation=true}});local plot=workspace.PrismWorld.Plots.Plot1;p.Character:PivotTo(require(game.ReplicatedStorage.Prism.Layout).Frame(plot)*CFrame.new(-17,4.5,43));return true"),L('No unwelcomed visitors spawned',guests(0),'Client',8),key('Welcome first guest'),L('Exactly one visitor appears',guests(1),'Client',8),key('Cooldown prevents a duplicate welcome'),L('Still one guest during cooldown',guests(1),'Client',8),key('Welcome second guest after cooldown',wait=8200),L('Exactly two visitors appear',guests(2),'Client',8),L('Restore eleven previously welcomed visitors',"local p=game.Players:GetPlayers()[1];game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',p,{schema=4,hosted=11,structures={foundation=true}});return true"),L('Saved welcomes restore eleven guests',guests(11),'Client',8),key('Welcome twelfth guest',wait=8200),L('Twelve guest limit reached',guests(12),'Client',8),key('Welcoming at cap still rewards the player',wait=8200),L('Guest cap remains twelve',guests(12),'Client',8),L('Cap welcome counted by authoritative server',"return game.Players:GetPlayers()[1]:GetAttribute('GuestsHosted')==13",timeout=5)]
s.append(L('Open attractions for guest circulation',"local p=game.Players:GetPlayers()[1];game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',p,{schema=4,count=3,hosted=13,structures={foundation=true,walls=true}});return true"))
s.append(L('Visitors retain animated walking gait',"local seen={};local deadline=os.clock()+22;repeat for _,g in ipairs(workspace.PrismGuests:GetChildren()) do if not g:GetAttribute('Staff') then local phase=g:GetAttribute('GaitPhase');if seen[g] and phase~=seen[g] and g:GetAttribute('State')=='Walking' then return true end;seen[g]=phase end end;task.wait(.15) until os.clock()>deadline;return false",'Client'))
s.append(L('Exact new offline income and saved guest counts', (r/'dev/v7/persistence.luau').read_text()))
(r/'hospitality-v7.playtest.json').write_text(json.dumps({'name':'Welcomed guests, cap, persistence and prestige offline rates','steps':s},indent=2))
# Real walking regression across twenty attractions with the moved lift and all furnishings.
s=json.loads((r/'walking-v6.playtest.json').read_text());s['name']='V7 full four-floor walking circuit';(r/'walking-v7.playtest.json').write_text(json.dumps(s,indent=2))
# All four dense buildings, visible intersections and enhanced fixtures.
s=json.loads((r/'spatial-v6.playtest.json').read_text());s['name']='V7 furnished district, vibrant installations and clear lift bays'
for step in s['steps']:
 if step['name']=='Populate all four palaces with twenty attractions each':step['lua']=step['lua'].replace('count=20,prestige=3','count=20,hosted=12,prestige=3').replace("plot:SetAttribute('OwnerId',-100-i);", "plot:SetAttribute('OwnerId',-100-i);plot:SetAttribute('GuestsWelcomed',12);")
 if step['name']=='All 80 models and 256 furnishings fit rotated architecture':step['lua']+='\n' if False else '';step['lua']=step['lua'].replace('return true\n',"for _,plot in ipairs(W.Plots:GetChildren()) do for _,m in ipairs(plot.Built:GetChildren()) do assert(m:GetAttribute('VibrantLighting'));local n=0;for _,o in ipairs(m:GetDescendants()) do if o:IsA('PointLight') and o.Name=='InstallationGlow' then n+=1 end end;assert(n>=2,m.Name) end;assert(plot.Architecture:FindFirstChild('HospitalityInterior'));for _,o in ipairs(plot.Architecture:GetChildren()) do if o.Name=='Lift platform' then local pos=L.Local(plot,o.Position);assert(math.abs(pos.X)<.01 and math.abs(pos.Z+63)<.01) end end end;return true\n")
(r/'spatial-v7.playtest.json').write_text(json.dumps(s,indent=2))
# Reuse native floor-menu interactions with new rear approach.
s=json.loads((r/'final-v5.playtest.json').read_text())
for step in s['steps']:
 if step['name']=='Position at second-floor west gallery':step['lua']=step['lua'].replace('CFrame.new(-51,24,20)','CFrame.new(0,24,-45)')
 if step['name']=='Walk through the new lift opening without jumping':step['lua']=step['lua'].replace('Vector3.new(-43,20.1,21),Vector3.new(-31,20.1,26)','Vector3.new(0,20.1,-51),Vector3.new(0,20.1,-56)')
(r/'lift-v7.playtest.json').write_text(json.dumps(s,indent=2))
