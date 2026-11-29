# Validation record

Validation performed November 28–29, 2026 on x86-64 Ubuntu 22.04 with NVIDIA
GeForce RTX 3070 GPUs, driver 580.178.04, Docker 29.6.2 and Compose 5.3.1.
Fresh-prefix setup used no previous Wine installation or Studio login. The
user subsequently completed sign-in, enabling the authenticated tests below.

| Check | Result |
| --- | --- |
| Pinned dependencies installed in an empty Python 3.12 environment | Passed; `pip check` clean |
| Framework regression suite | 26 tests passed, including callback validation, local-place discovery and failure cleanup |
| Python compilation, shell syntax, Compose configuration | Passed |
| Deterministic source archive and internal SHA-256 manifest | Passed |
| Tests from extracted release in a path containing spaces | Passed |
| Python package installed in a separate virtual environment | Passed |
| Docker image built from repository and extracted source distribution | Passed |
| Demo and remote-counter Rojo builds from extracted distribution | Passed |
| Empty-prefix Wine and WebView2 installation | Passed |
| Browser desktop and Rojo HTTP endpoints | HTTP 200 |
| Extracted release first-time setup on a separate loopback port | Passed |
| Browser launch and authentication callback dispatch | Passed; user confirmed successful sign-in |
| Authenticated MCP tool discovery | 39 tools exposed |
| Demo smoke, character navigation, server goal trigger, client UI and screenshots | Passed |
| Live Rojo source edit and second playtest | Passed; source restored afterward |
| Intentional false assertion, unknown tool, RPC timeout, malformed manifest | All returned nonzero and wrote failed reports |
| Recovery after each intentional failure | Subsequent playtest passed without restarting Studio |
| Container restart and recreation | Login and MCP setting retained; smoke passed after reconnecting Rojo |
| External project with spaces and a literal `$` in its path | Passed, including nested project file and sibling source directories |
| External game's real mouse input, server handling and client replication | Passed |
| External live edit | Increment changed from 3 to 5; server and UI verified; source restored |
| Two-player multiplayer test | Passed with both clients and server assertions |
| Binary-place mode without Rojo | Passed |
| Studio save, container restart and reopen | World marker and new server script retained; saved script executed |
| Scripts-only Rojo over an existing binary place | Live edit to increment 7 passed; world and extra script preserved; source restored |
| Original binary place during scripts-only startup | SHA-256 unchanged |
| Signed-in Studio home mode | Visually verified |

The pinned runtime is Studio **0.748.0.7481526** (deployment
`version-8d7a1009c17e4ff8`), Kombucha **stable+20261018103513** (Wine 11.20),
Rojo **7.7.1**, noVNC **1.7.0**, WebView2 **144.0.3719.92**, Firefox ESR
**153.8.0esr**, Python **3.12.3** and MCP SDK **2.3.0**.

## Findings fixed during validation

Fresh-install tests exposed a removed Wine download, an obsolete Studio pin
that triggered forced updates, and a missing WebView2 runtime. Browser login
also needed Firefox and a `roblox-studio-auth` desktop handler targeting the
same Wine prefix. The corrected browser flow has now been used successfully.

Authenticated testing found that local places can have an MCP `name` of null.
Discovery now accepts these sessions and matches their filenames when a test
specifies `studio_name`. Smoke cleanup now attempts to stop play even if the
start request times out. Regression tests cover both cases.

**Rojo reconnection is manual for local places.** After restarting Studio or
switching projects, connect its plugin to `localhost:34872` and accept the
initial sync. A disconnected smoke run correctly failed its live-edit check,
restored the source, and passed after reconnection. The README and launcher
now call out this requirement. Login and MCP enablement persist separately.

## Evidence and scope

Local evidence is excluded from distributions:

- `artifacts/release-validation/summary.json`: aggregate acceptance results.
- `artifacts/release-validation/*/result.json`: live manifest reports, with
  console output and screenshots alongside them.
- `artifacts/release-validation/demo-*.json`: repeated smoke results, including
  the deliberately observed disconnected-Rojo failure.
- `artifacts/release-validation/negative-matrix.json`: expected failure exits.
- `artifacts/release-validation/framework-checks.log` and
  `artifacts/release-validation/extracted-checks.log`: final regression checks.
- `artifacts/fresh-setup-final.log`, `artifacts/extracted-image-build.log` and
  `artifacts/extracted-fresh-setup.log`: clean setup and image-build evidence.
- `artifacts/browser-auth-checks.log`: desktop associations and callback probe.

The authenticated local closed-loop release gate passed on this host. Tests
used disposable local places; cloud publishing, private assets, DataStores,
production services and other hardware platforms were not exercised. Roblox
services, upstream downloads and Linux/Wine compatibility remain external
inputs. Rerun the release gate when updating the pinned runtime.

The original demo selection is restored. Signed-in state stays private in
`.container-state/`; neither it nor browser profiles, credentials, test evidence
or user projects are included in the source release or Python wheel.
