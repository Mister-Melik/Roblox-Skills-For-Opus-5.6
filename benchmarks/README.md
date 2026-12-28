# Evidence and repeatable tasks

Local review on 2026-12-27. Samples are small. Treat these as regression evidence, with no estimate of average agent improvement.

## Two matched task pairs

Four fresh Codex subagent sessions, one per arm per task, ran on Windows. The parent supplied the same [purchase](prompts/spend.md) or [patrol](prompts/patrol.md) brief and separate work directories. The control was instructed to avoid skills. The assisted arm was directed to the matching local skill and its resources. Both arms could run Lune. The patrol pair was also told about luau-lsp. Neither pair was given the common checks or the other submission. File isolation was by instruction, not a security sandbox. No Studio or network access was part of the task. These are independent Codex runs, not an Opus comparison.

| Prompt and raw output | Common runtime cases | Strict type errors | Source words |
|---|---:|---:|---:|
| [Spend control](runs/spend/control/Spend.luau) | 35/35 | 3 | 259 |
| [Spend assisted](runs/spend/assisted/Spend.luau) | 35/35 | 0 | 236 |
| [Patrol control](runs/patrol/control/Patrol.luau) | 46/46 | 0 | 226 |
| [Patrol assisted](runs/patrol/assisted/Patrol.luau) | 46/46 | 0 | 173 |

- **Correctness and completeness.** Both spend implementations preserved a frozen input, copied the changed map, rejected gaps and replay, and applied the specified error precedence. The unaided submission passed a generic table to rawget at lines 26–28 without narrowing the key type. Its runtime tests missed three errors. The assisted version narrowed the map. Both patrol implementations handled a delayed result after switching away and back, exact retry deadlines and destruction.
- **Quality and maintenance.** The control patrol has an explicit state type, constants and per-instance numeric tickets. Keep those tickets with their owner. The assisted patrol has private closure state and a shared monotonically increasing ticket counter. Neither approach demonstrated a performance advantage. Both controllers still require a scheduler to bound yielding calls.
- **Security and performance awareness.** The [assisted spending notes](runs/spend/assisted/notes.md) specify rate limits, user IDs, metadata and resync. The [control](runs/spend/control/notes.md) also distinguishes consumed sequences from successful attribution. Both patrol notes discuss queue admission. The [assisted notes](runs/patrol/assisted/notes.md) add forward-only blockage checks and post-yield eligibility. The [control notes](runs/patrol/control/notes.md) include a worker example. No remote load or live stores were tested by these submissions.
- **Instruction efficiency.** Source words use whitespace splitting, excluding notes. They measure output size only. Current skill entrypoints range from 310 to 396 words including metadata, with median 334. Token, latency and monetary comparisons between paired arms were not captured. A shorter output alone is not a quality improvement.
- **Practical impact.** Retained the type gate. Updated the NPC helper after review to track active work across invalidation, reject duplicate completion and wait for the old worker to exit. The assistance inputs predate this change. The inventory example received a freeze-order type fix and a separate storage adapter after the copy used by the assisted arm. Rerun on a fresh cohort before making comparative claims.

The raw notes contain the agents' own observations about their local test harnesses. Only the common harness results above were independently reproduced. The archived code is evidence and is excluded from installation. Do not ship the control as production code.

## Reproduce

Use the source root with Lune and luau-lsp installed. Inspect submissions before executing them. Lune code can access host resources. Each path passed to the harness is relative to the harness file, without an extension.

```sh
lune run benchmarks/check-spend ./runs/spend/control/Spend
lune run benchmarks/check-spend ./runs/spend/assisted/Spend
lune run benchmarks/check-patrol ./runs/patrol/control/Patrol
lune run benchmarks/check-patrol ./runs/patrol/assisted/Patrol
luau-lsp analyze --platform=standard benchmarks/runs/spend/control/Spend.luau
```

The last command intentionally exposes the historical type errors. `python verify.py --pairs` runs all four and recognizes those three diagnostics on the recorded analyzer. Never suppress new submission errors. For a fresh comparison, use new directories, the same prompt and model, identical allowed tools and time budget, randomize arm order, and record version, skill revision, actual skill reads, tool calls, elapsed time, tokens and raw outputs. Run both harness and analyzer. Have a reviewer compare integration notes without knowing the arm. Require zero safety-critical discrepancies before relying on an output. Repeat across seeds and agents before inferring effectiveness.

