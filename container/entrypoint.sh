#!/usr/bin/env bash
set -euo pipefail
mkdir -p /state/logs /state/desktop /workspace/build /workspace/artifacts
export XDG_RUNTIME_DIR=/state/desktop
chmod 700 "$XDG_RUNTIME_DIR"
xdg-mime default roblox-browser.desktop x-scheme-handler/http
xdg-mime default roblox-browser.desktop x-scheme-handler/https
xdg-mime default roblox-studio-auth.desktop x-scheme-handler/roblox-studio-auth
exec dbus-run-session -- python /opt/roblox/container/supervisor.py
