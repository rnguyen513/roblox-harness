"""Index completed v5 evidence after saved-source and private publication checks."""
import json,hashlib,datetime,re
from pathlib import Path
root=Path('games/prism-palace');art=Path('artifacts/prism-v5');reports={}
for name in ['construction-final','walking-fifth','activities-final','district-final','density-final','final-circulation','multiplayer-final']:
 p=art/name/'result.json';d=json.loads(p.read_text());assert d['status']=='passed',(name,d['status'])
 reports[name]={'status':'passed','steps':len(d['steps']),'report':str(p),'console':str(p.parent/'console.json')}
for name in ['saved-source.json','published-source.json']:
 assert json.loads((art/name).read_text())['status']=='passed'
assert (art/'publish-final.png').exists()
assert json.loads((art/'handoff.json').read_text())['status']=='passed'
world=json.loads((art/'saved-world.json').read_text());assert world['version']=='prism-5.0' and world['plots']==4 and world['decorations']==64
now=datetime.datetime.now(datetime.timezone.utc).isoformat()
summary={'version':'prism-5.0','verified_utc':now,'status':'passed','suites':reports,'total_steps':sum(x['steps'] for x in reports.values()),'scope':['Empty claimable plots; twelve structural projects purchased at physical medallions.','Four floors, separately built stair flights, protected unfinished landings and an optional express lift with physical floor selection.','64 optional furnishings including large sky-floor salon suites; collection survives prestige and restores as floors are rebuilt.','Whole-estate prestige materials and added rooftop/facade detailing.','Every entrance faces the central boulevard; four complete skyline rows and a continuous distant silhouette enclose the horizon.','Five physically discoverable district visitors; discoveries persist through save and prestige.','Schema4 preserves the existing production datastore, migrates old palaces and saves structures, decorations and discoveries.','Twenty attractions walked on fully furnished floors without jumping; all twenty challenges completed through the real server/client protocol.'],'source_verification':str(art/'saved-source.json'),'published_source_verification':str(art/'published-source.json'),'saved_world':world,'gallery':str(art/'gallery'),'iteration_fixes':['Removed vault ingots that stayed visible after prestige removed the office.','Separated stacked stair flights after a real walking test found insufficient headroom.','Opened real mezzanine access gaps, with temporary guardrails until the stair or lift project is built.','Moved an upper-floor carpet clear of the stairwell after the walking test found it obstructing headroom.','Moved the lift into its own bay and arranged optional suites around the circulation routes.'],'persistence':'Current schema migration, save/rejoin maps, exact quarter-rate offline credit and 25 lease/retry/failure cases exercised using the production ProfileStore with an injected store. Live cloud persistence was verified in v3; cloud tests were not rerun for this release.','limitations':['Private computer release. External Roblox launcher and low-end/mobile devices were not exercised.','Economy tests use explicit Studio-only funds/position fixtures; this release did not repeat the previous full earned progression run.','The express lift transfers players between built landings; it is not a physically simulated moving cabin.'],'console_review':'Review passing console logs separately from Studio Assistant assertions and CoreGUI automation diagnostics.'}
for name in ['test-results.json','completion-audit.json']:
 p=root/name
 if p.exists() and not (art/('previous-'+name)).exists():(art/('previous-'+name)).write_bytes(p.read_bytes())
 p.write_text(json.dumps(summary,indent=2)+'\n')
p=root/'publish-result.json';d=json.loads(p.read_text())
if not (art/'previous-publish-result.json').exists():(art/'previous-publish-result.json').write_bytes(p.read_bytes())
raw=(root/'PrismPalace.rbxl').read_bytes()
d.update(version='prism-5.0',published_utc=now,visibility='Private',visibility_evidence=str(art/'publish-final.png'),source_verification=str(art/'saved-source.json'),published_source_verification=str(art/'published-source.json'),saved_world_verification=str(art/'saved-world.json'),handoff=str(art/'handoff.json'),local_place={'path':str(root/'PrismPalace.rbxl'),'bytes':len(raw),'sha256':hashlib.sha256(raw).hexdigest()})
d.update(cloud_persistence_tested=False,prior_cloud_persistence_evidence='artifacts/prism-v3',persistence_schema=4)
d['notes']=['Studio confirmed private publication to the existing experience.','External launcher was not exercised.','Schema4 cloud round-trip was not rerun; current persistence was tested through the production store abstraction.','Set place capacity to four before wider access.']
p.write_text(json.dumps(d,indent=2)+'\n')
print(json.dumps({'status':'passed','test_steps':summary['total_steps'],'saved_bytes':len(raw),'version':'prism-5.0'}))
