#!/usr/bin/env bash
ROBLOX_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export DISPLAY="${ROBLOX_DISPLAY:-:99}"
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-x11}"
export WINEPREFIX="$ROBLOX_ROOT/.runtime/wine"
export WINEDEBUG=-all
export WINEDLLOVERRIDES='dxdiagn,winemenubuilder.exe,mscoree,mshtml='
export LD_LIBRARY_PATH="$ROBLOX_ROOT/.tools/sysroot/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export XDG_DATA_DIRS="$ROBLOX_ROOT/.tools/sysroot/usr/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export PATH="$ROBLOX_ROOT/.tools/bin:$ROBLOX_ROOT/.tools/sysroot/usr/bin:$ROBLOX_ROOT/.tools/kombucha-stable+20261003141031/bin:$PATH"
export WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--disable-gpu
