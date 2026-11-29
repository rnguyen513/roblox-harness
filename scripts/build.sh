#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
exec .tools/bin/rojo build default.project.json --output build/StudioSmokeTest.rbxlx
