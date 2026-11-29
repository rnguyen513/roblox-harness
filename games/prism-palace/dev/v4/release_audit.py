"""Index verified modernization evidence only after private publication."""
import datetime,hashlib,json,re
from pathlib import Path
root=Path('games/prism-palace');art=Path('artifacts/prism-v4')
reports={}
for suite in ['modern-final','visual-final','physical-final','families-final','core-final','ux-final','prestige-final','environment-final','scale-final','security-final','multiplayer-final','adaptive-final','guide-camera-final','natural-final']:
 p=art/suite/'result.json';d=json.loads(p.read_text());assert d['status']=='passed',(suite,d.get('status'))
 reports[suite]={'status':'passed','steps':len(d['steps']),'report':str(p),'console':str(p.parent/'console.json')}
for name in ['reopened-source.json','published-source.json']:
 assert json.loads((art/name).read_text())['status']=='passed'
for name in ['publish-final.png','reopened-world.json','handoff.json']:
 assert (art/name).exists(),name
natural_text='\n'.join(b.get('text','') for b in json.loads((art/'natural-final/console.json').read_text())['content'])
natural_milestones=[json.loads(x) for x in re.findall(r'\[Prism natural milestone\] (\{[^\n]+\})',natural_text)]
natural_finish=re.search(r'\[Prism natural\] passed ([0-9.]+) seconds',natural_text)
assert len(natural_milestones)==20 and natural_finish,'Missing earned-run evidence'
natural={'attractions':20,'first_prestige_seconds':float(natural_finish.group(1)),'milestones':natural_milestones,'funding_or_fixture_teleports':False}
(art/'natural-final/progression.json').write_text(json.dumps(natural,indent=2)+'\n')
world=json.loads(json.loads((art/'reopened-world.json').read_text())['content'][0]['text'])
assert world['version']=='prism-4.0' and world['windows']==368 and world['plots']==4 and world['meshParts']==44
assert json.loads((art/'handoff.json').read_text())['status']=='passed'
source=json.loads((art/'reopened-source.json').read_text())
now=datetime.datetime.now(datetime.timezone.utc).isoformat()
summary={'version':'prism-4.0','verified_utc':now,'status':'passed','suites':reports,'total_steps':sum(x['steps'] for x in reports.values()),'earned_progression':{'report':str(art/'natural-final/progression.json'),'first_prestige_seconds':natural['first_prestige_seconds']},'screenshots':str(art/'gallery'),'source_verification':str(art/'reopened-source.json'),'published_source_verification':str(art/'published-source.json'),'saved_world_verification':str(art/'reopened-world.json'),'research':str(root/'docs/v4-plan.json'),'generated_asset_provenance':str(root/'docs/v4-assets.json'),'iteration_findings':['The close-camera probe found the guide disappearing when the torso projected behind the camera. A visible origin and finite camera-space bearing now cover close, behind and side views.','The final earned run completed all 20 attractions and first prestige without test funding, fixture teleports or interventions. Later changes only refine guide projection and two feedback labels; focused UI/guide checks cover them.','A stricter window test found decorative ribs and a vault partition crossing pane centers; all 368 centers are clear after correction.','One multiplayer attempt had zero clients join in the long-running Wine session. The saved place reopened after container restart and the repeat passed with two real clients.','The adaptive test was corrected to account for Roblox GUI inset coordinates; native screenshots confirmed the UI itself was already in bounds.'],'scope':['Modern illustrated collection grid, search, filters, 3D previews, milestone progress and new activity reward presentation.','One nearby interaction card supports pointer holds and native keys; purchasing and playing remain physical.','Slow colorful UI lighting with reduced motion, compact station labels, direct guide that stays visible above floors.','Landscaped courtyards, layered facades, jewel-colored salon halos and textured lounge furniture.','Clear facade openings and wall art moved onto solid partitions.','All twenty playable attractions, eleven control families, four prestige finishes, real walking and multiplayer isolation verified.'],'persistence':'ProfileStore and schema unchanged in this release. Exact 25% offline credit and real cloud save/rejoin were verified in artifacts/prism-v3; those cloud tests were not rerun for this visual/UI update.','limitations':['Private computer release; desktop resize checks are not mobile or controller validation.','External Roblox launcher and low-end-device performance were not exercised by this harness.','Research references are established games, not a verified live chart ranking; no chart or retention guarantee.'],'console_review':'Game-script runtime errors were not observed in passing runs. Studio automation can log CoreGUI mouse-path warnings and camera-type restoration notices; actual target actions and server acknowledgements are checked separately.'}
for name in ['test-results.json','completion-audit.json']:
 p=root/name
 if p.exists() and not (art/('previous-'+name)).exists():(art/('previous-'+name)).write_bytes(p.read_bytes())
 p.write_text(json.dumps(summary,indent=2)+'\n')
p=root/'publish-result.json';d=json.loads(p.read_text())
if not (art/'previous-publish-result.json').exists():(art/'previous-publish-result.json').write_bytes(p.read_bytes())
raw=(root/'PrismPalace.rbxl').read_bytes()
d.update(version='prism-4.0',published_utc=now,visibility='Private',visibility_evidence=str(art/'publish-final.png'),source_verification=str(art/'reopened-source.json'),published_source_verification=str(art/'published-source.json'),saved_world_verification=str(art/'reopened-world.json'),handoff=str(art/'handoff.json'),local_place={'path':str(root/'PrismPalace.rbxl'),'bytes':len(raw),'sha256':hashlib.sha256(raw).hexdigest()})
p.write_text(json.dumps(d,indent=2)+'\n')
plan=json.loads((root/'docs/v4-plan.json').read_text());plan.update(status='verified_private_playable_release',completed_utc=now);(root/'docs/v4-plan.json').write_text(json.dumps(plan,indent=2)+'\n')
print(json.dumps({'status':'passed','checks':summary['total_steps'],'source_files':source['files'],'saved_bytes':len(raw)},indent=2))
