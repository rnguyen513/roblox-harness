# Containerized Roblox development

Studio, Wine, Rojo, the virtual desktop, browser access, and the Python MCP
client run in the `roblox-studio-dev` Docker container. This is Windows Studio
under Wine on Linux, using the host NVIDIA GPU. Roblox's official Studio
platforms remain Windows and macOS.

The harness accepts any Rojo project or local `.rbxl`/`.rbxlx` place, and can
open Studio home for cloud experiences. Project selection does not require
changing or rebuilding the image. The default example has a blue spawn and an orange goal pad. Reaching the goal changes
the pad color and displays “Goal reached!”. Source files stay in this repository
and synchronize into Studio through Rojo.

## Verified on this machine

- Studio reports **0.741.19.7411056**, deployment `version-76e1a02649ad4f35`.
  This matched Roblox's public WindowsStudio64 endpoint on October 4, 2026
  (America/New_York).
- Studio uses **NVIDIA GeForce RTX 4080 Laptop GPU**, Vulkan 1.4.
- MCP exposes 28 tools. Inspection, starting/stopping playtests, character
  navigation, server/client state reads, and viewport capture work.
- Revisions `smoke-v1` through `smoke-v3` passed actual goal-trigger and client-UI checks.
  A local configuration edit synchronized through Rojo and the new revision
  ran successfully in a second playtest.
- Your signed-in Wine prefix and Studio's MCP setting migrated into persistent
  container storage. No credentials are included in the image build context.
- Restarting preserves the login and MCP setting. Temporary display sockets
  live in a fresh `/tmp` mount, preventing stale X11 locks on restart.
- A separate remote-counter game built and ran from an external project path
  containing spaces. Its live source edit, real UI click, RemoteEvent handler,
  and client replication checks passed.
- A binary `.rbxl` ran with Rojo disabled. MCP script edits and a Studio-only
  object survived Save, container restart, and another successful playtest.
- A scripts-only Rojo project synchronized into an existing binary place
  while preserving its Studio-authored world.
- Two real local clients joined a Studio server and independently sent remote
  events, verified through `StudioTestService` and game-specific assertions.
  This passed again after another single-player test in the same session.
- A separate container with an empty Wine prefix reached the sign-in screen
  using only the image and mounted workspace.
- Signed-in home mode rendered the experience browser, created a new local
  baseplate, saved it to the mounted project directory, and passed a playtest.
- An intentionally failing assertion returned a nonzero exit code and left
  Studio in Edit mode; project-selection tests also passed.

Evidence: `artifacts/smoke-result.json`, `artifacts/smoke-events.json`, viewport
images in `artifacts/smoke-*`, and `artifacts/container-smoke.log`.
General-project evidence is in `artifacts/external-live-edit/result.json` and
`artifacts/place-reopened/result.json`, with screenshots and console output
alongside each report.
Multiplayer evidence is in `artifacts/combined-multiplayer/result.json` and
its `console.json` (the returned result includes two players and both counts).
The overall evidence index is `artifacts/harness-verification.json`.

## Start, inspect, stop

Host prerequisites: x86-64 Linux, Docker Engine + Compose with GPU support,
and NVIDIA Container Toolkit. The image runs as UID/GID 1000, matching this
workspace owner.

```sh
./scripts/container-up.sh       # prepare directories, build image, start
docker compose ps             # health/status
docker compose logs --tail 30
docker compose stop           # preserve persistent data
docker compose start
docker compose down           # remove container/network; data remains
```

Open <http://127.0.0.1:6080/vnc.html?autoconnect=true&resize=scale>.
From another computer, forward the port first:

```sh
ssh -N -L 6080:127.0.0.1:6080 ryan@lovelace
```

Use your usual SSH address if `lovelace` does not resolve. The desktop is
published only on host loopback. For a different host port:

```sh
ROBLOX_DESKTOP_PORT=6081 ./scripts/container-up.sh
```

