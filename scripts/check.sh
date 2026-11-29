#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m unittest discover -s tests -v
python3 -m compileall -q roblox_harness container scripts
for script in scripts/*.sh container/*.sh; do
    bash -n "$script"
done
docker compose config --quiet
