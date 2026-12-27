# Using Patrol in Studio

Put Patrol in a ModuleScript beside the server guard controller. Require it once and create one Patrol.new() per guard. Keep tickets with the instance that issued them. Use one monotonic clock in seconds for both calls.

Select targets in the controller, even while a previous path is computing. Pass a stable numeric ID to patrol:setTarget(id) and nil when the guard loses its target. Validate that the target still exists and is eligible on the server. An unchanged ID preserves pending work and cooldown.

## Path computation

Call this example from a server worker that already has a free pathfinding slot. The controller supplies computePath and followPath. Snapshot the origin and destination before yielding. Give each request a separate path object so stale work cannot overwrite the active route.

```luau
local function tryRoute(patrol, origin, destination)
    local ticket = patrol:start(os.clock())
    if ticket == nil then
        return
    end

    -- computePath returns a usable route or nil and may yield or throw.
    local ok, route = pcall(computePath, origin, destination)
    if patrol:finish(ticket, os.clock(), ok and route ~= nil) then
        followPath(route)
    end
end
```

Check the path status inside computePath. Report every started attempt exactly once, including errors. Only a true result permits installing the route. A false result can mean a stale reply or a current failure. Stop following old routes when targets change. On removal, call patrol:destroy(), disconnect callbacks and release path resources.

## Load control

A target change invalidates a ticket immediately. An older computation may still occupy a worker until it returns. Bound running jobs across guards, release slots on all exits, and keep at most one queued request per guard using the latest destination. Stagger updates and avoid polling every frame. Let start decide when another attempt is due.

## Validation

- Local checks passed under Lune using a simulated clock. Cases included no target, repeated selection, overlapping starts, wrong and duplicate completions, A to B to A, clearing a target, independent guards and destruction during a request.
- With repeated failures, verify waits of 0.25, 0.5, 1, 2, 4 and 4 seconds measured from completion. A start just before a deadline fails and one exactly at it succeeds. Success waits 0.5 seconds and resets the next failure delay to 0.25. Changing targets resets both the wait and failure count.
- Studio testing remains open. Delay the first request, switch targets twice and let the old route arrive last. Verify only the current route is followed. Force a path error and remove a guard during a request. Check that no worker slots leak and that running jobs stay within the configured limit under load.
