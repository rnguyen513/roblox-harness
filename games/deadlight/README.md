# Deadlight: Last Outpost

[Play on Roblox](https://www.roblox.com/games/104566882448971/Deadlight-Last-Outpost)

Published for computer players ages 16+ under Roblox's current release flow.

A small solo/co-op zombie shooter built with the Roblox Harness. Hold an
outpost through five waves of block-built zombies. Walkers take two body shots
or one headshot; armored brutes arrive from wave three. Ammo is unlimited in
reserve, but the rifle holds 24 shots and takes 1.5 seconds to reload.

## Play

- Move: WASD; aim with the mouse; hold left click to fire.
- Reload: R or the Reload button.
- Heal: approach a glowing medkit and press E (40 health).
- Survive all five waves to win. A team wipe ends the round; players respawn
  and the next round starts automatically.
- Touch devices have Fire and Reload buttons; controller uses R2 and X.
  Aim assist chooses an on-screen enemy for touch/controller shooting.

Kills and highest wave are per-session; this demo has no saved progression,
paid items, external asset downloads, or PvP damage.

## Develop

From the harness root:

```sh
python3 scripts/project.py rojo games/deadlight/default.project.json
./scripts/container-up.sh
```

Connect Rojo to `localhost:34872` and accept sync. The server constructs the
arena if it is absent; baking `ReplicatedStorage.Shared.World.build()` in Edit
mode also makes it visible before Play. Workspace preserves authored scenery.

```sh
docker compose exec -T studio python scripts/playtest.py /project/tests/smoke.json --output artifacts/deadlight/smoke
docker compose exec -T studio python scripts/playtest.py /project/tests/combat.json --output artifacts/deadlight/combat
docker compose exec -T studio python scripts/playtest.py /project/tests/five-waves.json --timeout 180 --output artifacts/deadlight/five-waves
docker compose exec -T studio python scripts/playtest.py /project/tests/multiplayer.json --timeout 180 --output artifacts/deadlight/multiplayer
```

The server validates target vectors, weapon equip state, life state, ammo,
reload state and fire cadence. Hits are server raycasts, including world cover.
Combat effects are cosmetic client objects. Integration fixtures are accessible
only as server BindableFunctions in Studio; published servers never create them.

All scenery, zombies, UI and weapon geometry are authored in source. Shot audio
uses a Roblox built-in runtime sound. No marketplace model scripts are used.
