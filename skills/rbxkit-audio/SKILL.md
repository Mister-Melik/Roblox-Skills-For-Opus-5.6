---
name: rbxkit-audio
description: "Design and audit Roblox sound effects, ambience, spatial audio and UI feedback. Diagnose inaudible cues, masking, clipping, phase cancellation and loop seams."
---

# Mix for a decision

Start with the event a player must recognize, direction, distance, time available and what could mask it. Set the priority order for that scene. For example, keep an offscreen attack warning readable through the player's own hit, rain and menu clicks. Duplicate critical information in shape, text or haptics. Use authorized assets and verify experience access.

1. **Craft.** Tie the transient to contact and leave anticipation before it. Split body from environmental tail. Select variants by surface and force. Avoid immediate repeats. Give distant actions less detail. Align loop boundaries in level and slope, then audition several repeats. Avoid making every event louder.
2. **Route.** For new spatial sources wire AudioPlayer → AudioEmitter at the source. Confirm a listener on the chosen camera or character and one matching path from listener to AudioDeviceOutput. A direct player → output route works for nonspatial UI. Check default routing before adding parallel paths. Test listener changes on respawn or spectator switch. Preserve working legacy Sound systems unless replacing them is in scope.
3. **Budget.** Count simultaneous voices by group. Reserve warnings and local confirmations, cap disposable tails and fade stolen voices. Decrease competing ambience during short warnings and release gradually. Check stacked warnings do not leave gain stuck. Clear wires, loops and callbacks when a region unloads.
4. **Listen.** Capture the same route dry, full and muted by group, at unchanged output level. At near, edge and outside range, mark the exact moment the cue is heard and the decision it supports. Check mono, headphones and phone speaker if available. For missing sounds trace event receipt → asset readiness → playback → wire endpoints → attenuation → mix. Repeat after a burst and rejoin. Report unavailable listening tests explicitly.

## Inspect a local export

Run `python -I scripts/wavcheck.py dry.wav mix.wav --threshold -45` in this folder. [wavcheck.py](scripts/wavcheck.py) streams mono/stereo integer PCM WAV and prints JSON per file. Investigate long leading time above the intended impact delay, repeated rail samples, DC offset, a large last-to-first step on a loop or a stereo mono-retained ratio near zero. That ratio compares downmixed RMS with pooled channel RMS. Peak and RMS use sample full scale. Null dB means zero, null timing means no threshold crossing. Inspect transients by ear before trimming. These measurements cannot establish true peak, perceived loudness or in-game audibility.

For a short response cue, set project limits with `--max-leading-ms 30 --min-mono-ratio 0.5` after listening to an accepted reference. These example values need adjustment for each cue. A missing onset or silent mix fails its corresponding limit. Exit 1 reports limit violations, 2 invalid input. Without limits the tool only measures.

[Audio graph](https://create.roblox.com/docs/audio/objects) · [Emitter](https://create.roblox.com/docs/reference/engine/classes/AudioEmitter) · [Player](https://create.roblox.com/docs/reference/engine/classes/AudioPlayer)
