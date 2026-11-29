# Architecture and maintenance

| Module | Responsibility |
| --- | --- |
| `roblox_harness.paths` | Workspace resolution for checkout and installed CLI |
| `roblox_harness.project` | Selection validation and atomic `.env` updates |
| `roblox_harness.doctor` | Read-only platform, Docker, GPU and ownership checks |
| `roblox_harness.mcp_client` | Transport selection and tool readiness checks |
| `roblox_harness.manifest` | Preflight validation independent of Studio |
| `roblox_harness.playtest` | MCP session selection, execution, evidence, cleanup |
| `roblox_harness.studio_rpc` | Schema discovery and individual RPC calls |
| `roblox_harness.smoke_test` | Bundled demo integration and live-sync test |
| `container/` | Runtime process supervision, health and Wine MCP bridge |
| `scripts/` | Compatibility entry points, setup, installer and packaging |

Framework imports do not start Studio or mutate project selection. The CLI
loads automation modules only when requested, so `doctor` and `project` need
only the Python standard library. The full runtime dependency lock is installed
inside the image. The existing script entry points remain usable by agents.

## Verification layers

1. Install `scripts/requirements.lock` in an empty Python 3.12 environment.
2. Run `scripts/check.sh`: unit/integration regression tests with a simulated
   MCP transport, Python compilation, shell syntax and Compose validation.
3. Run `scripts/package.py`, extract to a new directory, rerun checks there,
   and install its Python package. Verify the adjacent SHA-256 checksum.
4. Build Docker from the extracted release and run setup with empty state.
   Inspect the browser desktop and capture the sign-in screen.
5. Sign in, enable MCP and connect Rojo; run the smoke and remote-counter
   manifests, including multiplayer, live source edits and real UI interaction.
6. Exercise failed assertions, unknown tools, RPC timeouts and malformed manifests.
   Each must return nonzero with a failed report; follow each with a passing test.
7. Restart, verify persisted login/MCP settings, reconnect Rojo and rerun smoke.
8. Test an external project with spaces in its path, a nested project file and
   explicit common root. Save a local binary place, restart and verify its
   contents. Verify scripts-only sync preserves Studio-authored world objects.
9. Restore the original project and source files; regenerate release artifacts
   and record the results in `docs/validation.md`.

CI automates layers 1–3; the manual CI workflow also builds the runtime image.
An NVIDIA host and interactive Roblox sign-in are required for the full loop.
Mocked transport tests do not substitute for that live release gate.

## Runtime updates

Update Dockerfile versions and SHA-256 values together. Obtain upstream asset
digests from release metadata and verify downloaded bytes. Update Studio's
`STUDIO_VERSION` and `STUDIO_BUILD` together using its public deployment
endpoint, then rebuild and run the live suite. Never silently fall back to an
unpinned Wine release. Keep `XDG_SESSION_TYPE=x11`: the Wine X11 driver needs it.

Regenerate the full Python lock in a clean Python 3.12 environment when changing
runtime dependencies. Test against the pinned MCP SDK; SDK major versions can
change timeout types, schemas and result handling.

## Distribution

`python scripts/package.py` creates a normalized, deterministic source tarball
and an adjacent checksum. The internal `MANIFEST.sha256.json` records every
included file. The allowlist deliberately excludes user projects in `games/`,
legacy host installation scripts, credentials and generated data. Add new
runtime files to the allowlist when necessary. Do not publish local state or
container images with authenticated prefixes.

The optional wheel is a Python tooling distribution, not the full desktop
runtime. Build it with `python -m pip wheel --no-deps .`; use the source tarball
for first-time deployments. Bump both `roblox_harness.__version__` and the
project version in `pyproject.toml` for a release, update the changelog, and
record the actual live validation status. Uploading/publishing is a separate
maintainer action.

## WebView2 updates

The runtime follows Vinegar's supported WebView2 version and Wine application
settings. `scripts/download_webview.py` resolves Microsoft's expiring download
URL at build time through a TLS-authenticated API and requires the hard-coded
SHA-256 to match both API metadata and downloaded bytes. The supplied Microsoft
root certificate is scoped to this request. Microsoft's returned CDN URL may
use HTTP; the pinned digest verifies its contents before installation. Keep
the version and digest paired when updating. The self-extracting installer
requires a writable directory beside its executable; setup uses a temporary
private directory under `/state` and removes it after installation.
