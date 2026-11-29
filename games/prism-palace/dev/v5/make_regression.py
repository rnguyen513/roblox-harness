import json
from pathlib import Path
r=Path('games/prism-palace')
def L(name,code,model='Server',timeout=0):return dict(name=name,lua=code,model=model,timeout=timeout)
def T(name,t,**arguments):return dict(name=name,tool=t,arguments=arguments)
setup=[T('Start four-floor regression','start_stop_play',is_start=True),L('Ready',"return game.Players:GetPlayers()[1] and game.Players:GetPlayers()[1]:GetAttribute('ProfileReady')",timeout=25),L('Position server-owned fixture at rotated claim pad',"local p=game.Players:GetPlayers()[1];p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));return true"),L('Approach rotated plot',"local p=game.Players.LocalPlayer;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(.8);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');return true",'Client'),L('Owned',"return game.Players:GetPlayers()[1]:GetAttribute('PlotId')==1",timeout=10),L('Restore complete furnished palace test fixture',"local s,d={},{};local D=require(game.ReplicatedStorage.Prism.Development);for _,def in ipairs(D.Structures) do s[def.id]=true end;for _,def in ipairs(D.Decorations) do d[def.id]=true end;local p=game.Players:GetPlayers()[1];game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',p,{schema=4,cash=1000000,count=20,prestige=3,structures=s,decorations=d});p.Character:PivotTo(require(game.ReplicatedStorage.Prism.Layout).Frame(workspace.PrismWorld.Plots.Plot1)*CFrame.new(0,4.5,40));return true")]
walk=(r/'dev/v3/walk_all.client.luau').read_text().replace('root.Position-origin','L.Local(plot,root.Position)').replace('point-origin','L.Local(plot,point)').replace('move(origin+node','move(L.World(plot,node)')
# Include physical elevator lobbies, then all attraction routes.
walk=walk.replace("local order={'slots'", "local order={'slots'")
(r/'dev/v5/walk.client.luau').write_text(walk)
steps=setup+[L('Walk every attraction without jumping on four furnished floors',walk,'Client')]
for i in range(1,21):steps.append(L(f'Reach station {i}',f"local p=game.Players.LocalPlayer;local status=p:GetAttribute('QAWalking');assert(status=='running' or status=='passed',tostring(status));return (p:GetAttribute('QAWalkCount') or 0)>={i}",'Client',100))
steps.append(L('Complete walking circuit evidence',"local p=game.Players.LocalPlayer;assert(p:GetAttribute('QAWalking')=='passed',p:GetAttribute('QAWalking'));print('[Prism v5 walking] '..p:GetAttribute('QAWalkReport'));return true",'Client',10))
(r/'four-floors.playtest.json').write_text(json.dumps({'name':'Four-floor furnished walking circuit','steps':steps},indent=2))
old=json.loads((r/'activities-v5.playtest.json').read_text())['steps'];idx=next(i for i,x in enumerate(old) if x['name']=='Install temporary server-authoritative positioning fixture')
(r/'activities-v5.playtest.json').write_text(json.dumps({'name':'All 20 activities in rotated four-floor palace','steps':setup+old[idx:]},indent=2))
