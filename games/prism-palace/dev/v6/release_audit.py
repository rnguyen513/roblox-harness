import json,hashlib,datetime
from pathlib import Path
root=Path('games/prism-palace');art=Path('artifacts/prism-v6');now=datetime.datetime.now(datetime.timezone.utc).isoformat()
reports={}
for name in ['signs','walking','spatial-final','purchase','garden-final']:
 p=art/name/'result.json';d=json.loads(p.read_text());assert d['status']=='passed' and all(x['status']=='passed' for x in d['steps']);reports[name]={'status':'passed','steps':len(d['steps']),'report':str(p),'console':str(p.with_name('console.json'))}
for name in ['reopened-source.json','published-source.json']:
 d=json.loads((art/name).read_text());assert d['status']=='passed'
 for f,h in d['sha256'].items():assert hashlib.sha256((root/f).read_bytes()).hexdigest()==h,f
assert json.loads((art/'handoff.json').read_text())['status']=='passed'
summary={'version':'prism-5.1','verified_utc':now,'status':'passed','suites':reports,'total_steps':sum(s['steps'] for s in reports.values()),'scope':['Owner signs and purchase boards replaced by flat inlays, with movement and camera obstruction disabled.','Map moved beside the public path; detached prestige signs removed.','Supports added to conversation chairs, sofas, lounge coffee tables, fountains and the rooftop crown.','Conservatory palms resized and repositioned to clear masonry and the entrance route.','Roblox Realistic lighting, full environment reflections, warm upper-floor downlights, restrained bloom and reduced overexposure.','Spatial assertions cover 80 attractions, 256 furnishings, 624 transparent unobstructed windows, 32 player-facing arcade screens and level floor surfaces on all four rotated plots.','Physical entrance and all twenty attractions walked without jumping; conservatory route repeated after foliage adjustment. Native E claim, construction and attraction purchase verified.'],'iteration_fixes':['Initial flat-marker assertion measured a rotated cylinder in local coordinates; corrected it to measure vertical world extent.','Broader visual overlap checks included noncolliding foliage and found conservatory leaves passing through exterior/office walls. Adjusted palms and passed the stricter check, including partitions.','Lighting comparison revealed overexposure around the chandelier; reduced local illumination and exposure while preserving colored accents.'],'source_verification':str(art/'reopened-source.json'),'published_source_verification':str(art/'published-source.json'),'screenshots':str(art/'gallery-final'),'conservatory_screenshot':str(art/'garden-final/viewport-0.jpg'),'console_review':'No game-script runtime errors in passing suites. The construction suite recorded two Studio CoreGUI mouse-position warnings; target UI changes and server acknowledgements passed.','limitations':['External Roblox launcher, mobile and low-end hardware were not tested.','The scene remains stylized and primarily procedural; custom mesh models and authored PBR maps would be needed for a larger realism upgrade.','Full-density frame sample is for this Studio/Wine setup, not a production device benchmark.','Schema and cloud persistence unchanged; live cloud round-trip was not repeated.']}
for line in json.loads((art/'spatial-final/console.json').read_text())['content'][0]['text'].splitlines():
 if line.startswith('[Prism density] '):summary['density_sample']=json.loads(line[len('[Prism density] '):])
for name in ['test-results.json','completion-audit.json']:
 p=root/name
 if not (art/('previous-'+name)).exists():(art/('previous-'+name)).write_bytes(p.read_bytes())
 p.write_text(json.dumps(summary,indent=2)+'\n')
p=root/'publish-result.json';d=json.loads(p.read_text())
if not (art/'previous-publish-result.json').exists():(art/'previous-publish-result.json').write_bytes(p.read_bytes())
raw=(root/'PrismPalace.rbxl').read_bytes()
d.update(version='prism-5.1',published_utc=now,visibility='Private',visibility_evidence=str(art/'publish-final.png'),source_verification=str(art/'reopened-source.json'),published_source_verification=str(art/'published-source.json'),saved_world_verification=str(art/'handoff.json'),handoff=str(art/'handoff.json'),local_place={'path':str(root/'PrismPalace.rbxl'),'bytes':len(raw),'sha256':hashlib.sha256(raw).hexdigest()})
p.write_text(json.dumps(d,indent=2)+'\n')
print(json.dumps({'status':'passed','test_steps':summary['total_steps'],'version':'prism-5.1','saved_bytes':len(raw)}))
