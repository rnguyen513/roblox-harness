#!/usr/bin/env bash
set -euo pipefail
exec docker exec -i roblox-studio-dev /opt/roblox/container/studio-mcp.sh "$@"
