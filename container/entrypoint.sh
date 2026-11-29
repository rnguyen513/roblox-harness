#!/usr/bin/env bash
set -euo pipefail
mkdir -p /state/logs /state/desktop /workspace/build /workspace/artifacts
export XDG_RUNTIME_DIR=/state/desktop
chmod 700 "$XDG_RUNTIME_DIR"
exec dbus-run-session -- python /opt/roblox/container/supervisor.py
