#!/usr/bin/env bash
set -euo pipefail
# MCP clients may launch servers with a minimal environment.
export WINEPREFIX=/state/wine DISPLAY=:99 XDG_SESSION_TYPE=x11 WINEDEBUG=-all
export WINEDLLOVERRIDES='dxdiagn,winemenubuilder.exe,mscoree,mshtml='
export PATH="/opt/roblox/.tools/wine/bin:$PATH"
cd /opt/roblox/.tools/studio/current
exec wine StudioMCP.exe "$@"
