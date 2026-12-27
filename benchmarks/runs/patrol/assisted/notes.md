# Guard navigation

## Studio integration

Create one Patrol object per guard in a server Script. Select a living, eligible target on the server and call `guard:setTarget(id)` whenever selection changes. Clear it with `nil` on loss. Stop following the old route and disconnect its listeners when selection changes. On despawn, call `guard:destroy()`, remove queued jobs and disconnect listeners.

Call `guard:start(now)` when a worker slot is available. Use the same monotonic server clock for both calls. Skip a nil ticket. Capture the ticket, target and destination before yielding. Create a Path sized for the guard. Protect path creation, `ComputeAsync` and waypoint retrieval with `pcall`. Count errors, unsuccessful status and empty routes as failures. Recheck the target's eligibility and clear or update the selection if needed.

Call `guard:finish(ticket, now, success)` once with fresh time after the attempt, including on errors. Install the route only on a true return. Discard all other results without changing movement. Honor jump waypoints. Check path identity in callbacks and replan for blockages at or ahead of the current waypoint, or sustained lack of progress. Recheck life, sight and range before attacking.

## Load control

Changing targets invalidates the ticket immediately. A yielding engine call can still occupy a worker. Keep one running worker per guard, coalesce replacements to the latest target and release the slot on every exit. Stagger guard updates, sleep distant guards and cap both starts per frame and concurrent workers server-wide. Use direct steering on short, clear routes with safe ground. Track queue age, failures, time to recover and server frame time as guard count rises.

## Validation

Local Lune assertions covered missing targets, pending work, same-target selection, A to B to A, duplicate and foreign completions, clearing, independent guards and destruction. They checked eligibility just before and at deadlines, repeated failures of 0.25, 0.5, 1, 2 and 4 seconds with a 4-second cap, and resets after success or a new target.

Studio checks remain. Delay a calculation, switch targets twice or despawn, then release the old result and verify no movement or attack follows. Test a blocked corridor ahead and behind, an unreachable target and a required jump. Under crowd load verify worker limits and that the queue drains.
