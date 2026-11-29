#!/usr/bin/env python3
"""Exercise real Studio playtests, character movement, screenshots, and Rojo sync."""
import argparse
import asyncio
import base64
import json
import os
from pathlib import Path
import re

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

from .mcp_client import launcher as mcp_launcher, wait_for_tools, error_text, studio_names
from .paths import workspace_root

ROOT = workspace_root()


def require(condition, message):
    if not condition:
        raise AssertionError(message)


async def run_smoke(args):
    (ROOT / "artifacts").mkdir(parents=True, exist_ok=True)
    launcher = mcp_launcher(ROOT)
    events = []
    params = StdioServerParameters(command=str(launcher), env=os.environ.copy())
    with (ROOT / "artifacts/smoke-mcp-stderr.log").open("a") as errlog:
        async with stdio_client(params, errlog=errlog) as (read, write):
            async with ClientSession(read, write, read_timeout_seconds=90) as session:
                await session.initialize()
                await wait_for_tools(session)
                studio_id = None
                for _ in range(40):
                    discovery = await session.call_tool("list_roblox_studios", {})
                    studios = json.loads(discovery.content[0].text)["studios"]
                    matches = [s for s in studios if any(name.startswith("StudioSmokeTest") for name in studio_names(s))]
                    if len(matches) == 1:
                        studio_id = matches[0]["id"]
                        break
                    await asyncio.sleep(0.5)
                require(studio_id, "Open StudioSmokeTest and enable Studio's MCP server")

                async def call(name, **kwargs):
                    result = await session.call_tool(name, {"studio_id": studio_id, **kwargs})
                    data = result.model_dump(mode="json", by_alias=True, exclude_none=True)
                    for i, block in enumerate(data.get("content", [])):
                        if block.get("type") == "image":
                            suffix = ".jpg" if block["mimeType"] == "image/jpeg" else ".png"
                            path = ROOT / "artifacts" / f"smoke-{len(events)}-{i}{suffix}"
                            path.write_bytes(base64.b64decode(block.pop("data")))
                            block["saved_path"] = str(path)
                    events.append({"tool": name, "result": data})
                    (ROOT / "artifacts/smoke-events.json").write_text(json.dumps(events, indent=2))
                    require(not data.get("isError"), data)
                    texts = [c["text"] for c in data.get("content", []) if c.get("type") == "text"]
                    if len(texts) == 1:
                        try:
                            return json.loads(texts[0])
                        except ValueError:
                            return texts[0]
                    return data

                async def lua(code, model="Edit"):
                    return await call("execute_luau", datamodel_type=model, code=code)

                await call("start_stop_play", is_start=False)
                scene = await lua('return {version=version(), goal=workspace.Goal.Position, spawn=workspace.Spawn.Position}')
                print("Scene:", scene, flush=True)

                async def run(revision, capture_id):
                    try:
                        await call("start_stop_play", is_start=True)
                        for _ in range(40):
                            state = await lua('local p=game.Players.LocalPlayer; return {ready=p~=nil and p.Character~=nil and p.Character:FindFirstChild("HumanoidRootPart")~=nil, revision=workspace:GetAttribute("DemoRevision")}', "Client")
                            if state.get("ready") and state.get("revision") == revision:
                                break
                            await asyncio.sleep(0.5)
                        else:
                            raise AssertionError(f"Client did not start revision {revision}: {state}")
                        await call("character_navigation", datamodel_type="Client", instance_path="game.Workspace.Goal")
                        for _ in range(20):
                            result = await lua('local p=game.Players:GetPlayers()[1]; return {reached=p and p:GetAttribute("ReachedGoal"), revision=workspace:GetAttribute("DemoRevision"), position=p and p.Character.HumanoidRootPart.Position}', "Server")
                            if result.get("reached"):
                                break
                            await asyncio.sleep(0.25)
                        require(result.get("reached") is True and result["revision"] == revision, result)
                        ui = await lua('return game.Players.LocalPlayer.PlayerGui.SmokeDemoUI.Status.Text', "Client")
                        require("Goal reached!" in ui and revision in ui, ui)
                        await call("screen_capture", capture_id=capture_id)
                        print("PASS", revision, result, flush=True)
                    finally:
                        await call("start_stop_play", is_start=False)

                path = ROOT / "src/shared/Config.luau"
                source = path.read_text()
                match = re.search(r'Revision = "(smoke-v(\d+))"', source)
                require(match, "Expected the smoke-test configuration")
                initial = match[1]
                await run(initial, "ScreenCapture_1")
                updated = "smoke-v" + str(int(match[2]) + 1)
                try:
                    path.write_text(source.replace(initial, updated))
                    for _ in range(40):
                        synced = await lua('return game.ReplicatedStorage.Shared.Config.Source')
                        if updated in synced:
                            break
                        await asyncio.sleep(0.5)
                    else:
                        path.write_text(source)
                        raise AssertionError("Rojo did not sync the source edit; connect its Studio plugin")
                    print("PASS live Rojo sync:", initial, "->", updated, flush=True)
                    await run(updated, "ScreenCapture_2")
                finally:
                    path.write_text(source)
                await call("get_console_output")
                report = {"status": "passed", "scene": scene, "revisions": [initial, updated], "checks": ["MCP inspection", "client/server playtest", "character navigation", "goal trigger", "UI update", "screen capture", "Rojo live edit", "rerun after edit"]}
                (ROOT / "artifacts/smoke-result.json").write_text(json.dumps(report, indent=2) + "\n")
                print(json.dumps(report, indent=2), flush=True)

async def main(args):
    (ROOT / "artifacts").mkdir(parents=True, exist_ok=True)
    report = ROOT / "artifacts/smoke-result.json"
    report.write_text(json.dumps({"status": "running"}) + "\n")
    try:
        await run_smoke(args)
    except BaseException as error:
        report.write_text(json.dumps({"status": "failed", "error": error_text(error)}) + "\n")
        raise

def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--container", action="store_true")
    asyncio.run(main(parser.parse_args()))
