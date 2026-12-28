---
name: rbxkit-studio
description: "Research Roblox APIs, inspect unfamiliar Luau projects, resolve Studio or Rojo drift and map service, server and client ownership before changing architecture."
---

# Roblox architecture and Studio integration

For existing projects and unfamiliar APIs use the [investigation guide](references/investigate.md). Its read-only [mapping inspector](scripts/doctor.py) reports missing Rojo sources, external paths and local tool visibility. Use the [Luau source index](scripts/owners.py) to find candidate writers, listeners and frame callbacks by file and line. Review a diff against actual Studio state before selecting a writer.

1. Confirm the target place, mode, branch and dirty files. Inspect project mappings, live instance paths, sync roots, existing bootstrap and package conventions. Compare one representative module on both sides. If they diverge, preserve both and resolve the owner before syncing. Never attach a second writer to a synced subtree. Studio play changes disappear on stop.
2. Identify the requested observable behavior and failure path. Fill the [slice contract](assets/slice.md) only where decisions affect the build. Trace input → intent → server validation → mutation → replication → feedback. Assign a test to each boundary. Preserve established systems. Check one complete path before extending their responsibilities.
3. Keep authoritative services and private config in ServerScriptService, hidden templates in ServerStorage and shared protocol types, replicated remotes and safe projections in ReplicatedStorage. Put persistent local controllers in StarterPlayerScripts and view templates in StarterGui where appropriate. A replicated module runs separately on each side and cannot keep secrets.
4. Make dependencies explicit. Construct services before starting listeners, avoid cyclic require and connect before enumerating existing players with idempotent setup. Distinguish connection from readiness. Defer timed gameplay until the player can participate. Separate per-session from per-character cleanup and avoid indefinite waits for streamed descendants.
5. Build a fresh local file when using Rojo. Inspect the resulting tree and script execution contexts before play. Test initial join, respawn, late join, one invalid request and teardown. Compare client to server and run Server & Clients for contention. Log evidence, stop play, inspect the diff against the source of truth and leave the previous place recoverable. Use rbxkit-profile for regressions and rbxkit-release for deployment review.

Example — “Add a forge without breaking the existing shop.” Reuse the profile writer. Send recipe ID and operation number to one server action. Check station range and material balances, atomically debit and grant, then send a revision. Hand inventory semantics to rbxkit-data and pending UI to rbxkit-ui.

[Data model](https://create.roblox.com/docs/projects/data-model) · [Script Sync](https://create.roblox.com/docs/scripting/sync) · [Studio MCP](https://create.roblox.com/docs/studio/mcp) · [Testing](https://create.roblox.com/docs/studio/testing-modes)
