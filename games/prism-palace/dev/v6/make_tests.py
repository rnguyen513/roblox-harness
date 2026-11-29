from pathlib import Path
import json
r=Path('games/prism-palace')
def L(name,lua,model='Server',timeout=0):return dict(name=name,lua=lua,model=model,timeout=timeout)
s=json.loads((r/'construction.playtest.json').read_text());s['name']='Prism 5.1 nonblocking physical construction markers'
s['steps'].insert(4,L('Every unbuilt sign is flat and does not obstruct camera or movement',"for _,plot in ipairs(workspace.PrismWorld.Plots:GetChildren()) do assert(not plot.OwnerSign.CanCollide and not plot.OwnerSign.CanQuery and plot.OwnerSign.Size.Y<.1);for _,folder in ipairs({plot.Blueprints,plot.DevelopmentSites}) do for _,part in ipairs(folder:GetDescendants()) do if part:IsA('BasePart') then assert(not part.CanCollide and not part.CanQuery);assert(math.abs(part.CFrame.RightVector.Y)*part.Size.X+math.abs(part.CFrame.UpVector.Y)*part.Size.Y+math.abs(part.CFrame.LookVector.Y)*part.Size.Z<.101) end end end end;return true"))
(r/'signs-v6.playtest.json').write_text(json.dumps(s,indent=2))
s=json.loads((r/'four-floors.playtest.json').read_text())
s['steps'].insert(6,L('Walk through entrance over owner inlay without jumping',"local p=game.Players.LocalPlayer;local plot=workspace.PrismWorld.Plots.Plot1;local L=require(game.ReplicatedStorage.Prism.Layout);p.Character:PivotTo(L.Frame(plot)*CFrame.new(0,4.5,74));task.wait(.8);local hum=p.Character.Humanoid;hum.JumpPower=0;hum.JumpHeight=0;for _,z in ipairs({68,62,52,40}) do local target=L.World(plot,Vector3.new(0,1.1,z));local deadline=os.clock()+12;repeat hum:MoveTo(target);task.wait(.1) until (Vector3.new(p.Character.HumanoidRootPart.Position.X,0,p.Character.HumanoidRootPart.Position.Z)-Vector3.new(target.X,0,target.Z)).Magnitude<2 or os.clock()>deadline;assert((p.Character.HumanoidRootPart.Position-target).Magnitude<5,'Entrance or sign blocks walking at '..z) end;return true",'Client'))
s['steps'][-1]['lua']="local p=game.Players.LocalPlayer;local state=p:GetAttribute('QAWalking');assert(state=='running' or state=='passed',state);if state~='passed' then return false end;print('[Prism walking] '..p:GetAttribute('QAWalkReport'));return true"
(r/'walking-v6.playtest.json').write_text(json.dumps(s,indent=2))
s=json.loads((r/'density-v5.playtest.json').read_text());idx=next(i for i,x in enumerate(s['steps']) if x['name']=='Populate all four palaces with twenty attractions each');s['steps'].insert(idx+1,L('All 80 models and 256 furnishings fit rotated architecture', (r/'dev/v6/spatial-audit.luau').read_text()))
(r/'spatial-v6.playtest.json').write_text(json.dumps(s,indent=2))
