#!/usr/bin/env python3
"""Call Studio's MCP server through Wine, including from an existing session."""
import argparse
import asyncio
import base64
import json
import os
from pathlib import Path

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

ROOT = Path(__file__).resolve().parents[1]

async def main(args):
    launcher = ROOT / "scripts" / ("container-mcp.sh" if args.container else "studio-mcp.sh")
    if Path("/opt/roblox/container/studio-mcp.sh").exists():
        launcher = Path("/opt/roblox/container/studio-mcp.sh")
    params = StdioServerParameters(command=str(launcher), env=os.environ.copy())
    with (ROOT / "artifacts/mcp-stderr.log").open("a") as errorlog:
        async with stdio_client(params, errlog=errorlog) as (read, write):
            async with ClientSession(read, write, read_timeout_seconds=args.timeout) as session:
                initialized = await session.initialize()
                if args.tool is None:
                    result = await session.list_tools()
                    data = result.model_dump(mode="json", exclude_none=True, by_alias=True)
                    (ROOT / "artifacts/mcp-tools.json").write_text(json.dumps(data, indent=2))
                    print(json.dumps({"server": initialized.server_info.model_dump(by_alias=True), "tools": data}, indent=2))
                else:
                    await session.list_tools()
                    # Studio reconnects to a newly started proxy on a timer.
                    for _ in range(30):
                        discovered = await session.call_tool("list_roblox_studios", {})
                        if any(json.loads(c.text).get("studios") for c in discovered.content if c.type == "text"):
                            break
                        await asyncio.sleep(0.5)
                    else:
                        raise RuntimeError("Studio did not register with MCP; open a place and enable its MCP server")
                    result = await session.call_tool(args.tool, json.loads(args.arguments))
                    data = result.model_dump(mode="json", exclude_none=True, by_alias=True)
                    for index, content in enumerate(data.get("content", [])):
                        if content.get("type") == "image":
                            suffix = ".jpg" if content["mimeType"] == "image/jpeg" else ".png"
                            path = ROOT / "artifacts" / (args.tool + "-" + str(index) + suffix)
                            path.write_bytes(base64.b64decode(content.pop("data")))
                            content["saved_path"] = str(path)
                    print(json.dumps(data, indent=2))
                    if data.get("isError"):
                        raise SystemExit(1)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tool", nargs="?", help="Omit to list tools and their argument schemas")
    parser.add_argument("arguments", nargs="?", default="{}", help="Tool arguments as JSON")
    parser.add_argument("--timeout", type=int, default=45)
    parser.add_argument("--container", action="store_true", help="Connect to the Dockerized Studio")
    asyncio.run(main(parser.parse_args()))
