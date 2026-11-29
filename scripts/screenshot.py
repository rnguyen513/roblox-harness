#!/usr/bin/env python3
"""Capture the project's virtual display without requiring Studio MCP."""
import os
from pathlib import Path
import sys
import subprocess
from PIL import ImageGrab

root = Path(__file__).resolve().parents[1]
args = sys.argv[1:]
container = "--container" in args
args = [a for a in args if a != "--container"]
path = Path(args[0]) if args else root / "artifacts/desktop.png"
path.parent.mkdir(parents=True, exist_ok=True)
if container:
    path.write_bytes(subprocess.check_output([
        "docker", "compose", "exec", "-T", "studio", "python", "-c",
        'from PIL import ImageGrab; import sys; ImageGrab.grab(xdisplay=":99").save(sys.stdout.buffer, format="PNG")',
    ], cwd=root))
else:
    ImageGrab.grab(xdisplay=os.environ.get("ROBLOX_DISPLAY", ":99")).save(path)
print(path)
