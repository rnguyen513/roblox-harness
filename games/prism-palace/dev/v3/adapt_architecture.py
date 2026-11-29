from pathlib import Path
p=Path('games/prism-palace/src/shared/Architecture.luau');s=p.read_text();s=s.replace('local C=require(script.Parent.Config)','local C=require(script.Parent.Config)\nlocal Layout=require(script.Parent.Layout)')
s=s.replace('origin+Vector3.new(item.x,1.1,item.z)','origin+Layout.ItemPosition(item)')
start=s.index('  p("Royal runner"');end=s.index(' elseif item.kind=="bar"',start)
s=s[:start]+'''  p("Royal runner",Vector3.new(12,.06,66),Vector3.new(0,.06,-10),Color3.fromRGB(61,40,77),Enum.Material.Fabric)
  for _,x in ipairs({-6,6}) do p("Inlaid edging",Vector3.new(.12,.08,66),Vector3.new(x,.07,-10),colors.Gold,Enum.Material.Metal) end
  for z=-38,18,8 do local mosaic=p("Art deco mosaic",Vector3.new(2,.02,2),Vector3.new(0,.11,z),colors.Gold,Enum.Material.Metal);mosaic.CFrame*=CFrame.Angles(0,math.pi/4,0) end
'''+s[end:]
s=s.replace('elseif item.kind=="lounge" or item.kind=="vip" then','elseif item.kind=="lounge" or item.kind=="vip" or item.kind=="penthouse" then')
start=s.index('  if item.kind=="vip" then');end=s.index('  for _,x in ipairs({-6,6}) do',start)
s=s[:start]+s[end:]
start=s.index(' elseif item.kind=="columns" then');end=s.index(' elseif item.kind=="fountain" then',start)
s=s[:start]+''' elseif item.kind=="columns" then
  for _,x in ipairs({-8,8}) do
   cyl("Gallery display plinth",1.8,.5,Vector3.new(x,.3,0),colors.Gold,Enum.Material.Metal)
   cyl("Sculpted marble column",.7,10,Vector3.new(x,5.3,0),colors.Cream,Enum.Material.Marble)
   cyl("Corinthian capital",1.3,.8,Vector3.new(x,10.7,0),colors.Gold,Enum.Material.Metal)
   A.Ball(model,"Architectural crystal",1.6,base+Vector3.new(x,12,0),colors.Teal,Enum.Material.Glass)
  end
  local art=p("Architecture exhibit",Vector3.new(8,4,.4),Vector3.new(0,5,0),colors.Dark);A.Sign(art,"THE PRISM COLLECTION\\nCRAFTED TO LAST",colors.Gold,Enum.NormalId.Back)
'''+s[end:]
start=s.index(' elseif item.kind=="chandelier" then');end=s.index(' elseif item.kind=="marquee" then',start)
s=s[:start]+''' elseif item.kind=="chandelier" then
  for ring=1,3 do
   local radius=9-ring*1.5;local y=36-ring*2.4
   for j=1,24 do
    local angle=j*math.pi/12
    local segment=p("Chandelier halo",Vector3.new(1.7,.22,.3),Vector3.new(math.sin(angle)*radius,y,math.cos(angle)*radius),colors.Gold,Enum.Material.Metal);segment.CFrame*=CFrame.Angles(0,angle,0)
    local drop=p("Cut crystal drop",Vector3.new(.23,1.6,.23),Vector3.new(math.sin(angle)*radius,y-1,math.cos(angle)*radius),ring%2==0 and colors.Cream or colors.Gold,Enum.Material.Glass);drop.Transparency=.2
   end
  end
  for _,x in ipairs({-5,5}) do p("Suspension cable",Vector3.new(.06,10,.06),Vector3.new(x,37,0),colors.Gold,Enum.Material.Metal) end
  local glow=p("Chandelier glow",Vector3.new(.3,.3,.3),Vector3.new(0,29,0),colors.Gold,Enum.Material.Neon)
  local light=Instance.new("PointLight");light.Color=colors.Gold;light.Brightness=1.6;light.Range=38;light.Parent=glow
 elseif item.kind=="garden" then
  for _,x in ipairs({-8,8}) do for _,z in ipairs({-8,8}) do A.Palm(model,base+Vector3.new(x,0,z),.75) end end
  cyl("Conservatory pond",4,.35,Vector3.new(0,.25,0),colors.Gold,Enum.Material.Metal)
  cyl("Still water",3.7,.1,Vector3.new(0,.5,0),colors.Teal,Enum.Material.Glass)
  for j=1,12 do local a=j*math.pi/6;A.Ball(model,"Orchid bloom",.65,base+Vector3.new(math.sin(a)*4.3,1.1,math.cos(a)*4.3),j%2==0 and colors.Pink or colors.Cream) end
'''+s[end:]
s=s.replace('Vector3.new(0,31,0)','Vector3.new(0,45,0)').replace('Vector3.new(math.sin(a)*8,35,math.cos(a)*8)','Vector3.new(math.sin(a)*8,49,math.cos(a)*8)').replace('Vector3.new(0,31,-10)','Vector3.new(0,45,-10)')
start=s.index(' local z=item.z+7');end=s.index(' local prompt=Instance.new("ProximityPrompt")',start)
s=s[:start]+''' local point=origin+Layout.Interaction(item)
 local interaction=A.Part(model,"Interaction",Vector3.new(1.3,.2,1.3),CFrame.new(point),colors[item.color],Enum.Material.Neon)
 interaction.CanCollide=false;interaction.Transparency=1
 local floor=Layout.FloorAt(item)
 local stem=A.Cylinder(model,"Activity marker",.1,point.Y-origin.Y-floor,Vector3.new(point.X,origin.Y+(point.Y-origin.Y+floor)/2,point.Z),colors.Gold,Enum.Material.Metal);stem.CanCollide=false
 local plaque=A.Part(model,"MasteryPlaque",Vector3.new(3.4,1.5,.16),interaction.CFrame*CFrame.new(0,.12,0)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(math.rad(25),0,0),colors.Dark,Enum.Material.Metal);plaque.CanCollide=false
 A.Sign(plaque,"PLAY  /  ☆☆☆",colors.Gold,Enum.NormalId.Front)
'''+s[end:]
s=s.replace('prompt.MaxActivationDistance=11','prompt.MaxActivationDistance=9')
s=s.replace('A.Sign(screen,"7  ◆  7",colors.Dark)','A.Sign(screen,"◆  ★  ◆",colors.Dark)')
p.write_text(s)
p=Path('games/prism-palace/src/shared/LuxuryDesign.luau');s=p.read_text().replace('local lift=item.kind=="vip" and 5 or 0','local lift=0').replace('elseif item.kind=="lounge" or item.kind=="vip" then','elseif item.kind=="lounge" or item.kind=="vip" or item.kind=="penthouse" then').replace('j==2 and "7" or "◆"','j==2 and "★" or "◆"').replace('B A C C A R A T   N I N E','N I N E   G A L L E R Y').replace('P O K E R   C L U B','C A R D   C L U B').replace('PRECISION SERIES  •  FREE TO PLAY','PRECISION ARCADE  •  FREE TO PLAY');p.write_text(s)
