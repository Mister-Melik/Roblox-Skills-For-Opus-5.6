# Bring motion into Studio

## Match one exported action

Use a copy of the actual project rig. Record rest orientation, joint hierarchy, scale and attachment offsets. In Blender isolate the intended action, check NLA strips and bake evaluated constraints on an export copy. Record scene FPS including its base divisor. In a blank file reimport and compare the same bind and contact frames with the original. If the exported range starts at frame F and a marker belongs at frame K, its time is (K − F) / effective FPS before any retiming. Check duration against the interval between first and last sample.

In [Animation Editor](https://create.roblox.com/docs/animation/editor) inspect the target skeleton, choose the intended clip and scrub through contact and recovery. Compare a prop or sole against its reference point. Recreate missing [event markers](https://create.roblox.com/docs/animation/events) and check names, case and string parameters. Verify the duplicate end pose does not generate a duplicate event at the wrap. Save locally. Only publish to the correct owner with authorization.

## Choose who drives each joint

- For new layered motion use the [Graph Editor](https://create.roblox.com/docs/animation/graph-editor). Connect the desired clips to a blend or state machine and route its pose to output. For locomotion, use speed breakpoints measured from the clips. Mask overlays to intended joints. Set distinct entry and exit thresholds to avoid flicker. Test parameters manually at the boundaries before wiring gameplay.
- Match the graph's declared parameter names and types. After load inspect `track:GetParameterDefaults()`. Drive a numeric speed parameter with `track:SetParameter("Speed", speed)` only when that is the graph's contract. Check the graph's event propagation when a marker is missing. A zero-weight branch can silence it.
- Use the project's replicated, server-created [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator). NPC graphs run on the server. With automatic authority the owning client runs the player graph. With server authority use the graph's paired server and prediction scripts. Inspect existing drivers before adding another.
- For existing independent clips inspect [priority](https://create.roblox.com/docs/reference/engine/enums/AnimationPriority) **per keyed joint**. Equal priorities blend by weight. Prefer Idle for idle, Movement for locomotion and Action for a discrete overlay. Delete unintended keys on legs or root before raising priority. Retain existing project conventions and check which joints resume after fade-out.

## Own the marker connection

This Luau module binds one local presentation callback to one [AnimationTrack](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack) playback. Replace the marker with the project's actual name. Bind before playback. Pass a short non-yielding callback. The server owns gameplay consequences independently.

```luau
local function bind(track: AnimationTrack, present: (string) -> ()): () -> ()
    local live = true
    local links: { RBXScriptConnection } = {}

    local function detach()
        if not live then
            return
        end
        live = false
        for _, link in links do
            link:Disconnect()
        end
        table.clear(links)
    end

    links[1] = track:GetMarkerReachedSignal("Contact"):Connect(function(value)
        if live then
            present(value)
        end
    end)
    links[2] = track.Stopped:Connect(detach)
    return detach
end

return bind
```

Keep the returned function with the playback owner. Call it before stopping or replacing the track, on a failed start and at rig teardown. For a long-running graph keep one binding for its lifetime. Cancel action-specific delayed effects separately using the active action ID. On interruption clear input locks immediately. Use `Ended` when cleanup depends on the fade finishing. Reuse loaded tracks on the same Animator and dispose of owned tracks when retiring the rig.

## Acceptance run

Record the graph or clip, action ID, marker payload, track time and observer for one full action. Repeat interrupted before contact, interrupted after contact, at changed speed, and after respawn. Scrub a short screen recording for contact against the rendered pose. Confirm each intended contact gives one local cue, cancellations leave no stale effect and a second client sees the correct pose. Compare track count after repeated starts. Record unavailable devices, clients or asset access as untested.
