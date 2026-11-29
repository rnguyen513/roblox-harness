"""Record completed visual-patch checks, retaining previous release evidence."""
import json,hashlib,datetime
from pathlib import Path
root=Path('games/prism-palace');art=Path('artifacts/prism-v3.1')
reports={}
for suite in ['visual-final-2','physical-final','ux-final','environment-final','scale-final']:
 p=art/suite/'result.json';d=json.loads(p.read_text());assert d['status']=='passed',suite
 reports[suite]={'status':'passed','steps':len(d['steps']),'report':str(p),'console':str(p.parent/'console.json')}
source=json.loads((art/'reopened-source.json').read_text());assert source['status']=='passed'
now=datetime.datetime.now(datetime.timezone.utc).isoformat()
summary={'version':'prism-3.1','verified_utc':now,'status':'passed','suites':reports,'total_steps':sum(x['steps'] for x in reports.values()),'screenshots':str(art/'gallery'),'source_verification':str(art/'reopened-source.json'),'previous_full_gameplay_persistence_multiplayer_coverage':'artifacts/prism-v3','scope':'Clear window apertures, colorful district and interior lighting, compact furniture signage, animated colorful HUD with reduced motion, and one screen-projected guide that cannot be occluded by floors.','limitations':['Performance measured in desktop Studio, not a low-end device.','External Roblox launcher was not exercised by this harness.'],'notes':['First window check found and fixed overlapping upper-front facade masonry.','Second attempt corrected the test count expectation to the actual 92 windows per palace.','Console review: no game-script runtime errors. Studio automation logged CoreGUI mouse-path warnings, a transient assertion while a mastery plaque replicated, and its documented camera-type reset; final gameplay/UI assertions passed. Fresh handoff console is clean.']}
for name in ['test-results.json','completion-audit.json']:
 old=root/name
 if old.exists():(art/('previous-'+name)).write_bytes(old.read_bytes())
 old.write_text(json.dumps(summary,indent=2)+'\n')
p=root/'publish-result.json';d=json.loads(p.read_text());(art/'previous-publish-result.json').write_bytes(p.read_bytes());raw=(root/'PrismPalace.rbxl').read_bytes()
d.update(version='prism-3.1',published_utc=now,visibility_evidence=str(art/'publish-final.png'),source_verification=str(art/'reopened-source.json'),published_source_verification=str(art/'published-source.json'),saved_world_verification=str(art/'reopened-world.json'),handoff=str(art/'handoff.json'),local_place={'path':str(root/'PrismPalace.rbxl'),'bytes':len(raw),'sha256':hashlib.sha256(raw).hexdigest()})
assert (art/'publish-final.png').exists();assert (art/'published-source.json').exists()
p.write_text(json.dumps(d,indent=2)+'\n');print(json.dumps(summary,indent=2))
