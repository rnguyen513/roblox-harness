"""Validate the complete Rojo XML build against the current source tree."""
from collections import Counter
import hashlib
import json
from pathlib import Path
import xml.etree.ElementTree as ET

root=Path(__file__).resolve().parents[1]
tree=ET.parse(root/'build/EpicBossBattle.rbxlx').getroot()
meshes=tree.findall(".//Item[@class='MeshPart']")
geometry=[m.find("Properties/Content[@name='MeshContent']/uri") for m in meshes]
sources=tree.findall(".//*[@name='Source']")
digest=lambda value:hashlib.sha256(value.encode()).hexdigest()
expected=Counter(digest(p.read_text()) for p in (root/'src').rglob('*.luau'))
actual=Counter(digest(s.text or '') for s in sources)
chat=tree.find(".//Item[@class='TextChatService']/Properties/token[@name='ChatVersion']")
manifest=json.loads((root/'docs/prestige-model-assets.json').read_text())
assert len(meshes)==manifest['totalMeshParts'],'Generated mesh count changed'
assert all(g is not None and g.text and g.text.startswith('rbxassetid://') for g in geometry),'Missing generated geometry'
assert actual==expected,'Build source differs from current source files'
assert chat is not None and chat.text=='1','Modern chat is not serialized'
report={'passed':True,'meshParts':len(meshes),'allGeometryPresent':True,'scriptSources':len(sources),'sourceMatchesDisk':True,'modernChat':True,'xmlSha256':hashlib.sha256((root/'build/EpicBossBattle.rbxlx').read_bytes()).hexdigest()}
output=root.parents[1]/'artifacts/epic-boss-battle-v015/full-build-validation.json'
output.write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report))
