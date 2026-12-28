# Audit a district from street to skyline

## Progression proof

Give each permanent key one bit. A room can grant several bits and a door can require several together. Model a ledge with one directed edge. Include a reverse edge for a two-way door. Model each exit that ends the objective as terminal.

```luau
local rooms = {
    {exits = {{to = 2}, {to = 3}}},
    {grants = 1, exits = {{to = 1}}},
    {exits = {{to = 4, requires = 1}}},
    {finish = true, exits = {}},
}
local result = Routes.check(rooms, 1, 500)
assert(result.status == "trap" and result.path[2] == 3)
```

A route through 2 wins, but a newcomer can enter 3 first and become stuck. Add a return to 1 or move the lock to the entrance of 3. Freeze the seed and test both walks. The checker searches room plus key states, then traces backwards from all wins. `ok` returns a winning route, `trap` a path to a state without escape, `unreachable` means no win, `limit` means incomplete. Keep a finite state cap. Worst case grows exponentially with distinct keys. Use separate models for consumable keys, timers, movable obstacles, mutually exclusive choices or cooperative switches.

## A doorway is a gameplay promise

1. Draw the paths from spawn, the reverse trip and a shortcut. Place a landmark at each ambiguous fork. Capture the street from avatar height and under the least readable weather. Can a new player name the destination and distinguish a locked entrance from scenery?
2. Separate decorative frame, collision opening, moving slab, interaction point and clearance volume. Pivot at the hinge. Reserve the sweep on both sides before spawning props. Test the largest supported rig carrying a tool, NPC path and shoulder camera. Check inward and outward slopes and room ceilings.
3. Send a desired state with door ID and observed revision. On the server check range, access, obstruction, rate, revision and phase. Make repeat opens idempotent. A close waits or reverses when occupied, including mid-motion. Drive physical blocking from authoritative state. Keep cosmetic trim noncolliding. Avoid two independent collision slabs.
4. Store phase, start time, duration and starting pose so late joiners can sample current motion. On reversal, start from the sampled pose. Disconnect old listeners on unload and discard late callbacks by revision. Test simultaneous actors, arrival mid-swing, stream-out, stream-in and an NPC that refuses to leave. Show a reason and recovery when blocked.

## Motion with a purpose

Choose one landmark movement visible from spawn, a local response along the path and a progression change after success. At a ferry port that can mean a turning beacon, ropes reacting to boarding and an opened gangway. Keep cosmetic motion independent of gameplay collision. Use a shared timeline for scheduled crossings, with server-owned boarding and arrival. Sample looping accents from `((now - epoch) / period + offset) % 1` using a stable per-object offset and positive period.

Group updates by visible region. Use a nearer activation distance and farther release distance. Stop distant loops, particles and callbacks. Reconstruct phase when visible again. Test a camera circling the boundary for flicker. Under load protect navigation, silhouettes and traversable collision first. Spend detail on roof shape and distinctive windows at distance, consistent trim and varied roughness at street level, hinges and wear at arm's length. Capture the same route twice to catch synchronized repetition, unresponsive buildings and distracting background motion.
