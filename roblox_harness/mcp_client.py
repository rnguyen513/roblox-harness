"""Shared MCP transport selection and startup readiness checks."""
import asyncio
from pathlib import Path
import time


def studio_names(studio):
    """Local places may expose only `file`; `name` is reserved for cloud places."""
    names = set()
    for key in ('name', 'file'):
        value = studio.get(key)
        if isinstance(value, str) and value:
            names.add(value)
            filename = Path(value.replace('\\', '/')).name
            names.update((filename, Path(filename).stem))
    return names


def error_text(error):
    """Expose transport task-group causes in machine-readable reports."""
    children = getattr(error, 'exceptions', None)
    if children:
        return '; '.join(error_text(child) for child in children)
    return f'{type(error).__name__}: {error}'


def launcher(root):
    internal = Path('/opt/roblox/container/studio-mcp.sh')
    return internal if internal.exists() else root / 'scripts/container-mcp.sh'


async def wait_for_tools(session, timeout=15):
    deadline = time.monotonic() + timeout
    while True:
        result = await session.list_tools()
        if result.tools:
            return result
        if time.monotonic() >= deadline:
            raise RuntimeError('Studio MCP exposes no tools. Sign in, open a place, and enable Studio as MCP server.')
        await asyncio.sleep(0.5)
