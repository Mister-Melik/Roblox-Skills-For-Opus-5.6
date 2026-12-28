---
name: rbxkit-camera
description: "Roblox gameplay cameras, cutscenes and aiming. Fix occlusion, motion sickness, stick drift, spectator transitions and framing on narrow screens."
---

# Can the player see the consequence of an input?

Capture the same turn at a wall, through a doorway and into open space. Mark where the subject, intended destination and next threat land in pixels. Distinguish a blocked sightline from input lag or camera lag by logging input, target and rendered pose together.

1. **Give one client controller ownership.** Keep default controls when possible. For a takeover, save the camera type, subject, FOV and input state. Use Scriptable and update CFrame and Focus together each render. Keep the render callback short. On skip, death, respawn or CurrentCamera replacement, unbind, release locks and restore the current valid subject. A stale cutscene callback must never reset a newer camera.
2. **Reserve space before zooming.** With vertical FOV and perspective, pass the eight corners per subject to [Framing.luau](assets/Framing.luau). For each corner use the desired orientation and pivot, `p = pivot:PointToObjectSpace(corner)`, then `{x=p.X,y=p.Y,z=-p.Z}`. Call `fit(points, degrees, width/height, safe, near)` with normalized viewport bounds around center and positive near clearance. It returns the minimum distance along the backward axis. Use a positive working minimum. Exclude HUD areas and leave lead room. If the HUD covers center, redesign that composition.
3. **Resolve collisions last.** Sweep a camera volume from a safe origin toward the desired position with a query filter excluding the rig. Check starting overlaps separately. Apply `follow(current, desired, clearDistance, dtSeconds, halfLifeSeconds)` to contract immediately at a barrier and ease back out. If space is insufficient for the fit, change shoulder, pivot or shot. Retest after shake. Cut or reseed smoothing across teleports.
4. **Tune each input by units.** Use `stick(x,y,dead,exponent)` then multiply by angular speed and frame time. Mouse and touch displacement already represent motion over time. Scale once by sensitivity. Track a specific finger outside movement/UI regions. Clear held actions on focus loss or mode change. Offer inversion and reduced motion. Keep aim direction independent of decorative shake. Resolve actual shots on the server.

**Test** at different render rates, aspect ratios, controller handoff, target crossing, fast reverse and double skip. Compare time to reacquire, frames of obstruction and reticle drift with shake off. For a two-player duel split by a pillar, drop lock or show an obstruction cue instead of pulling the camera through geometry. Never expose hidden opponents through walls.

[Camera](https://create.roblox.com/docs/workspace/camera) · [Shapecasts](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#Spherecast) · [Action bindings](https://create.roblox.com/docs/input/input-action-system)