Source and artifacts are mounted at `/workspace`. On a fresh installation,
sign in using Studio's QR code or Quick Sign-In. Connect Rojo to
`localhost:34872` in its Studio plugin; accept the initial sync for this project.
The selected game directory is mounted separately at `/project` (Windows
`Z:\project`). Generated Rojo places are in `Z:\state\build`.

Save Studio-only edits before stopping the container. Rojo-managed scripts
should be edited in `src/`; changes made only in Studio are not exported back
into those source files by this setup.

## Select your game

Run these commands from this harness repository. The selector validates paths
and saves the choice in the Git-ignored `.env`; plain `docker compose` commands
then use that selection. Save open Studio edits before switching projects.

```sh
# Any existing Rojo project, including one outside this repository.
python3 scripts/project.py rojo /path/to/game/default.project.json
./scripts/container-up.sh

# If the JSON references files outside its own directory, mount their common root.
python3 scripts/project.py rojo /path/to/game/config/dev.project.json --root /path/to/game
./scripts/container-up.sh

# Existing local place, with no Rojo server and no generated rebuild.
python3 scripts/project.py place '/path/to/My Game.rbxl'
./scripts/container-up.sh

# Existing place plus a Rojo project (both must be inside the mounted root).
python3 scripts/project.py rojo /path/to/game/default.project.json --place /path/to/game/World.rbxl
./scripts/container-up.sh

# Studio home: choose a cloud experience you can edit, or create a new place.
python3 scripts/project.py home
./scripts/container-up.sh

# Return to the bundled demo.
python3 scripts/project.py rojo default.project.json
./scripts/container-up.sh
```

In Rojo mode, connect its plugin to `localhost:34872` and review/accept the
initial sync. Existing-place mode preserves Studio-managed content: edit
through Studio or MCP and use **Save to File** to save it to `Z:\project`.
Use Studio's normal publishing workflow for cloud experiences. Account access,
private assets, and experience-specific service settings still apply.

Generated places in `/state/build` are rebuilt from source on startup. Use
**Save to File As** into `Z:\project` to keep Studio-only world edits, then
select that place (optionally alongside a Rojo project for scripts).
`examples/remote-counter/scripts-only.project.json` demonstrates this setup:
it maps scripts and leaves the existing Workspace content under Studio control.

## Build and automate

```sh
docker compose exec -T studio rojo build /project/default.project.json --output /workspace/build/Game.rbxl
docker compose exec -T studio python scripts/studio_rpc.py
docker compose exec -T studio python scripts/studio_rpc.py list_roblox_studios '{}'
docker compose exec -T studio python scripts/smoke_test.py
```

The smoke test increments the source `Revision`, verifies live Rojo sync, and
runs both revisions. This particular test is for the bundled demo; select it
first and connect Rojo.
Tests finish in Edit mode. Actual MCP schemas are saved in
`artifacts/mcp-tools.json`; most tools require the discovered `studio_id`.

For any game, put its assertions and interactions in a JSON manifest and run:

```sh
docker compose exec -T studio python scripts/playtest.py /project/playtest.json --output artifacts/my-game
```

See `examples/remote-counter/playtest.json`: it loads a shared module, starts
play, clicks an actual UI button, checks the server's RemoteEvent result,
and checks replication back to the client. The runner has no demo-specific
instance names. It discovers the open place, executes the manifest, saves
console output and a viewport image, and stops play even if an assertion fails.
Its exit status is nonzero on failure; `result.json` identifies the failed step.

A Lua step uses `lua`, `model` (`Edit`, `Client`, or `Server`), and an optional
`timeout` in seconds. It passes only when the Luau returns `true`. Retried
checks should be read-only. A tool step uses `tool` and `arguments` matching
the discovered MCP schema, with `studio_id` supplied by the runner. Include
`start_stop_play` in the manifest to enter play mode. Set `studio_name` in the
manifest or pass `--studio-id` if multiple places are open.

