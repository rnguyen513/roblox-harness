#!/usr/bin/env bash
set -euo pipefail
mkdir -p /state/firefox
chmod 700 /state/firefox
exec /opt/roblox/.tools/firefox/firefox --profile /state/firefox "$@"
