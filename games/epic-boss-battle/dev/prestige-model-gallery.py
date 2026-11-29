"""Capture the actual six textured game models in a neutral Studio review scene."""
from pathlib import Path
import json,sys,subprocess,time,shutil
from rpc import call,studio
sid=studio();out=Path('artifacts/epic-boss-battle-v015');out.mkdir(exist_ok=True)
def lua(code):
 return call('execute_luau',{'studio_id':sid,'datamodel_type':'Edit','code':code})
def screen(name,pose):
 for key in ['camera','target']:
  if isinstance(pose[key],dict):pose[key]=[pose[key][str(i)] for i in range(1,4)]
 call('screen_capture',{'studio_id':sid,'capture_id':name,'camera_position':pose['camera'],'look_at_position':pose['target']})
 shutil.copy('artifacts/screen_capture-0.jpg',out/(name+'.jpg'))
lua('''local old=game.ServerStorage:FindFirstChild('PrestigeReviewSource');if old then old:Destroy() end
local shared=game.ReplicatedStorage.EpicBossBattle:Clone();shared.Name='PrestigeReviewSource';shared.Parent=game.ServerStorage
local l=game.Lighting;l:SetAttribute('ReviewClock',l.ClockTime);l:SetAttribute('ReviewBrightness',l.Brightness);l:SetAttribute('ReviewAmbient',l.Ambient);l:SetAttribute('ReviewExposure',l.ExposureCompensation)
l.ClockTime=14;l.Brightness=2.5;l.Ambient=Color3.fromRGB(110,120,140);l.ExposureCompensation=.45
return true''')
try:
 for i,name in enumerate(['arc-strider','siege-roller','sun-lance','tempest-carrier','gravity-warden','dreadnought'],1):
  r=lua('''local old=workspace:FindFirstChild('PrestigeReview');if old then old:Destroy() end
local folder=Instance.new('Folder');folder.Name='PrestigeReview';folder.Parent=workspace
local M=require(game.ServerStorage.PrestigeReviewSource.Models)
local model=M.Unit(folder,'elite_'''+str(i)+'''',Color3.new(1,1,1),'''+str(i)+''');model:PivotTo(CFrame.new(0,1000,0))
local floor=Instance.new('Part');floor.Name='ReviewFloor';floor.Anchored=true;floor.Size=Vector3.new(90,.5,90);floor.CFrame=CFrame.new(0,999.7,0);floor.Color=Color3.fromRGB(28,34,45);floor.Material=Enum.Material.SmoothPlastic;floor.Parent=folder
local center,size=model:GetBoundingBox();local radius=math.max(size.X,size.Y,size.Z)
workspace.CurrentCamera.FieldOfView=42;workspace.CurrentCamera.CFrame=CFrame.lookAt(center.Position+Vector3.new(radius*1.05,radius*.65,-radius*1.55),center.Position)
game:GetService('Selection'):Set({})
local eye=center.Position+Vector3.new(radius*1.05,radius*.65,-radius*1.55);return {name=model:GetAttribute('PolishedTemplate'),bounds=tostring(size),camera={eye.X,eye.Y,eye.Z},target={center.Position.X,center.Position.Y,center.Position.Z}}''')
  time.sleep(1.5);screen(name,json.loads(r['content'][0]['text']));print(name,r['content'][0]['text'],flush=True)
finally:
 lua('''local f=workspace:FindFirstChild('PrestigeReview');if f then f:Destroy() end
local source=game.ServerStorage:FindFirstChild('PrestigeReviewSource');if source then source:Destroy() end
local l=game.Lighting;l.ClockTime=l:GetAttribute('ReviewClock');l.Brightness=l:GetAttribute('ReviewBrightness');l.Ambient=l:GetAttribute('ReviewAmbient');l.ExposureCompensation=l:GetAttribute('ReviewExposure')
for _,key in ipairs({'ReviewClock','ReviewBrightness','ReviewAmbient','ReviewExposure'}) do l:SetAttribute(key,nil) end
return true''')
