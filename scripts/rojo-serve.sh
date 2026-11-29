#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
exec .tools/bin/rojo serve default.project.json --address 127.0.0.1
