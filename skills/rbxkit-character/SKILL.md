---
name: rbxkit-character
description: "Design, sculpt, bind and animate Roblox characters or creatures. Audit silhouette, skin weights, action seams, foot slide and missing playback in Blender and Studio."
---

# Character production

1. Identify the player's most important decision involving this character. Can they read its role and intent on a phone with names and effects hidden? Capture the gameplay camera and measure the actor's pixel height. Sketch three outlines with distinct weight distribution. Test the relevant views against the actual ground and nearest lookalike. Keep the version a first-time viewer can identify. If no viewer is available, record the agent's prediction separately.
2. Choose the target before sculpting. Preserve the project rig when animation compatibility matters. For an [avatar body](https://create.roblox.com/docs/art/characters/specifications) check the exact hierarchy, segmentation, attachments and cage rules. For an in-experience custom rig block joints, reach, prop sockets and collision separately. Keep the unbound source.
3. Sculpt primary masses from several angles. Freeze proportions before adding folds or scale detail. Retopologize a separate low mesh with bend loops and enough inside clearance for the deepest crouch. Check silhouette again after triangulation. Bake the high mesh into padded UV islands. Paint broad value groups first. Test skin, cloth and hard edges under moving light with rbxkit-art.
4. Bind and pose the export copy. Use the [contact and timing guide](references/contact.md) and [motion audit](scripts/audit_motion.py) to identify bad vertices, stationary clips, seam offsets and sliding contacts. Open the generated image. A clean report misses intersecting gear, unreadable poses and implausible balance.
5. Use the [Studio animation guide](references/animation.md) for graph parameters, masks, priorities and marker cleanup. Compare rest, start, contact and recovery against the export. Test speed changes, turning, interruption, respawn and a second observer. Record clip, rig, frame, camera, observer and before/after evidence.

If movement looks weightless, distinguish a floating collider from an ankle sliding during support or an idle track overriding the leg pose. Measure contact through one stride before changing hip height, animation rate or joint masks.

[General rig requirements](https://create.roblox.com/docs/art/modeling/specifications) · [Animator replication](https://create.roblox.com/docs/reference/engine/classes/Animator)
