# One action through the pipeline

## Make the motion readable

Identify the player's last safe response, visible cue and first actionable frame after recovery. Block the extremes, then the transitions. For a heavy lift, plant the feet, shift the hips under the load and let the arms trail the trunk. Keep the load close to the body. Follow through on straps after the hands stop. In side view check balance over the supporting foot. Watch at play speed first and half speed second. An extra anticipation hold that hides input feels like lag. Give immediate acknowledgment and leave travel time where it communicates weight.

Make a small transition table for each tricky pair. For run → interact, mark the entry foot, whether velocity carries, when grip closes, which hand stays free and where interrupt returns control. Test the reverse transition too. During retargeting, compare the source contact to the target grip or sole in world space. Adjust reach, contact and pelvis height before adding finger detail.

## Find regressions in Blender

Use a trusted, disposable .blend export copy. Bake constraints and drivers on that copy. Keep the intended action and NLA state active. Use object names, not datablock names. From the character skill directory run this example for a 24 fps clip with duplicate end pose on frame 25.

```sh
blender --background --factory-startup --disable-autoexec Walker.blend --python-exit-code 1 --python scripts/audit_motion.py -- --rig Driver --mesh Body --frames 1 25 --in-place --loop --distance 0.015 --degrees 1 --plant Heel.L 1 7 --velocity 0 -2 0 --sheet steps.png --poses 1 4 7 13 19 25
```

- Repeat `--mesh` for each skinned mesh with one active, unmasked armature modifier. Use the final export skeleton with one root, vertex groups and no envelope binding. The audit measures source weights and evaluated poses every integer frame. It checks normalization, zero coverage, root assignment and the four-influence ceiling, including example vertex indices. Inspect those vertices in the bind copy, prune contributions deliberately, normalize and retest the hardest flexion.
- `--plant` measures peak 3D displacement of the named **bone head** from the start of the specified inclusive interval. Use a heel or toe contact bone for the appropriate stationary phase. A rolling ankle legitimately moves. Use separate windows for heel and toe. A fixed offset above the ground will pass this test. Check penetration and gaps visually.
- `--velocity` adds constant world XYZ controller travel in Blender units per second to the measured contact. The example advances two units down Y per cycle, so the planted foot must move backward half a unit over six intervals. Use zero for already authored travel. For curved paths bake a moving parent, omit `--in-place` and check in Studio on slopes. Game speed divided by authored stride speed gives a starting playback multiplier after converting units. Retest after blending.
- `--distance` and `--degrees` are project tolerances. `--in-place` measures root head travel. `--loop` compares world position, orientation and scale of root, weighted and contact bones at both endpoints. Omit for travel or one-shots. The audit expects articulation and will flag a rigid pose. It cannot check continuous velocity across a seam. Inspect the frames on both sides for a hitch.
- `--sheet` writes a new PNG, preserving earlier captures. Top row looks along +Y and bottom row along −X with equal scale and Z up. Columns follow `--poses`. Compare torso lean, limb separation, reach and support. Test colored playback from the actual camera afterward. Mesh masks include only named objects. Inspect the JSON and exit status together. Rerun with a new sheet filename.

## Isolate Studio playback

| Symptom | First check | Retest |
| --- | --- | --- |
| Locally visible only | Check the server-created [Animator](https://create.roblox.com/docs/reference/engine/classes/Animator) under Humanoid or AnimationController, asset permissions and rig. Match the graph driver to the project's authority mode. | Observe from a second client and after respawn. |
| Arm drops during run | Inspect playing [tracks](https://create.roblox.com/docs/reference/engine/classes/AnimationTrack), keyed joints, priority and blend weights. Remove accidental lower-body keys on the prop overlay. | Strafe, swap gear and cancel halfway. |
| Duplicate impact | Connect [markers](https://create.roblox.com/docs/animation/events) once per reused track. Disconnect on replacement. Reject stale action IDs after interruption. Let the server validate damage independently. | Spam the action and interrupt just before contact. |
| Load spikes | Check whether every step loads a fresh track. Cache per Animator and release tracks and callbacks when its rig goes away. | Count loads and active tracks across repeated spawn and action cycles. |
