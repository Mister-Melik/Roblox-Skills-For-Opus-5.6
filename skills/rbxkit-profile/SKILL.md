---
name: rbxkit-profile
description: "Diagnose Roblox frame spikes, memory growth and network load. Design repeatable Luau unit tests, Studio playtests and before/after performance comparisons."
---

# Performance experiments and regression tests

1. Reproduce before changing code. Pin place revision, seed, route, duration, player and NPC counts, simulator settings, graphics and hardware. Warm up then repeat a fixed capture window. Keep client and server data separate. Determine whether a hitch is rendering, simulation, script, replication, garbage collection or a yield.
2. In MicroProfiler label a short non-yielding section using debug.profilebegin and debug.profileend. Balance every path. Compare a spike to its neighboring frames. Look for burst scheduling, transparent overdraw or physics before optimizing unrelated Luau. For retention compare instance and connection counts after repeated open/close or spawn/despawn cycles with a settling period.
3. Form one falsifiable hypothesis. Replace repeated descendant scans with an indexed set maintained by add/remove, or stagger path requests. Keep an invariant such as identical damage per tick. Bound all work driven by untrusted input. Avoid exporting player data or traces containing secrets.
4. Add a pure regression with controlled inputs and a Studio scenario. Use rbxkit-luau for isolation. A pure test bypasses replication and engine scheduling. Repeat under the same load and with a second observer when relevant. Confirm the original repro fails on the old code.
5. From a CSV with a frame_ms column of positive milliseconds, run `python scripts/frames.py before.csv after.csv --budget 16.67` from the skill folder. [frames.py](scripts/frames.py) reports nearest-rank p50, p95, p99, worst frame and strict budget misses. Supply your own budget. This is a **normalized** CSV, not a raw profiler export. Report capture length, distribution across runs and correctness checks. A simulator cannot certify device FPS.

## Find the expensive moment

Capture consecutive frames in order. In Studio client play, sample PreRender delta in seconds, multiply by 1000 and append to a preallocated, bounded array. Disconnect on completion or teardown. Export the rows **after** sampling. Include the first encounter separately from warm repeats. A render interval includes waiting and scheduling, so use profiler spans to attribute cost.

`worst_frame` and `streak_start` use one-based sample numbers. `longest_miss_ms` sums the full duration of the longest continuous over-budget interval. `total_excess_ms` sums only the excess across all misses. Compare equal-duration routes. A short stall can hide behind an unchanged p95. Align its onset to events in the same capture, such as first use of an effect, streaming a district, or a full inventory refresh.

| Symptom | Isolate in a test copy | Preserve |
|---|---|---|
| Turning toward town stalls | Freeze local decoration, then test transparency layers independently | Landmark visibility and collision |
| Inventory slows after 30 opens | Count retained rows and handlers after closing and settling | One action per activation |
| Many NPCs stall the server | Offset path refresh schedules and compare server work by frame | Arrival latency and target fairness |

Set explicit CI limits on a stable device/route, e.g. `--max-p95 20 --max-stall 90` in milliseconds. Exit 1 reports a limit violation in any file. Exit 2 indicates invalid data. Without limits the tool only measures. Reject a faster variant that violates the invariant. Restore graphics and simulation settings, remove probes and record the replay steps.

[MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Performance](https://create.roblox.com/docs/performance-optimization/improve) · [Testing modes](https://create.roblox.com/docs/studio/testing-modes)
