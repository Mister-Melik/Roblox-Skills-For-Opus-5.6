---
name: rbxkit-luau
description: "Refactor Roblox Luau modules, isolate runtime bugs and fix stale callbacks, leaks, unsafe narrowing or yielding races. Use for code-level diagnosis and unit tests."
---

# Typed Luau and lifecycle debugging

1. Reproduce the smallest failing sequence. Capture stack, script path, server or client, timing and expected state. Search all call sites for dot versus colon, multiple returns, nil sentinels and module caches. A ModuleScript is cached per environment. Keep player state out of a shared singleton unless deliberately keyed and cleaned up.
2. Write an executable failing example around a pure function. Inject a clock, scheduler or fake store. Use strict modules, exported record types, tagged unions for success and failure and exhaustive branches. Narrow unknown input at runtime before casting. Types alone cannot protect a remote. Keep trust checks at the adapter.
3. Draw a line after every yield. Capture a generation before starting work and compare after resumption. Invalidate on respawn, reuse, close or cancellation. Disconnect old connections **and** guard work already in flight. [Lifetime.luau](assets/Lifetime.luau) handles nested teardown and stale completions. Use a separate scope per view or entity.
4. Prefer an ordered dense array for queues and a keyed map for membership. Avoid deleting during forward indexed iteration, relying on hash iteration order or using # on sparse tables. For hot paths measure before pooling or introducing parallelism. Check allocation and retained references after repeated teardown with rbxkit-profile.
5. Run the project analyzer and tests. Add a regression that fails on the original. Use Studio for engine signals and replication. Compare logs from both contexts and remove temporary probes. Return the root cause, smallest patch, regression and remaining engine checks.

**When producers outrun a yielding consumer** use [Queue.luau](assets/Queue.luau) for bounded FIFO work. Declare `local pending: Queue.Queue<string> = Queue.new(32, function(id: string) return #id > 0 end)` for immutable IDs with a pure, non-yielding predicate. Reject a failed push visibly or coalesce replaceable work upstream. Set the worker-running flag before scheduling, catch individual job failures, and clear the flag without yielding after an empty pop. On teardown close admission, invalidate in-flight tickets, then drain or explicitly cancel every queued job. Log peak depth and oldest wait. Replay wraparound, a worker exception and enqueue during a yield.

**Regression** — Capture a ticket on each fetch and advance on selection change. Deliver results backwards. Only the latest ticket may repaint. Close twice and verify each cleanup runs once even when another fails.

[Luau types](https://luau.org/types/) · [Performance](https://luau.org/performance/) · [Studio testing](https://create.roblox.com/docs/studio/testing-modes)
