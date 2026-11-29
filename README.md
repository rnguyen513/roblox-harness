# Roblox Harness

A closed-loop development environment for agents building Roblox experiences:
edit source → sync with Rojo → run Studio → interact through MCP → inspect
client/server state and screenshots → revise and repeat.

The harness runs Windows Roblox Studio under Wine in a Linux container, with a
browser desktop, persistent login, Rojo, and Python automation. Bring any Rojo
project, a local `.rbxl`/`.rbxlx` place, or open Studio home for cloud experiences.
Project selection does not require rebuilding the image.

**Supported deployment:** x86-64 Linux with an NVIDIA GPU, Docker Engine,
Docker Compose **2.30+**, NVIDIA Container Toolkit, and Python **3.10+** on the
host. Docker must be accessible to your regular user. The image uses Python
3.12. Linux/Wine is a community compatibility setup; Roblox officially supports
Studio on Windows and macOS. Other GPUs, ARM, Docker Desktop and WSL have not
been validated by this framework.

## Example: Deadlight — Last Outpost

[Play the published demo on Roblox](https://www.roblox.com/games/104566882448971/Deadlight-Last-Outpost)
(computer, ages 16+).

Deadlight is a simple solo/co-op zombie shooter built and tested with this
framework: five escalating waves, rifle fire and headshots, reloads, medkits,
and automatic retries. The agent authored the Luau and arena, tested gameplay
through Studio MCP, and published the experience through Studio.

The live checks covered a complete five-wave victory with 50 zombies,
two-player co-op, server-side damage and fire-rate validation, healing, death
and respawn. After publication, the cloud copy's scripts matched the tested
source and its input smoke test passed with Rojo disabled.

### Deploy into the outpost

![Deadlight briefing screen with the Deploy button and the outpost arena](docs/images/deadlight-briefing.jpg)

### Survive the zombie waves

![Live Deadlight gameplay showing approaching zombies, health, ammo and wave status](docs/images/deadlight-combat.jpg)

### Hold the line through wave five

![Deadlight victory screen after clearing all five waves and 50 zombies](docs/images/deadlight-victory.jpg)

These are screenshots captured from actual Studio playtests.
[Browse the demo source and tests](https://github.com/rnguyen513/roblox-harness/tree/main/games/deadlight).
The demo is included in the Git repository; framework source releases omit
`games/` so users can bring their own projects.

## Quick start

Clone this repository or extract the source release, then enter its directory.
No host Wine, Rojo or Python dependencies are needed to start the container.
Allow several GB of disk space and network access for the first build.

```sh
python3 -m roblox_harness doctor
./scripts/container-up.sh
```

The launcher checks prerequisites, creates private persistent storage, builds
the pinned runtime, maps your UID/GID, and waits for service health. A first
build downloads Studio, WebView2 for sign-in, and the other runtime components from their upstreams.

Open <http://127.0.0.1:6080/vnc.html?autoconnect=true&resize=scale>.
On a **fresh installation**, sign in and enable MCP, then connect the project:

1. Sign in to Roblox Studio using its normal sign-in flow.
2. Open the bundled `StudioSmokeTest` place if Studio did not open it after login.
   It is at `Z:\state\build\StudioSmokeTest.rbxlx`.
3. Enable **Studio as MCP server** in Studio's Assistant/MCP settings. You can
   open these settings from the **MCP off** indicator at the bottom right.
4. In the Rojo plugin, connect to `localhost:34872` and accept the initial sync.

Login and the MCP setting persist. **Reconnect Rojo and accept its sync after
each Studio restart or project switch.** The pinned Rojo plugin does not
automatically reconnect these local places. A healthy desktop and a running
Rojo server do not mean the Studio plugin is connected.

If Studio shows **Launch Failed** or its embedded login window does not work,
choose **Login via Browser**. Firefox opens **inside the noVNC desktop**. Finish
Roblox sign-in there, then allow Firefox to open the `roblox-studio-auth` link
with **Roblox Studio Authentication** to return to the waiting Studio session.
Use Alt+Tab inside noVNC if Firefox appears behind Studio, and complete Firefox's
first-run dialog if shown.
Your computer's browser displaying noVNC is only the remote desktop viewer;
opening Roblox there does not deliver the callback to the container.

The image includes Firefox and registers both the default web browser and the
Studio authentication callback. If you built an earlier image where clicking
the browser button did nothing, save any Studio work and rebuild with
`./scripts/container-up.sh`. You do not need to delete `.container-state/`.

Then run the live verification:

```sh
docker compose exec -T studio python scripts/studio_rpc.py
docker compose exec -T studio python scripts/smoke_test.py
```

The smoke test checks client/server play, character movement, the goal trigger,
UI feedback, screenshots, a source edit synchronized through Rojo, and a second
playtest. It restores the source revision afterward. Evidence is written to
`artifacts/`. A healthy container alone does **not** establish that login,
MCP, Rojo synchronization or a game's assertions work.

For a remote host, forward the desktop port using your own SSH destination:

```sh
ssh -N -L 6080:127.0.0.1:6080 user@host
```

The desktop is unauthenticated and bound to host loopback. Keep it there or use
an authenticated tunnel. Do not expose port 6080 publicly.

## Choose a project

Run selection commands from the harness directory. They validate inputs and
save the choice atomically in Git-ignored `.env`, preserving unrelated settings.
Save open Studio edits before switching, then run `./scripts/container-up.sh`.

```sh
# A Rojo project anywhere on the host.
python3 scripts/project.py rojo /path/to/game/default.project.json

# Mount the common root when the project references sibling directories.
python3 scripts/project.py rojo /path/to/game/config/dev.project.json --root /path/to/game

# A Studio-authored place, without Rojo.
python3 scripts/project.py place '/path/to/My Game.rbxl'

# Existing world with scripts synchronized through Rojo.
python3 scripts/project.py rojo /path/to/game/default.project.json --place /path/to/game/World.rbxl

# Cloud experiences or new places through Studio home.
python3 scripts/project.py home

# Return to the bundled demo.
python3 scripts/project.py rojo default.project.json
```

The selected directory is mounted at `/project` (`Z:\project` in Studio).
Both project and place must be inside the mounted root. Paths containing spaces
and dollar signs work; single quotes, backslashes and newlines are rejected.
Keep all Rojo source references inside the mounted root.

Generated places in `/state/build` are disposable and rebuilt at startup.
Use **Save to File As** into `Z:\project` to preserve Studio-only world edits,
then select that saved place. Edit Rojo-managed scripts on disk; Studio edits
are not exported back to source. The remote-counter example includes a
`scripts-only.project.json` for preserving an existing Studio-authored world.

## Agent and test interfaces

The portable stdio MCP bridge is `scripts/container-mcp.sh`. It resolves its own
checkout and uses the Compose service, so no machine-specific path or fixed
container name is required. Configure any MCP client to invoke its **absolute
path**. The included `.codex/config.toml` uses a relative launcher: start Codex
from the repository root. No agent subscription or API key is bundled or required
by the harness itself.

```sh
# Discover current tools and their schemas.
docker compose exec -T studio python scripts/studio_rpc.py

# List open Studio sessions.
docker compose exec -T studio python scripts/studio_rpc.py list_roblox_studios '{}'

# Run a game's declarative test manifest.
docker compose exec -T studio python scripts/playtest.py /project/playtest.json --output artifacts/my-game

# Capture the desktop even before MCP is enabled.
docker compose exec -T studio python scripts/screenshot.py artifacts/desktop.png
```

See [the manifest guide](docs/playtests.md) for assertions, input actions,
multiplayer tests, timeouts and reports. The runner validates manifests before
contacting Studio, rejects ambiguous sessions, returns nonzero on failure, and
attempts to stop play even after a failed assertion. MCP must remain responsive
for cleanup to succeed.

For the remote-counter example:

```sh
python3 scripts/project.py rojo examples/remote-counter/game.project.json
./scripts/container-up.sh
# Connect Rojo in Studio, then:
docker compose exec -T studio python scripts/playtest.py /project/playtest.json --output artifacts/counter
docker compose exec -T studio python scripts/playtest.py /project/multiplayer.json --timeout 180 --output artifacts/multiplayer
```

The Python CLI exposes the same modules. The complete locked dependency set and
test suite require **Python 3.12** (including the pinned NumPy build). Install
them in an isolated environment; Python 3.10+ remains sufficient for the
dependency-free project selector and host diagnostics:

```sh
python3.12 -m venv .venv
. .venv/bin/activate
python -m pip install -r scripts/requirements.lock
python -m pip install --no-deps .
roblox-harness --version
roblox-harness doctor
roblox-harness rpc list_roblox_studios '{}'
```

Use `roblox-harness project`, `rpc`, `playtest`, or `smoke` for their corresponding
script interfaces. Run from a harness checkout, or set `ROBLOX_HARNESS_ROOT` to
its absolute path. The Python wheel contains the CLI/library; the **source
bundle** includes Compose, container scripts and examples needed for deployment.

## Lifecycle and configuration

```sh
docker compose ps
docker compose logs --tail 50
docker compose stop             # preserves state
docker compose start --wait
docker compose down             # removes container/network; preserves state
```

Copy `.env.example` to `.env` before your first selection if you want to set a
different desktop port or other defaults. `ROBLOX_DESKTOP_PORT=6081
./scripts/container-up.sh` changes the port for that invocation. The launcher
uses your UID/GID by default; `ROBLOX_UID` and `ROBLOX_GID` override them. Run the
launcher again after changing build settings. Persistent directories must be
writable by the selected user. Save Studio work before stopping or rebuilding.

| Location | Purpose |
| --- | --- |
| `/opt/roblox` in image | Pinned runtime and Python dependencies |
| Repository → `/workspace` | Harness, demo source, reports |
| Selected directory → `/project` | Your game source and saved places |
| `.env` | Project selection and local settings |
| `.container-state/` → `/state` | Private Wine prefix, login, settings, logs |
| `.container-state/firefox/` | Private browser profile used for browser sign-in |
| `/state/build` | Disposable generated places |
| `artifacts/` | Test reports, MCP schemas, screenshots |

State is private and excluded from Git, image builds and release archives.
Back it up privately if needed; never distribute an authenticated Wine prefix.
The container has no Docker socket, privileged mode or host display mount.

## Development and releases

```sh
# After installing scripts/requirements.lock in a virtual environment:
./scripts/check.sh
python scripts/package.py
# Produces dist/roblox-harness-0.1.0.tar.gz and its SHA-256 file.
```

The release uses an explicit allowlist, normalized archive metadata, executable
shell scripts and per-file SHA-256 checksums. It includes the framework and small
examples, excluding `games/`, local settings, credentials, builds and artifacts.
Two builds from unchanged inputs produce identical bytes. GitHub Actions runs
tests and checks the extracted source release; its manual workflow also builds
the image. No publishing is performed automatically.

See [architecture and maintenance](docs/development.md) and
[validation evidence](docs/validation.md). Live GUI and authenticated tests are
separate from simulated MCP regression tests; release verification must include
both. Legacy host-only launchers remain in the repository for existing users
but are excluded from the supported release.

The Dockerfile pins the base-image digest, Studio deployment, Wine, Rojo, WebView2,
Firefox ESR and noVNC. Downloads of Wine, Rojo, noVNC, Firefox and WebView2 are SHA-256 verified; Studio packages
use the checksums in Roblox's deployment manifest. Python versions are locked.
Ubuntu security packages remain supplied by Ubuntu's live repositories, so the
image build is **not byte-for-byte reproducible**. Upstream availability and
Studio/Wine compatibility must be checked for each release.

## Troubleshooting

- **Docker permission denied:** configure regular-user access to Docker, then
  rerun `doctor`. Do not run setup as root.
- **GPU startup failure:** verify `nvidia-smi` and NVIDIA Container Toolkit's
  Docker configuration. `doctor` checks the host GPU; startup tests container
  GPU injection.
- **Permission errors under `/state` or `/workspace`:** verify host directory
  ownership and the UID/GID used to build the image.
- **MCP discovers no Studio:** finish sign-in, open a place, enable Studio MCP,
  and retry. Read `artifacts/*/mcp-stderr.log` and `/state/logs/studio.log`.
- **Login via Browser does nothing:** rebuild the image to install its browser
  and callback handler. `docker compose exec -T studio xdg-mime query default
  x-scheme-handler/roblox-studio-auth` should print `roblox-studio-auth.desktop`.
  The login browser must open in the noVNC desktop. Prefer **Quick Sign-in** in
  Studio when the embedded login screen is working.
- **Rojo checks time out:** connect the plugin and review its sync confirmation.
  Make sure you selected the correct project and mounted all referenced files.
- **Blank or hung child Studio:** save the main place and restart the container
  before retrying multiplayer. Health checks cannot detect every GUI hang.
- **Download 404 or checksum failure:** check the pinned upstream release and
  update its version/checksum deliberately; never bypass verification.

## License and upstream documentation

Framework code is [MIT licensed](LICENSE). See [third-party notices](THIRD_PARTY.md)
for the runtime components and source-only distribution boundary.

- [Roblox Studio MCP](https://create.roblox.com/docs/studio/mcp)
- [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService)
- [Rojo](https://rojo.space/docs/v7/)
- [VinegarHQ Kombucha](https://github.com/vinegarhq/kombucha)
