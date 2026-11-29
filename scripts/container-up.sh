#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m roblox_harness doctor
export ROBLOX_UID="${ROBLOX_UID:-$(id -u)}"
export ROBLOX_GID="${ROBLOX_GID:-$(id -g)}"
if [ "$ROBLOX_UID" = 0 ]; then
    echo 'Run setup as a regular user with Docker access, not root.' >&2
    exit 1
fi
mkdir -p .container-state artifacts build
chmod 700 .container-state
docker compose up -d --build --wait --wait-timeout 300 "$@"
desktop_address="$(docker compose port studio 6080)"
printf '\nDesktop: http://%s/vnc.html?autoconnect=true&resize=scale\n' "$desktop_address"
printf '%s\n' 'Sign in and enable Studio MCP once. For Rojo projects, connect the plugin and accept sync after opening or restarting Studio.'
