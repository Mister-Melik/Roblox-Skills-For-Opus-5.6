---
name: rbxkit-physics
description: "Tune Roblox assemblies, constraints, vehicles, wheel suspension, moving platforms, projectile sweeps and physical movement across network owners."
---

# Physics with measurable handling

1. Reproduce on level ground with one known mass. Record gravity, root, center of mass, connected parts, anchored islands, collision groups, owner and simulation mode. Visualize constraints and contacts. Resolve duplicate force writers, collider snags and intersecting spawns before tuning. Use impulses for a change in momentum and sustained forces or mover constraints for continued acceleration.
2. For a vehicle, log time to speed, braking distance, turn radius, landing overshoot and rest height. In a conventional ownership model, validate the seated driver on the server, check whether ownership can change, then restore automatic control on exit. Compare a passenger entering first. Treat a client-simulated transform as untrusted for races, impacts and rewards. In a Server Authority project keep physics in its synchronized model. See rbxkit-network.
3. For raycast wheels use [Suspension.luau](assets/Suspension.luau). Estimate each wheel's share of loaded mass from axle position. Pick static sag within travel. Adjust compression and rebound at the contact point relative to the ground's velocity. Pass positive approach speed, nil compression for no hit. Apply the returned force along the strut at that wheel once per simulation step. Never multiply a persistent force by frame time. Clamp tire grip to available load. Bound travel and retest with passengers.
4. For ballistic previews and authoritative sweeps, use [Flight.luau](assets/Flight.luau) on each axis with world acceleration. For an interval ask `segments(speed, accelerationMagnitude, duration, tolerance, maxLength, budget)`. Trace from sample i to i+1 using displacement, excluding the shooter. Handle initial overlap and use a volume for a thick projectile. Nil means the budget cannot meet tolerance. Subdivide over bounded work or reject the shot. Moving targets require separate relative-motion checks.
5. Test slopes, thin barriers, steps, water, moving decks and driver disconnect. Transfer a platform's point velocity once on departure. Compare two clients at different render rates and restore test conditions. Report path error, worst frame time and server decisions.

**Isolate instability** — Plot suspension forces and wheel hit distances frame by frame. A discontinuity at a seam calls for a smoother collision proxy. A decaying oscillation on flat ground points to damping.

[Assemblies](https://create.roblox.com/docs/physics/assemblies) · [Ownership](https://create.roblox.com/docs/physics/network-ownership) · [Raycasting](https://create.roblox.com/docs/workspace/raycasting)
