"""Resolve the workspace independently of installation location."""
import os
from pathlib import Path


def workspace_root():
    if os.environ.get("ROBLOX_HARNESS_ROOT"):
        return Path(os.environ["ROBLOX_HARNESS_ROOT"]).expanduser().resolve()
    for path in (Path.cwd(), *Path.cwd().parents, Path(__file__).resolve().parents[1]):
        if (path / "compose.yaml").is_file() and (path / "container").is_dir():
            return path
    raise RuntimeError("Run from a harness checkout, or set ROBLOX_HARNESS_ROOT to its directory")
