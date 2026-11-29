#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/runtime-env.sh"
cd "$ROBLOX_ROOT"
exec .tools/venv/bin/python scripts/desktop.py "$@"
