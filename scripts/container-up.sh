#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .container-state artifacts build
chmod 700 .container-state
exec docker compose up -d --build "$@"
