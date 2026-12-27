---
name: rbxkit-npc
description: "Design Roblox enemy AI, patrols, aggro, steering and PathfindingService recovery. Use for stuck agents, stale path results and crowd load."
---

# NPC decisions and path recovery

1. Separate perception, decision, navigation and attack. Write transitions with priority and exit rules. A sentry can patrol → pursue → strike → return. Death and stun preempt attacks. Acquire at a shorter distance than release and remember the last sighting briefly. Leash to home to avoid endless pursuit.
2. Have the server select eligible targets from a bounded neighborhood. Break ties consistently, recheck sight and life before damage and route strikes through rbxkit-combat. Never accept “NPC killed” from a client. Animate and interpolate locally where appropriate.
3. Use direct steering for a short unobstructed route with safe ground. Otherwise match CreatePath agent dimensions to the collider and terrain. Protect ComputeAsync with pcall, check Path.Status, handle failed or empty waypoints, honor Jump actions and disconnect old path handlers. Replan for Blocked indices **at or ahead** of the active waypoint. Do not react to debris behind the agent.
4. Use the [navigation state](assets/Brain.luau) for a leashed guard. Every new goal invalidates an in-flight computation. Capture goal generation and path identity, discard stale results, and keep only one pending computation per guard. Detect stalls via distance progress over a timeout. Back off repeated failures, then return to a reachable fallback. Call Brain.start(state, now) only after admission. If it returns nil, skip the job. Pass the returned ticket back to Brain.result on the same state exactly once, including failures, and follow only a true result. A queued replacement waits until the old worker exits. Call Brain.invalidate if a destination changes within the same mode. Despawn cancels listeners and queued work.
5. Stagger perception and repaths across buckets. Sleep distant agents, cap new and simultaneous jobs per server, and measure request age, unsuccessful paths, simulation time and recovery rate. Use rbxkit-profile under crowd load.

Example — “Guards walk back to a dead player.” Block a corridor while a path computes. Remove the target, deliver the old path and verify no move or attack occurs. Repeat with a new target, an unreachable island and a jump link. Record time to recover and abandoned requests.

[Pathfinding](https://create.roblox.com/docs/characters/pathfinding) · [Path](https://create.roblox.com/docs/reference/engine/classes/Path) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler)
