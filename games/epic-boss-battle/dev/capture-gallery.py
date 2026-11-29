"""Capture actual Roblox models in the Edit preview; no concept-art substitution."""
import json
from pathlib import Path
import shutil
import time
from rpc import call, studio

root=Path(__file__).resolve().parents[1]
workspace=root.parents[1]
out=workspace/'artifacts/epic-boss-battle-v1/gallery'
out.mkdir(parents=True,exist_ok=True)
sid=studio()
def rpc(tool,args): return call(tool,dict(args,studio_id=sid))
def lua(code): return rpc('execute_luau',{'datamodel_type':'Edit','code':code})
def capture(name,position,target):
    time.sleep(.6)
    rpc('screen_capture',{'capture_id':name,'camera_position':position,'look_at_position':target})
    shutil.copy(workspace/'artifacts/screen_capture-0.jpg',out/(name+'.jpg'))
    print('Captured',name,flush=True)

lua((root/'dev/refresh-preview.luau').read_text())
lua("local old=game.ServerStorage:FindFirstChild('GallerySource');if old then old:Destroy() end;local source=game.ReplicatedStorage.EpicBossBattle:Clone();source.Name='GallerySource';source.Parent=game.ServerStorage;return true")
try:
    for index,name in enumerate(('iron-warden','obsidian-reaver','storm-sovereign','void-executor'),1):
        lua(f"local M=require(game.ServerStorage.GallerySource.Models);local C=require(game.ServerStorage.GallerySource.Config);workspace.BossPreview:Destroy();local boss=M.Boss(workspace,1,C.Bosses[{index}]);boss.Name='BossPreview';boss:PivotTo(CFrame.Angles(0,math.pi,0));return true")
        capture(name,[58,25,78],[0,29,0])
    lua("local M=require(game.ServerStorage.GallerySource.Models);local C=require(game.ServerStorage.GallerySource.Config);workspace.BossPreview:Destroy();local f=Instance.new('Folder');f.Name='AssetShowcase';f.Parent=workspace;for i,u in ipairs(C.Units) do local m=M.Unit(f,u.id,Color3.fromRGB(76,193,220));m:PivotTo(CFrame.new((i-3.5)*11,1,0)) end;return true")
    capture('unit-lineup',[0,7,-31],[0,5,0])
    lua("workspace.AssetShowcase:Destroy();return true")
    capture('full-foundry',[70,55,84],[0,7,151])
finally:
    lua("local f=game.ServerStorage:FindFirstChild('GallerySource');if f then f:Destroy() end;local s=workspace:FindFirstChild('AssetShowcase');if s then s:Destroy() end;return true")
    lua((root/'dev/refresh-preview.luau').read_text())
(out/'manifest.json').write_text(json.dumps({'type':'Roblox Studio Edit screenshots of actual game models','version':'0.4.0-foundry','images':[p.name for p in sorted(out.glob('*.jpg'))]},indent=2)+'\n')
