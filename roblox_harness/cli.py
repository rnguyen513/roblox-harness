"""CLI dispatch keeps setup commands independent of optional MCP dependencies."""
import argparse
import importlib
import sys

from . import __version__


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--version", action="version", version=__version__)
    parser.add_argument("command", choices=["doctor", "project", "rpc", "playtest", "smoke"])
    args = parser.parse_args(sys.argv[1:2])
    remaining = sys.argv[2:]
    module = {"rpc": "studio_rpc", "smoke": "smoke_test"}.get(args.command, args.command)
    sys.argv = [f"roblox-harness {args.command}", *remaining]
    try:
        importlib.import_module(f"roblox_harness.{module}").cli()
    except ModuleNotFoundError as error:
        if error.name in ("mcp", "PIL"):
            parser.exit(2, "Install the automation dependencies: pip install -r scripts/requirements.lock\n")
        raise
