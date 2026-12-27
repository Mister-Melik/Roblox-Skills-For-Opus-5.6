---
name: rbxkit-world
description: "Plan and implement Roblox procedural layouts, traversable worlds, reproducible seeds and streamed encounters. Use when generation can trap players or break progression."
---

# Seeded worlds and traversal

1. Separate a logical graph from decoration. Mark spawn, exits, gates, key placements, reserved clearances and a return route. Define the movement envelope including avatar width, headroom, jump and slope. Test gating by flooding only traversable edges, granting reached keys and repeating until stable. One-way drops require a separate escape check.
2. Version the generator and seed on the server. Sort candidate IDs before random selection. Use separate streams for layout, loot and cosmetic detail. Keep rewards server-owned. Store compact deltas against stable IDs and retain an old generator or migrate saves. A seed is reproducibility data, never a security boundary.
3. [Maze.luau](assets/Maze.luau) carves a spanning tree using an explicit integer generator, one-based row-major cells and reciprocal adjacency. Start with a connected backbone, then add loops for alternate paths. Bound attempts for optional rooms, report seed and failed constraint on exhaustion and provide a known safe fallback.
4. Use modular authored rooms for landmark identity. For reusable adjustable geometry evaluate Studio procedural models. Build runtime chunks in bounded batches, pool only measured hotspots, retire references on unload, and leave critical collision and spawn readiness on the server. Streaming clients can temporarily lack descendants. Make binding repeatable and unbind when absent.
5. Sweep smallest, largest and many seeds. Check connectivity with an independent traversal, uniqueness of doors, overlaps, orphan rewards and exit reachability. In Studio walk the widest rig, exercise a late join and stream out and back. Hand collision dimensions to rbxkit-art and peak construction frames to rbxkit-profile.

Example — “Seed 913 traps the spawn behind its own key.” Save the failing seed and version as a regression. Remove locked edges and show whether the key remains reachable before swapping decorations.

[Streaming](https://create.roblox.com/docs/workspace/streaming) · [Pathfinding](https://create.roblox.com/docs/characters/pathfinding) · [Data model](https://create.roblox.com/docs/projects/data-model)
