import json,hashlib,datetime
from pathlib import Path
root=Path('games/prism-palace');art=Path('artifacts/prism-v7');now=datetime.datetime.now(datetime.timezone.utc).isoformat()
reports={}
for name in ['hospitality','walking','spatial','lift','economy','multiplayer']:
 p=art/name/'result.json';d=json.loads(p.read_text());assert d['status']=='passed' and all(x['status']=='passed' for x in d['steps']);reports[name]={'status':'passed','steps':len(d['steps']),'report':str(p),'console':str(p.with_name('console.json'))}
for name in ['reopened-source.json','published-source.json']:
 d=json.loads((art/name).read_text());assert d['status']=='passed'
 for f,h in d['sha256'].items():assert hashlib.sha256((root/f).read_bytes()).hexdigest()==h,f
assert json.loads((art/'handoff.json').read_text())['status']=='passed'
summary={'version':'prism-5.2','verified_utc':now,'status':'passed','suites':reports,'total_steps':sum(s['steps'] for s in reports.values()),'scope':['Each successful welcome adds one guest, capped at 12 plus the concierge; counts replicate to both local clients and saved welcomes restore the crowd.','Every installation has vibrant local lighting with gentle pulses and reduced-motion support.','Lift relocated to the rear central bay; all four native button destinations and approaches tested.','Away income is 1% plus one percentage point per prestige, with dynamic HUD and office labels.','Hospitality consoles, lamps, books, drinks and salon details accompany purchased structures and furnishings.','Spatial checks cover 80 installations, 256 furnishings and 624 windows across all four rotated plots.'],'iteration_fixes':['Moved the architecture exhibit aside after visual review to clear the rear lift entrance; added a ground-floor approach check.','Reset Studio test mode after a multiplayer launch omitted its test arguments; two-client retry passed.','Guest animation test now observes walking across time after opening destinations.','Corrected a stale expected balance in the ambiguous committed-load retry test; all 25 persistence cases pass.'],'source_verification':str(art/'reopened-source.json'),'published_source_verification':str(art/'published-source.json'),'screenshots':str(art/'gallery'),'console_review':'No game-script runtime errors in passing suites; see individual console files for Studio diagnostics.','limitations':['External Roblox launcher, mobile and low-end hardware were not tested.','The scene remains stylized and primarily procedural; custom mesh models and authored PBR maps would be needed for a larger realism upgrade.','Full-density frame sample is for this Studio/Wine setup, not a production device benchmark.','Schema4 is unchanged; new offline rates and save/rejoin/retry behavior tested through the production store abstraction. A live cloud round-trip was not repeated.']}
for line in json.loads((art/'spatial/console.json').read_text())['content'][0]['text'].splitlines():
 if line.startswith('[Prism density] '):summary['density_sample']=json.loads(line[len('[Prism density] '):])
for name in ['test-results.json','completion-audit.json']:
 p=root/name
 if not (art/('previous-'+name)).exists():(art/('previous-'+name)).write_bytes(p.read_bytes())
 p.write_text(json.dumps(summary,indent=2)+'\n')
p=root/'publish-result.json';d=json.loads(p.read_text())
if not (art/'previous-publish-result.json').exists():(art/'previous-publish-result.json').write_bytes(p.read_bytes())
raw=(root/'PrismPalace.rbxl').read_bytes()
d.update(version='prism-5.2',published_utc=now,visibility='Private',visibility_evidence=str(art/'publish-final.png'),source_verification=str(art/'reopened-source.json'),published_source_verification=str(art/'published-source.json'),saved_world_verification=str(art/'handoff.json'),handoff=str(art/'handoff.json'),local_place={'path':str(root/'PrismPalace.rbxl'),'bytes':len(raw),'sha256':hashlib.sha256(raw).hexdigest()})
p.write_text(json.dumps(d,indent=2)+'\n')
print(json.dumps({'status':'passed','test_steps':summary['total_steps'],'version':'prism-5.2','saved_bytes':len(raw)}))
