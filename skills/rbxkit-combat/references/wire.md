# Conventional melee adapter

One reliable remote accepts a single increasing integer. Keep a per-player Strike.new(os.clock()) until leave. Avoid resetting sequence on character death if the client counter survives. For a session restart issue a fresh server epoch and check it before accepting old packets. Resolve resync from server state. Drop over-budget traffic silently to bound outbound work.

```luau
remote.OnServerEvent:Connect(function(player, ...)
    local state = sessions[player]
    if not state then return end
    local seq = if select("#", ...) == 1 then (...) else nil
    local code = Strike.begin(state, os.clock(), seq, equippedAndAlive(player))
    if code == "rate" then return end
    if code == "swing" then
        -- One bounded server query. Implementation owns team, health,
        -- obstruction, range, cast identity and a non-yielding commit.
        resolveSwing(player, state.last)
    end
    remote:FireClient(player, code, state.last, math.max(0, state.ready - os.clock()))
end)
```

The three project dependencies are sessions, a cheap equipment check and resolveSwing. For a single-target attack raycast from the server-validated origin along facing, excluding the attacker. First solid obstruction wins. For an arc, cap the broad phase, deduplicate actors, test range and dot product, then raycast to each candidate. Treat zero distance explicitly before normalizing. A client-reported part or animation marker never awards damage.

For wind-up, record the cast ID and life at reservation. On release re-read life, interruption, geometry and target. Do not trust stale hit lists. For hitscan rewind, cap history length and rewind age, validate timestamp against server receive time and use historical hit volumes without moving live characters. Decide cover rules before enabling it.

Log receive time, sequence, decision and authoritative health delta locally. Repeat at baseline and a recorded simulated delay. Compare predicted wind-up to accepted result, restore simulator settings, and label single-client evidence separately. Never log raw user payloads.