For multiplayer, `examples/remote-counter/multiplayer.json` invokes
`StudioTestService:ExecuteMultiplayerTestAsync`; the example's server and client
test scripts activate only for the matching test argument. The server returns
the result using `EndTest`. Run it with a larger per-tool timeout:

```sh
docker compose exec -T studio python scripts/playtest.py /project/multiplayer.json --timeout 180 --output artifacts/multiplayer
```

Studio also provides its regular **Server & Clients** test mode in the GUI.
This Wine setup exhibited an authentication-mutex hang in a child Studio
process during an early multiplayer attempt. A fresh container/Wine session
cleared it; subsequent scripted testing passed. If a child remains blank,
save the main place and restart the container before retrying. A healthy
desktop check confirms processes/services, not that every Studio window is
responsive. Real-device, production services, private assets, and cloud
publishing should be validated for each game under its normal Roblox access.

Enable Studio MCP through Assistant → … → Settings → MCP Servers →
**Enable Studio as MCP server**. This is already enabled in the migrated prefix.
`.codex/config.toml` uses `scripts/container-mcp.sh`, forwarding stdio into the
running container with `docker exec -i`. New Codex sessions in this trusted
repository can load it. The Python client works without restarting Codex.

For a desktop screenshot independent of MCP:

```sh
docker compose exec -T studio python scripts/screenshot.py artifacts/desktop.png
```

## Storage and isolation

| Location | Purpose |
| --- | --- |
| Image `/opt/roblox` | Pinned Studio, Wine, Rojo, noVNC, Python tools |
| Repository → `/workspace` | Source, scripts, builds, screenshots |
| Selected directory → `/project` | Any game's source and existing place files |
| `.env` | Persistent project/mode selection |
| `.container-state/` → `/state` | Signed-in Wine prefix, Studio settings, logs |
| `/state/build` | Disposable generated Rojo place files |
| `127.0.0.1:6080` | Browser desktop |
| Container loopback `34872` | Rojo server |
| Container loopback `5901` | VNC backend |

The container runs as a regular user with NVIDIA GPU access. It does not use
privileged mode, the host display, host networking, or the Docker socket.
State and artifacts are ignored by Git and excluded from Docker's build
context. Keep `.container-state/` private: it contains your Studio login.

The original host installation in `.tools/` and `.runtime/` is retained as a
stopped fallback. Docker does not depend on it. `scripts/start.sh` launches the
older host harness; use `scripts/container-up.sh` for normal development.
Those legacy host scripts still target the bundled demo. The container is the
general-purpose development environment.

## Versions and updates

`Dockerfile` pins Studio 0.741.19.7411056, Rojo 7.7.1, noVNC 1.7.0, and
VinegarHQ Kombucha `stable+20261003141031` (Wine 11.19), plus an Ubuntu 24.04
image digest and Python dependency versions.

Check the latest public Studio build:

```sh
curl -fsSL https://clientsettingscdn.roblox.com/v2/client-version/WindowsStudio64
```

To upgrade, update `STUDIO_VERSION` and `STUDIO_BUILD` in `Dockerfile` to the
returned `version` and `clientVersionUpload`, then run
`./scripts/container-up.sh`. The login prefix persists through image rebuilds.
Run the smoke test after upgrades: Wine compatibility can change with Studio
releases. Updates are deliberate; this image does not self-update.

`XDG_SESSION_TYPE=x11` is required: this Kombucha build's X11 patch assumes that
variable exists. Without it, the driver crashes during initialization and
Studio cannot create its main window. The image sets it explicitly.

## References

- [Roblox public Windows Studio version](https://clientsettingscdn.roblox.com/v2/client-version/WindowsStudio64)
- [Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp)
- [Roblox StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService)
- [VinegarHQ Kombucha](https://github.com/vinegarhq/kombucha)
- [Rojo](https://rojo.space/docs/v7/getting-started/installation/)
- [Codex MCP configuration](https://learn.chatgpt.com/docs/extend/mcp?surface=cli)
