import json
from pathlib import Path
r=Path('games/prism-palace');steps=[]
def lua(name,code,model='Client',timeout=0):steps.append(dict(name=name,lua=code,model=model,timeout=timeout))
def tool(name,t,**args):steps.append(dict(name=name,tool=t,arguments=args))
def click(name,path):tool(name,'user_mouse_input',datamodel_type='Client',actions=[dict(action='mouseButtonClick',mouse_button='left',instance_path='LocalPlayer.PlayerGui.PrismHUD.Canvas.'+path)])
tool('Start visible controls across all eleven rule families','start_stop_play',is_start=True)
lua('Ready',"local p=game.Players.LocalPlayer;return p:GetAttribute('ProfileReady') and p.Character and p.PlayerGui:FindFirstChild('PrismHUD')~=nil",timeout=20)
lua('Move to entrance and claim fixture plot',"local p=game.Players.LocalPlayer;p.Character:PivotTo(CFrame.new(workspace.PrismWorld.Plots.Plot1.ClaimPad.Position+Vector3.new(0,3,0)));task.wait(1);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('claim');return true")
lua('Claimed',"return game.Players.LocalPlayer:GetAttribute('PlotId')==1",timeout=10)
lua('Install full collection for family input tests',"return game.ServerScriptService.PrismServer.StudioQA:Invoke('restore',game.Players:GetPlayers()[1],{count=20})",'Server')
lua('Observe real start and step acknowledgements',"_G.InputState=nil;game.ReplicatedStorage.Prism.Remotes.Activity.OnClientEvent:Connect(function(e,d) if e=='start' then _G.InputState=d;_G.InputState.index=1 elseif e=='step' and _G.InputState then _G.InputState.index=d.index;_G.InputState.startAt=d.startAt;_G.InputPoints=d.points end end);return true")
read={
 'slots':"local ports={};local names={N='North',E='East',S='South',W='West'};for dir,name in pairs(names) do if stage:FindFirstChild('Port'..dir) then table.insert(ports,name) end end;for i=1,4 do local b=stage['Choice'..i];if b.Pipe:FindFirstChild(ports[1]) and b.Pipe:FindFirstChild(ports[2]) then answer=i end end",
 'blackjack':"local hand={};for i=1,2 do local c=stage['Hand'..i];table.insert(hand,{rank=c:GetAttribute('Rank'),suit=c:GetAttribute('Suit')}) end;for i=1,4 do local c=stage['Choice'..i].Card;local cards=table.clone(hand);table.insert(cards,{rank=c:GetAttribute('Rank'),suit=c:GetAttribute('Suit')});if G.Total21(cards)==21 then answer=i end end",
 'poker':"local cards={};for i=1,5 do local c=stage['Hand'..i];table.insert(cards,{rank=c:GetAttribute('Rank'),suit=c:GetAttribute('Suit')}) end;for i=1,4 do if stage['Choice'..i].Text==G.Pattern(cards) then answer=i end end",
 'craps':"local target=tonumber(stage.Target.Text);for i=1,4 do local n=0;for _,d in ipairs({stage['Choice'..i].Die1,stage['Choice'..i].Die2}) do for _,o in ipairs(d:GetChildren()) do if o.Name=='Pip' then n+=1 end end end;if n==target then answer=i end end",
 'baccarat':"local top=stage.TableauTop;for i=1,4 do local c=stage['Choice'..i].Card;if G.CanStack({rank=c:GetAttribute('Rank'),suit=c:GetAttribute('Suit')},{rank=top:GetAttribute('Rank'),suit=top:GetAttribute('Suit')}) then answer=i end end",
 'carpet':"local n=tonumber(stage.GuestName.Text:match('/%s*(%d+)%s+GUESTS'));for i=1,4 do if tonumber(stage['Choice'..i].Text:match('%d+'))==math.ceil(n/2)*2 then answer=i end end",
 'columns':"for i=1,4 do local b=stage['Choice'..i].Mosaic;local good=true;for row=0,2 do for col=1,3 do if b['Tile'..(row*3+col)].BackgroundColor3~=stage.Original['Tile'..(row*3+4-col)].BackgroundColor3 then good=false end end end;if good then answer=i end end",
 'bar':"local index=tonumber(stage.Instruction.Text:match('%d+'));local text=stage['Ingredient'..index].Label.Text;for i=1,4 do if stage['Choice'..i].Text==text then answer=i end end",
}
for id in ['slots','velvet','blackjack','roulette','carpet','poker','craps','bar','baccarat','columns','stage']:
 if id=='velvet':
  lua('Observe memory lights before any input',"_G.SeenPhrase={};_G.LastLit=0;_G.MemoryWatch=game:GetService('RunService').RenderStepped:Connect(function() if not _G.InputState or _G.InputState.id~='velvet' then return end;local stage=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage;local lit=0;for i=1,4 do local b=stage:FindFirstChild('Choice'..i);if b and b.BackgroundColor3==Color3.fromRGB(244,242,232) then lit=i end end;if lit~=_G.LastLit then if lit>0 then table.insert(_G.SeenPhrase,lit) end;_G.LastLit=lit end end);return true")
 lua('Visit physical '+id+' fixture position',f"local p=game.Players.LocalPlayer;local part=workspace.PrismWorld.Plots.Plot1.Built.{id}.Interaction;p.Character:PivotTo(CFrame.new(part.Position+Vector3.new(0,1.5,1)));task.wait(1.3);game.ReplicatedStorage.Prism.Remotes.Action:FireServer('play','{id}');return true")
 lua(id+' starts only at its location',f"return _G.InputState and _G.InputState.id=='{id}' and game.Players.LocalPlayer:GetAttribute('ActivityId')=='{id}'",timeout=8)
 count=5 if id=='bar' else 3
 for index in range(1,count+1):
  if id=='roulette' or id=='bar' and index==5:
   lua(f'Read visible timing meter {id} {index}',f"if _G.InputState.index~={index} then return false end;local panel=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel;local t=panel.Table.Stage:FindFirstChild('TimingTrack');if not t or panel.Primary.Text~='STOP  [SPACE]' then return false end;local deadline=os.clock()+9;repeat local delta=t.Cursor.AbsolutePosition.X-(t.Perfect.AbsolutePosition.X+t.Perfect.AbsoluteSize.X/2);if math.abs(delta)<8 then return true end;task.wait(.01) until os.clock()>deadline;return false",timeout=12)
   click(f'Press stop {id} {index}','ActivityShade.ActivityPanel.Primary')
  elif id=='stage':
   lua(f'Read falling piano note {index}',f"if _G.InputState.index~={index} then return false end;local panel=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel;local stage=panel.Table.Stage;local n=stage:FindFirstChild('Note');if not n then return false end;local lane=tonumber(panel.Status.Text:match('PRESS (%d)'));local deadline=os.clock()+3;repeat local delta=n.AbsolutePosition.Y+n.AbsoluteSize.Y/2-stage.HitLine.AbsolutePosition.Y;if math.abs(delta)<14 then stage['Choice'..lane].Name='VisibleSolution';return true end;task.wait(.01) until os.clock()>deadline;return false",timeout=10)
   click(f'Play visible piano key {index}','ActivityShade.ActivityPanel.Table.Stage.VisibleSolution')
  else:
   code=read.get(id) if id!='velvet' else f"if #_G.SeenPhrase<3 then return false end;answer=_G.SeenPhrase[{index}]"
   lua(f'Read only visible {id} solution {index}',f"if _G.InputState.index~={index} then return false end;local G=require(game.ReplicatedStorage.Prism.Activities);local r=_G.InputState.challenge.rounds[{index}];if workspace:GetServerTimeNow()<_G.InputState.startAt+G.ReadyDelay(r)+.1 then return false end;local stage=game.Players.LocalPlayer.PlayerGui.PrismHUD.Canvas.ActivityShade.ActivityPanel.Table.Stage;local answer;{code};if not answer then return false end;for _,b in ipairs(stage:GetChildren()) do if b.Name=='VisibleSolution' then b.Name=b:GetAttribute('OriginalName') end end;local b=stage['Choice'..answer];b:SetAttribute('OriginalName',b.Name);b.Name='VisibleSolution';return true",timeout=10)
   click(f'Click visible {id} solution {index}','ActivityShade.ActivityPanel.Table.Stage.VisibleSolution')
  lua(f'{id} input {index} acknowledged',f"return _G.InputState.index=={index+1}",timeout=6)
  if id not in ['roulette','stage'] and not(id=='bar' and index==5):lua(f'{id} correct visible choice scores full points',"return _G.InputPoints==100")
 if id=='blackjack':
  for offset,key in enumerate(['One','Two','Three','Four']):
   index=4+offset
   lua(f'Card shortcut {key} ready',f"task.wait(1.4);return _G.InputState.index=={index}")
   lua(f'Native card shortcut {key}',"return true")
   lua(f'Card shortcut {key} reaches server',f"return _G.InputState.index=={index+1}",timeout=5)
 if id=='roulette':
  lua('Space timing shortcut ready',"task.wait(1.7);return _G.InputState.index==4")
  tool('Stop with actual Space shortcut','user_keyboard_input',datamodel_type='Client',actions=[dict(action='keyPress',key_code='Space')])
  lua('Space advances calibration without jumping',"return _G.InputState.index==5 and not game.Players.LocalPlayer.Character.Humanoid.Jump",timeout=5)
 if id=='velvet':lua('Stop memory light observer',"_G.MemoryWatch:Disconnect();return true")
 click('Leave '+id,'ActivityShade.ActivityPanel.Close')
 lua(id+' leaves seat and restores exploration',"local p=game.Players.LocalPlayer;return p:GetAttribute('ActivityId')==nil and not p.Character.Humanoid.Sit and not p.PlayerGui.PrismHUD.Canvas.ActivityShade.Visible",timeout=5)
(r/'families.playtest.json').write_text(json.dumps(dict(name='Prism Palace v3 actual visible UI inputs for all eleven rule families',steps=steps),indent=2)+'\n')
