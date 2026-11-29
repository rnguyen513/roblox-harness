#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/runtime-env.sh"
cd "$ROBLOX_ROOT"
scripts/build.sh
scripts/desktop.sh
.tools/venv/bin/python - <<'PY'
import sys
from pathlib import Path
sys.path.insert(0, str(Path.cwd() / "scripts"))
from desktop import start
root = Path.cwd()
start("rojo", [str(root / "scripts/rojo-serve.sh")])
start("studio", [str(root / "scripts/studio.sh")])
PY
