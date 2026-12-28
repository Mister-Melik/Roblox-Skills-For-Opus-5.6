---
name: rbxkit-combat
description: "Build or audit Roblox multiplayer combat, abilities, remote validation and hit confirmation. Use for latency, duplicate damage and trust-boundary problems."
---

# Multiplayer combat and remote contracts

1. Write a contract per action. Who can request it, which state must be true, what changes exactly once, and what observers see. Use the Player supplied to OnServerEvent. RemoteEvent suits discrete requests and confirmations. Reserve UnreliableRemoteEvent for disposable, continuously replaced samples. Avoid server waits on client callbacks. Never bind a remote path to an arbitrary server method.
2. Choose the simulation model. Check whether the experience already uses Roblox Server Authority. In a rollback simulation put deterministic gameplay in the project's synchronized simulation and deduplicate presentation on resimulation. The [strike guard](assets/Strike.luau) is for conventional server events with a server clock. Do not mix real-time cooldowns into replayed simulation.
3. Charge an ingress budget per player before raycasts, spatial queries or broadcasts. Reject unknown fields, non-finite numbers, unexpected instances and oversize strings. The client proposes an action and sequence. The server derives weapon, origin, facing, target, line of sight, team, cooldown and damage. Replicated character position can itself be client influenced. Verify movement continuity or use authoritative simulation before relying on range.
4. Model startup → active → recovery → ready. Reserve cost and cooldown without yielding. Key hits by actor life, cast and victim when one swing can touch multiple limbs. A miss can consume a swing. Interrupt on death or unequip according to the move contract. [Wire protocol and lag lab](references/wire.md) covers acknowledgements and retries.
5. Run two clients with opposing teams. Compare victim health on the server and both displays after simultaneous attacks, packet delay, replay, malformed intent, wall occlusion and respawn. Assert that rejection cannot change health. Check per-player tables disappear on leave and the expensive query count stays capped. Hand confirmed cue IDs to rbxkit-effects and load issues to rbxkit-profile.

**For active frames** create one [HitWindow](assets/HitWindow.luau) at cast reservation. For each server sample, sort eligible actors by distance and a stable tie-breaker. After geometry and defense checks call `window.claim(now, lifeId)` immediately before a non-yielding damage commit. The start is inclusive and recovery exclusive. Cancel the window on interruption. Crossing the entire interval on a slow frame needs a swept test or fixed simulation steps. Compare a sidestep at low frame rate with the same move at full speed. A valid dodge must look safe on the victim's screen. Use rbxkit-network for reconciliation.

**Regression** — Collapse overlapping limbs into one living actor. Confirm one damage event per eligible life and a fresh cast at the exact cooldown boundary.

[Remote events](https://create.roblox.com/docs/scripting/events/remote) · [Client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary) · [Testing modes](https://create.roblox.com/docs/studio/testing-modes)
