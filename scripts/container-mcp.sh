#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
exec docker compose exec -T studio /opt/roblox/container/studio-mcp.sh "$@"
