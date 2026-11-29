local World = {}
local function part(parent, name, size, pos, color, material)
    local p = Instance.new("Part")
    p.Name = name; p.Size = size; p.Position = pos; p.Color = color
    p.Anchored = true; p.Material = material or Enum.Material.Concrete
    p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end
local teal = Color3.fromRGB(52, 231, 204)
local amber = Color3.fromRGB(255, 180, 65)
local dark = Color3.fromRGB(33, 44, 53)
local function sign(parent, text, pos, size, color)
    local board = part(parent, "Sign", size, pos, dark)
    board.CFrame *= CFrame.Angles(0,math.pi,0)
    local gui = Instance.new("SurfaceGui"); gui.Face = Enum.NormalId.Front; gui.CanvasSize = Vector2.new(1000,200); gui.Parent = board
    local label = Instance.new("TextLabel"); label.Size = UDim2.fromScale(1,1); label.BackgroundTransparency=1
    label.Text=text; label.TextColor3=color; label.Font=Enum.Font.GothamBold; label.TextScaled=true; label.Parent=gui
end
function World.build()
    if workspace:FindFirstChild("Outpost") then return end
    local map = Instance.new("Model"); map.Name="Outpost"; map.Parent=workspace
    for _, x in {-74,74} do part(map,"Perimeter",Vector3.new(3,8,150),Vector3.new(x,4,0),dark) end
    for _, z in {-74,74} do part(map,"Perimeter",Vector3.new(150,8,3),Vector3.new(0,4,z),dark) end
    part(map,"LandingPad",Vector3.new(32,0.12,32),Vector3.new(0,0.08,10),Color3.fromRGB(47,64,70))
    for _, x in {-17,17} do part(map,"PadLight",Vector3.new(0.4,0.12,35),Vector3.new(x,0.18,10),teal,Enum.Material.Neon) end
    for _, z in {-8,28} do part(map,"PadLight",Vector3.new(34,0.12,0.4),Vector3.new(0,0.18,z),teal,Enum.Material.Neon) end
    for x=-60,60,15 do
        for _,z in {-48,48} do part(map,"RoadMark",Vector3.new(5,0.08,0.3),Vector3.new(x,0.05,z),Color3.fromRGB(120,135,130)) end
    end
    for _,pos in {Vector3.new(-56,0,-60),Vector3.new(56,0,-60),Vector3.new(-56,0,60),Vector3.new(56,0,60)} do
        local b=part(map,"Bunker",Vector3.new(20,15,18),pos+Vector3.new(0,7.5,0),Color3.fromRGB(42,53,62))
        part(map,"Roof",Vector3.new(22,1.5,20),pos+Vector3.new(0,15.5,0),dark)
        for _,dx in {-5,5} do
            part(map,"Window",Vector3.new(6,3,0.2),pos+Vector3.new(dx,9,-9.1),teal,Enum.Material.Neon)
            part(map,"Window",Vector3.new(6,3,0.2),pos+Vector3.new(dx,9,9.1),teal,Enum.Material.Neon)
        end
        local pole=part(map,"Antenna",Vector3.new(0.5,12,0.5),pos+Vector3.new(6,22,3),dark,Enum.Material.Metal)
        local beacon=part(map,"Beacon",Vector3.new(1,1,1),pole.Position+Vector3.new(0,6,0),amber,Enum.Material.Neon)
        local light=Instance.new("PointLight");light.Color=amber;light.Range=20;light.Brightness=1;light.Parent=beacon
    end
    for _,pos in {Vector3.new(0,0,-69),Vector3.new(0,0,69),Vector3.new(-69,0,0),Vector3.new(69,0,0)} do
        local sideways=pos.X~=0
        for _,offset in {-9,9} do
            local p=pos+(sideways and Vector3.new(0,7,offset) or Vector3.new(offset,7,0))
            part(map,"GatePillar",Vector3.new(2,14,2),p,dark,Enum.Material.Metal)
            part(map,"GateLight",Vector3.new(0.5,11,0.5),p+Vector3.new(0,0,-1.1),amber,Enum.Material.Neon)
        end
        part(map,"GateBeam",sideways and Vector3.new(2,2,20) or Vector3.new(20,2,2),pos+Vector3.new(0,14,0),dark)
    end
    sign(map,"DEADLIGHT  /  LAST OUTPOST",Vector3.new(0,19,-72),Vector3.new(42,5,0.7),teal)
    sign(map,"SECTOR 07   •   HOLD THE LINE",Vector3.new(0,15.8,-72),Vector3.new(32,1.5,0.5),amber)
    for _,pos in {Vector3.new(-32,0,-30),Vector3.new(32,0,-30),Vector3.new(-32,0,34),Vector3.new(32,0,34)} do
        local base=part(map,"SupplyPad",Vector3.new(6,0.2,6),pos+Vector3.new(0,0.1,0),teal,Enum.Material.Neon)
        base.CanCollide=false
    end
    for _,x in {-42,42} do
        for _,z in {-68,68} do
            part(map,"FloodlightPole",Vector3.new(0.6,19,0.6),Vector3.new(x,9.5,z),dark,Enum.Material.Metal)
            local lamp=part(map,"Floodlight",Vector3.new(4,1,2),Vector3.new(x,19,z),Color3.fromRGB(190,230,255),Enum.Material.Neon)
            local light=Instance.new("PointLight");light.Color=Color3.fromRGB(175,212,255);light.Brightness=2;light.Range=50;light.Parent=lamp
        end
    end
    local lighting=game:GetService("Lighting")
    if not lighting:FindFirstChild("OutpostBloom") then
        local bloom=Instance.new("BloomEffect");bloom.Name="OutpostBloom";bloom.Intensity=0.25;bloom.Size=20;bloom.Threshold=1.4;bloom.Parent=lighting
        local atmosphere=Instance.new("Atmosphere");atmosphere.Density=0.2;atmosphere.Color=Color3.fromRGB(158,183,204);atmosphere.Decay=Color3.fromRGB(50,70,90);atmosphere.Parent=lighting
    end
end
return World
