import json, sys
from pathlib import Path
from rpc import call,studio
records=json.loads(Path(sys.argv[1] if len(sys.argv)>1 else 'games/epic-boss-battle/docs/model-generation-jobs.json').read_text())
items=[{'id':r['id'],'tag':r['result']['jobResult']['structuredContent']['tag']} for r in records if r.get('result',{}).get('status')=='Completed']
code='local items=game.HttpService:JSONDecode('+json.dumps(json.dumps(items))+')\n'
code+='''local assets=game.ReplicatedStorage:FindFirstChild('BattleAssets') or Instance.new('Folder',game.ReplicatedStorage);assets.Name='BattleAssets'
local out={}
for _,item in ipairs(items) do
 local model=assets:FindFirstChild(item.id) or game:GetService('CollectionService'):GetTagged(item.tag)[1];assert(model,item.id)
 model.Name=item.id;model.Parent=assets;model:PivotTo(CFrame.new())
 local parts={}
 for _,p in ipairs(model:GetDescendants()) do if p:IsA('BasePart') then
  p.Anchored=true;p.CanCollide=false;p.CanQuery=false
  if p:IsA('MeshPart') and p.TextureID~='' and not p:FindFirstChildOfClass('SurfaceAppearance') then
   local surface=Instance.new('SurfaceAppearance');surface.Name='FoundrySurface';surface.ColorMap=p.TextureID;surface.AlphaMode=Enum.AlphaMode.Overlay;surface.Parent=p
   p:SetAttribute('OriginalTextureID',p.TextureID);p.TextureID=''
  end
  table.insert(parts,{name=p.Name,path=p:GetFullName(),size=tostring(p.Size),position=tostring(p.Position),mesh=p:IsA('MeshPart') and p.MeshId or nil})
 end end
 local _,size=model:GetBoundingBox();out[item.id]={size=tostring(size),parts=parts}
end
return game.HttpService:JSONEncode(out)'''
result=call('execute_luau',{'studio_id':studio(),'datamodel_type':'Edit','code':code})
Path((sys.argv[1].removesuffix('.json')+'-templates.json') if len(sys.argv)>1 else 'games/epic-boss-battle/docs/model-templates.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
