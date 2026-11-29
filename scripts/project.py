#!/usr/bin/env python3
"""Select a project; implementation lives in roblox_harness.project."""
import os
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
os.environ.setdefault("ROBLOX_HARNESS_ROOT", str(ROOT))
sys.path.insert(0, str(ROOT))
from roblox_harness.project import cli

if __name__ == '__main__':
    cli()
