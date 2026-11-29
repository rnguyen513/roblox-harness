#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/runtime-env.sh"
cd "$ROBLOX_ROOT/.tools/studio/current"
exec wine StudioMCP.exe "$@"
