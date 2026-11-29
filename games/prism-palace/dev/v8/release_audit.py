import json,hashlib,datetime
from pathlib import Path
root=Path('games/prism-palace');art=Path('artifacts/prism-v8');now=datetime.datetime.now(datetime.timezone.utc).isoformat()
reports={}
for name in ['tour','edges','multiplayer']:
 p=art/name/'result.json';d=json.loads(p.read_text());assert d['status']=='passed' and all(s['status']=='passed' for s in d['steps']);reports[name]={'status':'passed','steps':len(d['steps']),'report':str(p),'console':str(p.with_name('console.json'))}
for name in ['reopened-source.json','published-source.json']:
 d=json.loads((art/name).read_text());assert d['status']=='passed'
 for f,h in d['sha256'].items():assert hashlib.sha256((root/f).read_bytes()).hexdigest()==h,f
assert json.loads((art/'handoff.json').read_text())['status']=='passed'
summary={'version':'prism-5.3','verified_utc':now,'status':'passed','suites':reports,'total_steps':sum(v['steps'] for v in reports.values()),'scope':['Five animated, noncolliding table dealers, separate from welcomed guest cap; grounded and facing players, removed with stations.','Server-owned claim tile visibility and lettering hide on claim and return on vacancy.','Four-stop, fully furnished local showroom: required cyan structures, optional purple decoration tiles, guest services and stations.','Native Next, Finish, Skip and Replay buttons; camera and prompts restored, preview does not mutate server money or ownership.','Reduced motion cuts between camera positions; respawn cleans up tour.','Tutorial-seen flag normalizes and persists through the production profile store.','Two real local clients retain separate plots, guest counts and playable ownership.'],'source_verification':str(art/'reopened-source.json'),'published_source_verification':str(art/'published-source.json'),'screenshots':str(art/'gallery'),'console_review':'No game-script runtime errors in passing suites. The tour runner recorded three Studio CoreGUI mouse-path warnings; every target click and resulting state assertion passed.','limitations':['External Roblox launcher and live cloud save round-trip not exercised for this release.','Mobile and low-end performance not tested.','Prior full-density performance and spatial regression evidence remains under artifacts/prism-v7.']}
for name in ['test-results.json','completion-audit.json']:
 p=root/name
 if not (art/('previous-'+name)).exists():(art/('previous-'+name)).write_bytes(p.read_bytes())
 p.write_text(json.dumps(summary,indent=2)+'\n')
p=root/'publish-result.json';d=json.loads(p.read_text())
if not (art/'previous-publish-result.json').exists():(art/'previous-publish-result.json').write_bytes(p.read_bytes())
raw=(root/'PrismPalace.rbxl').read_bytes()
d.update(version='prism-5.3',published_utc=now,visibility='Private',visibility_evidence=str(art/'publish-final.png'),source_verification=str(art/'reopened-source.json'),published_source_verification=str(art/'published-source.json'),saved_world_verification=str(art/'handoff.json'),handoff=str(art/'handoff.json'),local_place={'path':str(root/'PrismPalace.rbxl'),'bytes':len(raw),'sha256':hashlib.sha256(raw).hexdigest()})
p.write_text(json.dumps(d,indent=2)+'\n')
print(json.dumps({'status':'passed','version':'prism-5.3','steps':summary['total_steps'],'bytes':len(raw)}))
