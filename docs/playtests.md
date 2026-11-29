# Playtest manifests

A manifest contains a nonempty `steps` array and optional `name` and
`studio_name`. Select a single Studio with `--studio-id` or `studio_name` when
multiple places are open. The runner stops any existing play session before
executing the steps, so do not run it during an unrelated manual playtest.

```json
{
  "name": "Example",
  "steps": [
    {"name": "Place loaded", "lua": "return workspace:FindFirstChild('Spawn') ~= nil"},
    {"name": "Play", "tool": "start_stop_play", "arguments": {"is_start": true}},
    {"name": "Player ready", "model": "Client", "timeout": 20,
     "lua": "return game.Players.LocalPlayer ~= nil"}
  ]
}
```

Each step supplies exactly one of:

- `lua`: Luau code returning the boolean `true`. `model` is `Edit` (default),
  `Client`, or `Server`. `timeout` is a nonnegative retry window in seconds;
  its default is zero (one attempt). Retried assertions should be read-only.
- `tool`: an MCP tool name, with an `arguments` object matching its discovered
  schema. `studio_id` is supplied by the runner. Tool steps are not retried.

`--timeout` controls the per-tool RPC timeout, independently of an assertion's
retry window. A call already in flight can exceed that retry window up to the
RPC timeout. Tool schemas can change with Studio versions; run
`scripts/studio_rpc.py` to save the actual schemas to `artifacts/mcp-tools.json`.

The output directory contains `result.json`, `mcp-stderr.log`, console output
when a Studio session was selected, and a viewport screenshot after successful
steps. `result.json` records each step and the overall status. Invalid manifests
also produce a failed report. A nonzero process exit means failure; do not use
screenshots alone as a pass signal. Console capture and stop-play are attempted
on assertion/tool failures; transport loss can prevent cleanup.

`examples/remote-counter/playtest.json` exercises a real UI click, RemoteEvent,
server assertion and client replication. `multiplayer.json` invokes
`StudioTestService:ExecuteMultiplayerTestAsync` and the example's dedicated
client/server test scripts. Set `--timeout 180` for multiplayer startup.

For the demo, `smoke_test.py` additionally verifies live Rojo synchronization.
Reconnect the Rojo plugin after a Studio restart before running this test;
the pinned plugin does not automatically reconnect local places.
It restores `src/shared/Config.luau` after its temporary revision change. Do not
edit that file concurrently with the smoke test. A forced process kill cannot
run Python cleanup; inspect the source diff after an interrupted test.