## Additional labs

These measure implementations or workflows. They do not compare agent arms.

| Brief | Exercise and pass condition | Observed |
|---|---|---|
| Migrate and retry a shop purchase | tests/storage.luau checks repeated migration, nested shape, rejected future versions, metadata, failed read, callback re-entry and lost acknowledgement | All passed with the fake adapter. No live DataStore traffic |
| Harden multiplayer combat | tests/simulation.luau checks cadence, invalid intent, replay, cooldown, occlusion and range | Passed locally. Two-client combat outstanding |
| Fix stale callbacks | tests/state.luau reverses completion order and closes twice with one failed cleanup | Invalidation, reverse cleanup and error isolation passed |
| Build a progression curve | tests/presentation.luau models two purchases, zero income, exact funds and invalid input | 90 s and 180 s milestones matched the fixture |
| Test inventory UI | Signal Yard in Studio, reject empty wallet, earn 18 then buy one beacon and replay | Server and HUD agreed. Final phone simulator showed one beacon and zero charge |
| Stress layout and effects | tests/presentation.luau exhausts widths 0–2048, checks a burst window | 2,049 widths and burst limits passed. Geometry checks alone cannot validate touch |
| Generate reachable levels | tests/simulation.luau independently walks 202 graphs including 1×1 and 64×64 | Same seed reproduced, every cell reachable, reciprocal adjacent edges, tree edge count |
| Optimize membership queries | `lune run benchmarks/membership` checks 6,000 lookups against 2,000 IDs each batch | Both found 2,000. See timings below |
| Validate geometry | Sculta full scene, Blender import, positive and negative budgets | Three meshes, 164 triangles, 1.44 m each axis. 300 passed, 100 rejected |

Local microbenchmark with Lune 0.11.2, one warm-up each, 21 alternating pairs, wall-clock samples via os.clock in milliseconds per batch. Single recorded run on the development PC. Linear table.find p50 9.0615 and p95 9.9853. Indexed lookup including construction p50 0.3332 and p95 0.5539. This result applies to this synthetic batch. The index uses extra memory and real dynamic sets must be maintained. Repeat on the target device and check the profiler before changing gameplay.

## Lean discovery smoke test

From the public checkout at `2efc686`, installed into an empty project with `python -I toolkit.py install --agent claude --project <empty-folder> --lean`. Started a new Claude Code 2.1.337 session in that project. Project settings only, no MCP servers, session persistence disabled, tools limited to Skill, Glob and Read. No tool run was simulated.

> For a Roblox project I want to audit the feet sliding in my Blender animation. What tool already in this project can check this, and how should I account for my character moving in the engine? Answer with the actual local script name and flags in under 80 words. Read only. No shell commands or external access.

The first tool call was Skill with rbxkit-director, followed by local discovery and a read. The answer identified the character library path, audit_motion.py, plant intervals, controller velocity in Blender units per second and the difference between in-place and authored travel. It explicitly said the asset had not been checked. It exceeded the requested word limit. There was no user animation in the test directory. This is one positive discovery observation on one host. The local CLI also warned about the requested model name. See [compatibility](../docs/Compatibility.md).

## Current lookup and integration checks

The [routing probes](routing.json) supply one concrete task per specialist. Run `python -I tests/test_workflows.py` to check inclusion in the first two local matches, compact resource equivalence, path safety and evidence handling. These prompts are authored regressions. They do not measure automatic model activation. The Studio demo mentioned above was historical and has been removed from the distribution. See [current evidence](../docs/Engineering-report.md).

## Next evaluation prompts

1. “A two-player spear hits both shoulder and torso. Make the victim take one hit per cast under simulated delay.” Check team, visibility, death during windup, replay and both observers.
2. “An inventory from schema 1 must load on schema 2 and survive a rejoin while the first server is saving.” Check migrations twice, stale ownership, no default overwrites and old-reader rollback.
3. “Opening a touch shop repeatedly adds subscriptions. Support controller focus and a late reply after close.” Run the UI matrix, inspect residual counts and require one send per action.
4. “A gate occasionally locks its own key out of reach.” Replay the failing seed, flood from spawn using current keys, open reachable gates until stable and verify a path back. Test collision in Studio.
5. “A message arrives after a seasonal event ends and config lookup fails.” Rehearse in a test experience, use the trusted reward time, recover idempotently and report exposure without making a live change.
