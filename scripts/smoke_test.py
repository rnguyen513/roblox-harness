#!/usr/bin/env python3
"""Compatibility entry point; implementation lives in roblox_harness.smoke_test."""
import os
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
os.environ.setdefault("ROBLOX_HARNESS_ROOT", str(ROOT))
sys.path.insert(0, str(ROOT))
from roblox_harness.smoke_test import cli

if __name__ == "__main__":
    cli()
