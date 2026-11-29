# Live validation

Test host: the validated Linux/NVIDIA Roblox Harness deployment. Studio
0.748.0.7481526, Rojo 7.7.1. All gameplay checks use Studio MCP.

- `tests/smoke.json`: real Deploy click, wave spawn, held mouse fire, server
  ammo use, R reload and screenshot capture.
- `tests/combat.json`: real client headshot, authoritative body/head damage,
  cover occlusion, invalid vectors, fire rate, UI reload, contact damage,
  proximity-prompt medkit use, team wipe, respawn and next-round recovery.
- `tests/five-waves.json`: client movement and RemoteEvent firing clear all
  50 naturally spawned enemies across five waves, including brutes. No health
  overrides, forced kills, wave skips or server shooting shortcuts are used.
- `tests/multiplayer.json`: two separate clients deploy and fire independently
  against one server's initial wave.

The combat fixture uses a Studio-only server BindableFunction so its internal
ModuleScript references share the actual running game's module cache. Direct
MCP command-context `require()` uses a separate cache and cannot reliably
mutate the running module's private state.

Evidence is saved under `artifacts/deadlight/` at the harness root. Studio's
console reports an unrelated built-in avatar asset warning for the signed-in
avatar; the game supplies no external avatar asset IDs.

Desktop mouse and keyboard are the primary tested controls. Touch/controller
bindings are included but have not been verified on physical devices.

All four gameplay suites passed. After publication, a fresh container opened
the cloud experience with Rojo disabled: all eight scripts matched the tested
source byte-for-byte, and the complete input smoke suite passed again. Roblox
confirmed public availability for ages 16+; Computer is the enabled device.

The environment is left in home mode with the published experience open in
Edit. Use the project-selection command in the README to resume local Rojo work.
