# Epic Boss Battle

An industrial military science-fiction factory tycoon. Four independent foundries
manufacture replaceable armies that cooperate against a shared, escalating boss
in the central containment arena. **0.16.0-mobile** is published as a private development preview.
Publication metadata is recorded in `experience.json`.

[Private Roblox experience](https://www.roblox.com/games/82085297893780) ·
[Creator dashboard](https://create.roblox.com/dashboard/creations/experiences/10769834171/overview)

## Mobile layout and touch controls — v0.16

Phones and tablets use a compact HUD with a centered support tray, separate fire
and jump targets, and an icon dock. Locked support abilities stay out of the tray.
Menus hide the combat HUD and temporarily hide Roblox chat; closing restores it.
The fullscreen command menu uses the safe screen area. Short landscape screens
have a scrolling icon sidebar, five unit-level columns per page, and 44-pixel
purchase targets. Wide screens keep ten columns. Guide, production, boss intel,
briefing and mounted gatling controls fit the smaller viewport.

Hold-to-fire now owns its initiating touch, so releasing a second finger does not
stop fire. Mobile taps outside the fire button no longer activate the equipped
weapon. The fire button sits above the native jump control; gatling controls
replace the support tray while mounted.

Command previews are created only for visible rows, at most two per 0.1 seconds.
Factory and intel preview rotations run at 10 Hz. Decorative factory animations
run at 20 Hz on touch devices and stop updating beyond 190 studs. Touch devices
show at most 180 cosmetic core pellets (120 with reduced motion), while server
resource accounting, combat damage, army caps and progression remain unchanged.

Studio device-simulator checks cover iPhone 7 (667×375), iPhone XR (896×414),
iPad (1024×768), and desktop. Native input tests cover credit upgrades, premium
creator MAX, paging, all tabs, sustained fire/release, support cooldowns, cinematic
mode and gatling controls. Evidence: `artifacts/epic-boss-battle-v016/`.
Physical-device frame rate, battery and thermal behavior remain unverified.

## Textured prestige units — v0.15

All six prestige archetypes now use original textured mesh models generated in
Roblox Studio: Arc Strider, Siege Roller, Sun Lance, Tempest Carrier, Gravity
Warden, and Dreadnought. Their geometry is shared by deployed units, factory
workpieces, and command-menu previews. Higher Marks reuse the same archetype
with additional reactor sparks. Mutations still double the model's scale.

Armor tinting is gentler on these models so the surface details remain visible;
existing halos, electricity, auras, and reduced-motion/distance controls remain.
Combat stats, progression, the fifty-unit cap, and arena-only spawn landings are
unchanged. The templates fit within the existing deployment envelope.

Provenance and published asset IDs: `docs/prestige-model-assets.json`.
Actual-model screenshots: `artifacts/epic-boss-battle-v015/prestige-model-gallery.html`.
The saved asset library now has 19 templates and 83 mesh parts.

## Arena-only spawn impact — v0.14.1

When a boss lands, only units within the arena’s 96-stud radius are destroyed.
Units still in the factory or approaching outside the arena survive. The check
uses each unit’s server position at impact; regular slam damage is unchanged.

## Prestige energy and visual command menu — v0.14

Bronze, silver, gold, platinum, diamond and dark-matter prestiges now light the
foundry with matching neon eaves, foundation strips, gate accents, pillars and
rear-deck trim. Local beacons add a tier-colored glow without changing arena
lighting. Specialty units have broken energy halos, electrical arcs, reactor
lights, particle auras and motion trails. Their effects respect reduced motion;
particles and trails stop beyond 150 studs and pulse updates run at 12.5 Hz.

The command menu uses illustrated navigation, compact cards and short stat labels.
The Units tab is a roster with one unit per row and ten aligned level boxes per
page. Filled boxes mark purchased levels; the outlined next box buys one level
with credits. Shared page arrows cover prestige-expanded caps. Credit, premium,
FREE MAX and production pause controls remain available per row. Extra purchase
and progression information is behind the **i** button; prestige still requires
an explicit reset confirmation. The header compresses on short landscape screens.

The rear foundry grows from 151×42 to **199×56 studs**, with 32-stud machine spacing,
32-stud deck spacing, wider access and more separation from the main factory.
The canyon rim moves outward to clear the new footprint. AC-130 control, B-2
control and ion cannon mounts move to separate side pads, clear of stairs, walls
and pressure tanks. Supply and deployment paths follow the expanded geometry.

Generated marketing art is saved at `assets/marketing/thumbnail-v014.png` with its
prompt in the adjacent text file. It was created with the built-in image-generation
tool and uploaded as asset **107777533709064**. Roblox approved the thumbnail and
activated it for this experience's homepage listing. Upload/status evidence is in
`artifacts/epic-boss-battle-v014/`.

## Dedicated prestige foundries and premium MAX — v0.13

Prestige unlocks an additional purchasable machine and an independent unit training
line. These are new models and archetypes with their own recipes and weapons:

| Prestige | Unit | Dedicated machine |
| --- | --- | --- |
| 1 | Arc Strider | Tesla Weavery |
| 2 | Siege Roller | Kinetic Sphere Press |
| 3 | Sun Lance | Helios Optics Lab |
| 4 | Tempest Carrier | Missile Train Works |
| 5 | Gravity Warden | Singularity Crucible |
| 6 | Dreadnought | Mobile Fortress Dock |

Later prestiges add independent higher-Mark stations and units, with 50% stronger
stats per Mark. Six bays fit on each rear foundry deck; additional decks have an
owner-operated personnel lift. Core supply conveyors feed the owned machines;
a freight lift and raised output conveyor merge into the central deployment line.
Regular units retain their identities. New units share the 50-unit limit and 1%
mutation chance, support pause/resume, and save their own training and jobs.
All machines and training unlocked by the current prestige must be maxed before
prestiging again. The next prestige's locked station is excluded.

Every Robux purchase uses a black-and-gold button with the Robux logo. Engineering,
unit training, weapons and support upgrades also have a **MAX** button. Its quote
sums the exact remaining upgrade costs and selects the covering credit product;
leftover purchased credits stay in the wallet. Server validation preserves gates,
level caps and stale-receipt handling. Purchases above the largest product are
explicitly labeled **TOP UP**, with no promise of reaching MAX in one purchase.
The verified creator sees **FREE MAX** and spends neither Robux nor credits.

Evidence: `artifacts/epic-boss-battle-v013/` and `docs/validation.json`.

## Creator access and Robux icons — v0.12.1

Robux purchase buttons use Roblox's built-in Robux logo beside the live price;
credit purchases retain their CR label. For the verified creator account
`rnguyen513` (user ID `8704762681`) in Epic Boss Battle, paid buttons show **FREE**.
Credit packs add their advertised credits, upgrades apply without deducting credits,
and permanent 2× damage is granted automatically. These paths never open a Roblox
checkout. Upgrade boss gates, caps, terminal proximity and request throttling remain.
Creator grants use the normal profile save and survive sessions under the existing
prestige rules. Upgrade grants do not also award a rounded credit pack.

Eligibility is checked against the account ID and universe ID on the server,
independent of client flags, display names, pass ownership or profile data.
Normal players still use MarketplaceService purchase confirmations and receipts.

## Robux shop — v0.12

The master terminal now includes a Shop tab with repeatable credit packs and a
**199 Robux permanent 2× damage pass**. The pass doubles personal, soldier,
Gatling and support damage, stacks with prestige, and survives prestige resets.
It does not raise the boss-health power estimate. Featured packs cost 5, 25,
100, 250, 500 and 1,000 Robux and grant 100 credits per Robux.

Machines, engineering, unit training, weapons and support cards also offer a
Robux button. Each buys the smallest configured credit pack covering the full
upgrade cost (minimum 5 Robux), applies the selected upgrade, and retains the
unused credits. Boss requirements and level caps still apply. A stale selection
or delayed receipt grants the advertised credits without buying a different
upgrade. For costs above the largest Roblox product, the card explicitly offers
credits toward the upgrade; buying the final upgrade still uses its full credit cost.
Purchased credits, like earned credits, reset when prestiging.

`monetization.json` records registered product IDs for this experience. The UI
fetches current Roblox prices; Roblox supplies the final confirmation. Only the
server's ProcessReceipt callback grants purchased consumable products. Delivery and its
receipt journal save atomically in the existing profile; a separate permanent
receipt archive prevents replay after journal cleanup. Failed saves remain pending
for Roblox retry. Delayed wallet overflow is retained in a paid credit reserve.
Pass ownership is verified server-side on join and after purchase.

Catalog maintenance: `python3 dev/configure-shop.py --key-file /path/to/key`
verifies registered names and prices; `--apply` creates missing entries. The key
is read locally and never included in source, build artifacts or the game.
Studio uses isolated receipt history; no real Robux was spent during verification.
Evidence: `artifacts/epic-boss-battle-v012/` and `docs/validation.json`.

## Master command and permanent progression — v0.11

The master terminal at the front of each claimed factory opens a fullscreen
command menu. Nine tabs cover machines, engineering, units, weapons, support,
daily rewards, achievements, prestige, and rankings. Cards display 3D models,
upgrade caps, costs, and progress. The front spawn puts commanders beside their
terminal. Upper-floor consoles are decorative tactical displays; arsenal pads
still equip weapons. All upgrade purchases validate proximity to the one master
terminal on the server. Support activation still works anywhere.

Prestige requires all base and currently unlocked prestige machines, all three
engineering upgrades, all available unit training lines, all three personal
weapons, and all five support abilities to be maxed. It resets credits, boss unlocks, machines, upgrades, cores, jobs,
and the deployed army. Lifetime bosses/damage, achievements and claim states,
login streaks, settings, hints, and previous prestige rewards persist. A solo
prestige restarts at boss one; it does not reset other commanders' shared fight.
The UI asks for a second click before resetting.

Each prestige multiplies outgoing personal, army, Gatling, and support damage
by **1.5** and raises **every upgrade cap by 5**. Engineering begins at 20;
unit, weapon, and support levels begin at 10. Prestige damage does not raise the
boss-health power estimate. Existing numeric safety ceilings remain in effect.
Factory equipment and units receive bronze, silver, gold, platinum, diamond,
and dark-matter finishes. As of v0.13, specialty units have independent machines and entirely new models,
as listed above. They no longer replace regular units automatically.

Every produced unit independently has a **1% mutation chance**: twice the visual
size, ten times HP, damage and healing, with a gold/orange glow and particle aura.
Mutants share the 50-unit cap. Live armor/training changes preserve their health
multiplier. Spawn landings kill units inside the arena, including mutants; units outside survive.

Daily rewards use UTC calendar days, once per day: 250, 400, 650, 1,000, 1,500,
2,200 and 3,500 credits over a repeating seven-day cycle. Missing a day restarts
the streak; same-day reconnects cannot extend it or duplicate claims. Twelve
achievements track lifetime combat, production, caches, mutations, streaks and
prestige. Their rewards are claimed once. Neither system grants offline income.

An arena display, the Rankings tab, and Roblox's player list show **current-server
commanders' lifetime prestige, boss victories and damage**, sorted by prestige,
bosses and damage. This is a server leaderboard, not a global ordered datastore.

Geometry fixes remove duplicate ion-rifle coils, repair deck/platform/landing
joins, separate conveyor treads and rails, and inset overlapping coplanar block
faces during construction. Generated meshes and non-overlapping joins are retained.
Evidence and test details: `artifacts/epic-boss-battle-v011/`, `docs/validation.json`.
The existing profile namespace is unchanged; player progress is not globally reset.

## Seismic damage and army limit — v0.10.3

Each commander can field **50 living units**, shared across all unit types.
At capacity, assemblers pause without consuming more cores; paid jobs keep their
progress and resume when there is room. The production panel displays the army
count and ARMY FULL state. Existing living units are not culled to make room.

Boss spawn landings destroy NPC soldiers inside the arena at impact, regardless of HP.
The arena boundary is inclusive (96 studs from its center, measured horizontally).
Units outside, including factory convoys, survive. Regular seismic slams use their marked area and level-scaled damage,
so sufficiently armored soldiers can survive. Boss attacks start at 360 damage
to units and compound by 15% per level:
`round(360 × 1.15^(bossLevel − 1))`, before existing phase multipliers.
The old 2,400 damage cap is removed; the shared numeric safety ceiling remains.
Player hits remain lethal, with the existing jump/telegraph avoidance rules.
Factories and saved purchases survive spawn landings.

Nuclear fireballs now expand to 180 studs across (previously 72), with a
165-stud shockwave radius, a taller/wider mushroom cloud and a warm light flash.
Reduced motion uses a smaller 100-stud fireball and omits the mushroom particles.
This changes the visual blast; nuclear damage and friendly-fire rules stay intact.

v0.10.2 corrects regular slams to use HP damage.
v0.10.3 changes boss damage to compound by 15% per level and lowers the army cap to 50 per commander.
Evidence: `artifacts/epic-boss-battle-v0103/` and `docs/validation.json`.

## Battle pacing, nuclear support, and cinematic view — v0.10

Boss damage scales by `1 + 0.30n + 0.025n²`, where `n = bossLevel − 1`,
for personal weapons, units, Gatling and support. Health is calibrated against a
reference loadout for a 110-second fight, adjusted for team power and player count.
The tuning uses 65% firing uptime, replacement-army survival, and available support.
Across 192 seeded combat simulations (16 levels, 1/2/4 players, four seeds),
scenario means were 92–112 seconds. Actual fights depend on upgrades, dodging,
army survival and ability use; extra gear still helps and teams finish faster.
Automatic level damage is excluded from team power to avoid inflating health twice.

In v0.10, living deployed units had no population cap or replacement quota; v0.10.1 replaces this with 100 per commander. Assemblers
continue whenever enabled and supplied with fusion cores; living units are never
removed to make room. Rendering a very large army still costs client performance.

B-2 nuclear support unlocks after defeating boss 12 and owning Railgun Works.
A flying-wing bomber passes overhead, drops a warhead, and produces a golden
fireball, ground shockwave and rising smoke. Base explosive damage is 24,000,
with level scaling, support upgrades and a 150-second cooldown. Its upgrade and
cooldown persist. The strike damages the boss without damaging friendly factories.

AC-130 activations now combine 20 heavy-cannon rounds, 60 rapid kinetic
machine-gun rounds and six guided rockets. The aircraft has a six-barrel gun
and twin rocket pods; yellow tracers, arcing rockets and distinct audio show
which weapon is firing. All three share the existing support upgrade and cooldown.

Bosses start at 70% size, grow each level, and reach the current full size at
level 10. Model proportions, animation pivots, targeting and tracking lights use
the same scale; later levels cannot enlarge them further.

The CINEMA button or C enters an orbiting spectator camera, alternating wide boss
shots, low angles and highlighted friendly units. All game HUD buttons disappear.
Click, tap or press C to exit; death also restores the normal camera and controls.
Roblox platform controls may remain visible. Reduced motion uses a slower wide orbit.

Boss sounds use a dedicated louder sound bus and gentler distance falloff across
the arena. Ordinary weapon sounds cannot evict boss cues; the sound toggle mutes
both buses. Four burning wrecks and eight road flares add warm pools of light.
The downward floor fill is slightly brighter while dark global ambience remains.

This revision preserves existing player progress. Current evidence is in
`artifacts/epic-boss-battle-v010/` and `docs/validation.json`.

## Command and combat revision — v0.9

Four command terminals serve the upper arsenal floor. The front overlook has a
player-controlled six-barrel Gatling: use its prompt, hold the fire button or aim
with the mouse, and leave with E or Space. Ammunition is unlimited. Forty rounds
fill its heat meter; overheating locks fire for six seconds. Heat survives
leaving/re-entering the mount. The server validates ownership, aim, cadence,
operator health and rewards.

All support abilities activate anywhere while alive, including the arena and
Gatling mount. Grey cooldown fills and large countdowns show when they recover.
The AC-130 continuously circles the arena, firing only on activation. Ion cannon
base damage is 4,200; AC-130 rounds deal 420 each across a 20-round barrage.

Upgrade prices grow by 35% per level. Personal weapon upgrades start at
100 / 250 / 450 CR, support upgrades at 125 / 350 / 700 / 1,000 CR, and global
engineering at 90 / 70 / 110 CR. Most later machines also cost substantially less.
Existing saves and unlock requirements remain intact.

Each production machine has a unit-training prompt. Its ten persistent upgrades
add 20% of base damage (or drone healing) and 15% of base health per level, alongside
global engineering. Existing soldiers retain their health percentage when their
maximum health increases. Training must be purchased at the corresponding machine.

Direct player, NPC and support hits have a 15% chance of a double-damage critical,
with a bright CRIT marker. Criticals earn one hit reward; burn ticks cannot crit or
mint credits. Each boss enters distinct phases at 50% and 25% health, with a
three-second warning before its special attack. Crossing both thresholds queues
both transitions once. Void Executor concentrates amplified damage within its X
lanes; the gaps remain safe.

Bosses now have deep spatial roars, growls, snarls and a Void Executor phase laugh.
Each has a different pitch and processing; nonverbal vocals accompany landings,
phase transitions, defeat, and occasional attacks/patrols. Vocal spacing limits
repetition, priority cues replace previous vocals, and the sound setting mutes them.
The main HUD uses floating text and bars without outer background boxes. Colorful
buttons and cooldown fills remain readable.

Dark ambient lighting returns, with eight tower searchlights tracking the moving
boss. v0.9.1 adds four dim, downward-facing floor lights to reveal deck markings
and rubble while retaining dark global ambience. The twelve-minute day/night cycle stays.

Conveyors are constructed from owned production machines: the central deployment
line, occupied-side supply trunks, and individual input/output branches extend as
purchases require them. Fresh factories have only the core landing tray. Repeated
state updates retain existing geometry. Rear core drops shower bouncing cyan/lime
pellets that visibly travel down the supply belts. Three cosmetic pellets represent
one earned core; accounting remains exactly one core per ten boss-hit credits.
Drop delivery supports denser streams, and local visual limits/reduced-motion mode
bound the effect load. Assemblers still consume their actual recipe inputs.

Validation and publication evidence: `docs/validation.json` and
`artifacts/epic-boss-battle-v09/` at the workspace root.

## Fire support revision — v0.7

Four support weapons fire from visible factory emplacements or an orbiting AC-130.
Their colored UI buttons appear anywhere while the commander is alive (v0.9). Activation costs no credits; each weapon has an independent cooldown.
Cooldown deadlines persist across reconnects, and a burst cannot carry damage
into the next boss. Direct hits now follow the v0.8 scaled credit / fusion-core rule. The AC-130 has four animated propellers, positional engine audio and a
sustained downward cannon barrage.

| Ability | Required station | Boss clear | Cooldown |
| --- | --- | ---: | ---: |
| Turret burst | Infantry assembler | 0 | 30 s |
| Missile barrage | Armored foundry | 3 | 50 s |
| Ion cannon | Drone assembler | 5 | 75 s |
| AC-130 air support | Titan gantry | 8 | 100 s |

The personal arsenal unlocks the service rifle immediately, rocket launcher at
boss 2, and ion rifle at boss 5. Select weapons and purchase their individual
upgrades in the armory. Each weapon has ten upgrade levels, adding 25% of base
damage per level; engineering calibration also applies. Selected weapons and
levels save. Switching weapons cannot bypass a pending firing cooldown.

The tactical terminal now occupies the rear of the full upper arsenal floor. Exterior stairs on the left lead upstairs. Railings, screens and
server racks overlook the production floor, with extra roof clearance. The front
gate has no deployment lettering.

Bosses descend from the sky for 2.8 seconds, then land with a seismic visual blast,
layered impact audio and distance-limited shake. They become vulnerable on landing.
A broad server-controlled patrol and deliberate turns continue between attacks;
they hold their position during telegraphs. Shots, hitmarkers and warning geometry
follow the moving boss. The top health bar now includes the current level.

Eight wrecked vehicles, four collapsed industrial structures and scattered debris
fill the diagonal edges of the arena. Ruins are decorative and do not obstruct
approach routes or invalidate ground danger zones. Loose glowing fusion pellets
use local gravity and bounce on the rear conveyor; server resource accounting
remains authoritative, so cosmetic physics cannot lose or duplicate inventory.

Credit caches pay `round(30 × 1.25^(bossLevel − 1))`: 30, 38, 47, 59,
73 CR for levels 1–5. Prompts update when the active boss level changes, and
collections use the server's current level. Cache income still creates no cores.
A shared 12-minute day/night cycle uses the server epoch on all clients; ambient
lighting stays readable at night while factory lights, weapons and cores stand out.

The HUD uses colored support cards, accented controls and rounded panels. Victory
feedback is only **BOSS DEFEATED** and the credit bonus. Animated unlock cards show
new stations, abilities and personal weapons when a boss clear raises the best
record; large batches can scroll. Reduced motion disables shake and unlock sparks.
Boss slam, missile, reactor and walking cues now have distinct sounds, and the
sound toggle controls the entire mix.

No additional progress reset occurs in this revision. It uses the v0.6 profile
namespace and preserves existing factories, credits, cores and saved hints.

## Fusion revision — v0.6

New players start with **zero credits** and a free fusion-core spawner. Equip the service rifle
and hit the boss: direct hits start at **10 CR**, independent of damage, and
compound by 10% per boss level in v0.8. Unit and support hits use the same rate. Thermal burn ticks deal damage and show
hitmarkers without creating additional hit rewards. Boss-defeat bonuses remain.
Sixteen glowing credit caches start at 30 CR, scale by 25% per boss level
(rounded to whole credits, capped at the wallet limit), and replenish after
exhaustion. Ore is no longer a currency, purchase cost, or HUD resource.

Purchase the infantry assembler for 160 CR. Each 10 credits earned from a direct
boss hit queues exactly one fusion core at the free spawner. Cache collections,
boss-defeat bonuses and burn ticks generate no cores. Cores drop visibly onto the
rear belt, then feed assemblers around the outside of the factory. Finished units
merge into one central deployment belt. Conveyor beds meet at their edges without
crossing. The intermediate refinery/resource machine chain has been removed.

Assemblers consume 1/2/4/3/6/8 cores for riflemen/heavy gunners/tanks/drones/walkers/
rail crawlers. Pending drops, paid jobs and progress persist without duplication
or charging inputs again after reconnecting. There is no offline production.

The central arena is **192 studs across** (previously 120). Foundries sit farther
out to preserve safe factory floors and clear deployment roads. The historical v0.6 health formula below was replaced by v0.10 pacing calibration:

`4800 × (1 + 0.36 × (wave − 1))^1.65 × max(1, teamPower / 20)^0.62`

**Any boss attack that hits a commander is lethal.** Ground slams can be jumped;
missile circles, ion fields, and lance lanes must be avoided. The Iron Warden
alternates seismic attacks with a targeted barrage every third attack, and now
has wide armored legs, hydraulic supports, reinforced knees, and siege boots.
Boss damage to soldiers starts at 180, so replacement waves matter.

Advanced production requires both credits and a personal boss-clear record:

| Production | Required boss defeated |
| --- | ---: |
| Heavy gunners | 1 |
| Siege tanks | 3 |
| Repair drones | 5 |
| Assault walkers | 8 |
| Rail crawlers | 12 |
| Command uplink | 15 |

Riflemen use kinetic damage, heavy gunners ignite thermal burns, tanks fire
explosive shells, walkers use plasma, and rail crawlers use ion fire. Boss armor
reacts differently to each type. Colored tracers, impact sparks, explosions,
fragments, smoke, ion arcs, screen shake, and pooled hitmarkers distinguish hits.
Arcing shells, missile launches, plasma trails, expanding pressure waves and
seismic debris make heavy combat more visible. Reduced-motion mode disables
shake and reduces particle bursts.

Attack tutorial popups appear once per attack type and are saved across sessions.
Floor telegraphs and attack sounds remain active on every attack.

The main HUD shows the boss's name and a wide health bar, credits, a small bosses-beaten counter, a compact next
unlock, and action buttons. Detailed materials and unit information live in the
factory menu. There is no Cooperative Forces panel or persistent waypoint.

## Controls

- **E / proximity prompt:** construct at a purchase pad or collect a credit cache.
- **B:** armory, personal weapon selection, and engineering upgrades; purchase at any upstairs command terminal; unit training is purchased at its production machine.
- **F:** factory dashboard, consumed recipes, and production controls.
- **H / J / Bosses button:** enemy intel.
- **G:** field guide, sound, and reduced-motion settings.
- **1 / Equip button:** equip or holster your selected personal weapon.
- **Hold mouse / FIRE:** shoot the boss; rifle/rocket/ion ranges are 92/104/115 studs.
- **Space:** jump over the seismic slam; leave other marked danger zones.
- **Gatling prompt / hold FIRE:** man the upper-floor gun; E or Space exits.
- **C / CINEMA:** toggle cinematic camera; click/tap also exits.
- **Support cards:** activate unlocked abilities from anywhere.

## Persistence

Credits, purchased machines, upgrades, boss records, fusion cores, pending drops,
per-unit training, production choices, paid jobs, manufacturing progress, one-time hints and settings
persist. Active soldiers rebuild after joining. Nothing advances while offline.

**The user-requested global progress reset ships in v0.6.** Live profiles use the
new `EpicBossBattle_FusionReset_20261008` namespace. Every player starts fresh when
joining a server running v0.6; old `EpicBossBattle_v1` data remains available only
for rollback and is not migrated. Keep the new namespace unchanged in subsequent
revisions. Atomic session leases, autosaves and failed-load protection remain.
Studio normally uses session-only profiles; isolated cloud QA checks real saves.

## Development

From `/home/ryan/misc/roblox`:

```sh
python3 scripts/project.py rojo games/epic-boss-battle/default.project.json --place games/epic-boss-battle/EpicBossBattle.rbxl
./scripts/container-up.sh
```

Connect Rojo at `localhost:34872`. The desktop is available at
http://127.0.0.1:6080/vnc.html?autoconnect=true&resize=scale.

Edit scripts on disk. Studio changes do not synchronize back into source.
Original generated mesh templates are versionable in `assets/BattleAssets.rbxm`
and are embedded in `ReplicatedStorage.BattleAssets` by the full-place build.
Live Rojo synchronization intentionally preserves that native asset folder: the
Studio plugin cannot assign mesh geometry when inserting fresh MeshParts. Build the full
place with `python3 games/epic-boss-battle/dev/build.py`; this also serializes the
modern chat setting that cannot be assigned by ordinary plugins at runtime.
The world is rebuilt from the shared `World` module on each play session.
The saved Edit scene shows a complete example foundry and boss; a fresh player
starts with a fusion-core spawner and zero credits. Ordinary Studio
Play sessions deliberately reset. Use the private Roblox experience to play with
a persistent personal profile.

| Source | Responsibility |
| --- | --- |
| `src/shared/Config.luau` | Economy, machines, unit recipes, upgrades, boss scaling |
| `src/shared/World.luau`, `IndustrialDetail.luau`, `Wasteland.luau` | Factories, battlefield, infrastructure, canyon environment |
| `src/shared/Models.luau`, `MachineryDetail.luau` | Machines, soldiers, bosses, animated workpieces |
| `src/server/Game.luau` | Authoritative purchases, production, combat, rewards, lifecycle |
| `src/server/Production.luau` | Material conservation and production state |
| `src/server/ProfileStore.luau` | Atomic profile persistence and session ownership |
| `src/client/` | HUD, briefing, factory dashboard, visual animation, sound |

## Verification

Run one Studio RPC client at a time:

```sh
python3 games/epic-boss-battle/dev/rpc.py start_stop_play '{"is_start":true}'
python3 games/epic-boss-battle/dev/rpc.py lua Server games/epic-boss-battle/dev/fire-support-tests.luau
python3 games/epic-boss-battle/dev/rpc.py lua Server games/epic-boss-battle/dev/fusion-tests.luau
python3 games/epic-boss-battle/dev/rpc.py lua Server games/epic-boss-battle/dev/profile-tests.luau
python3 games/epic-boss-battle/dev/rpc.py start_stop_play '{"is_start":false}'
```

`dev/rpc.py` selects only the Epic Boss Battle Studio. Studio-only integration
fixtures are isolated behind a `BindableFunction`; clients cannot invoke it.
Multiplayer fixtures activate only for the explicit `FoundryCooperation` or
`FoundryLoad` test arguments. Cloud lifecycle QA additionally requires Studio
and an explicit temporary workspace attribute; it never affects live profiles. The existing Wine harness sometimes hangs when launching extra clients;
a saved-place container restart cleared this in the first multiplayer run.

The earlier JSON playtest manifests describe the v0.4 economy and are retained
as historical fixtures. Use the current Luau integration tests for the revised rules.

The current evidence index is [`docs/validation.json`](docs/validation.json).
The current revision's evidence is under `artifacts/epic-boss-battle-v0101/`,
including core conservation, non-overlapping belt geometry, persistent hints,
profile leases, real cloud saves, navigation and source/build verification.
Historical v0.5 multiplayer and compact-screen evidence remains under
`artifacts/epic-boss-battle-v05/`. Physical mobile performance remains unverified.

The private experience currently permits 12 Roblox server slots, while the game
allocates four foundries and rejects additional joins. Set the experience capacity
to four in Creator Hub before inviting a larger test audience. Public release,
monetization, and offline earnings are not part of this build.

Original artwork and model prompts are recorded in `docs/asset-prompts.json` and
the `docs/model-generation-*.json` files. The briefing art was generated using the
built-in imagegen tool and is stored at `assets/briefing-foundry-v1.png`.
`docs/audio-sources.json` credits the Creator Store and bundled sound assets.

Gameplay captures (not concept art) include the central war-engine battle,
conveyor and fusion production, and the phone HUD in that evidence directory.

Prism Palace remains a separate paused project. Its checkpoint and resume notes
are in `games/prism-palace/PAUSED.md`.

## Checkpoints

The v0.10.3 revision is saved at
`artifacts/checkpoints/epic-boss-battle-v0.10.3-boss-scaling.tar.gz`, with a SHA-256
sidecar. The pre-revision build is preserved separately.

The original five-hour development checkpoint is saved at
`artifacts/checkpoints/epic-boss-battle-v0.4.0-2026-10-08.tar.gz` in the harness
root, with a SHA-256 sidecar. It contains the saved native place, source, original
artwork, generated mesh bundle, test manifests, and development notes.
