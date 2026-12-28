---
name: rbxkit-effects
description: "Implement Roblox hit feedback, particle bursts, sound cues and scene lighting. Use for muddy combat, excessive overdraw, duplicate effects or inaccessible cues."
---

# Readable VFX, sound and lighting

1. Define the event and the readable silhouette first. For a charged attack distinguish anticipation, release, hit and recovery by shape and timing. Establish key direction, shadow readability, exposure and atmosphere in a neutral reference shot. Check silhouette against both bright sky and dark ground before adding bloom.
2. Source an accepted event from rbxkit-combat. The server selects a cue ID and bounded geometry, each client resolves an allowlisted local preset. Never relay arbitrary asset IDs, counts or effect hierarchies. Predict only reversible cues and join predicted and confirmed events by cast ID.
3. Place bursts on an Attachment oriented to the surface normal. Keep ParticleEmitter.Enabled off for manual Emit. Define lifetime, speed, spread, size and transparency across age. Retire after the longest lifetime including trails or audio. With pooling, clear old particles on reuse and cancel stale retirement callbacks. [Burst.luau](assets/Burst.luau) limits accepted particles per fixed window. Use one budget per client across emitters.
4. Align local input acknowledgement, pose change, contact flash, direction of debris, impact sound and recovery. Keep a miss distinct. Use rbxkit-audio for routing, masking and actual listening tests. A play call alone cannot prove audibility.
5. Compare the same encounter at low and high quality. Reduce translucent screen coverage and burst overlap before shaving triangles. Preserve telegraph shape and timing under load with a static cue or label. Support reduced flash and motion. Measure frame spikes with rbxkit-profile and repeat after 100 events to verify cleanup.

## Stop a predicted effect playing twice

Use [Cues.luau](assets/Cues.luau) per client session for low-volume cosmetics. Create `cues = Cues.new(capacity, retentionSeconds)`. Supply a monotonic clock, stable ID including actor, action sequence and hit index, and one of `predict`, `accept`, `deny` to `cues.push(now, id, event)`. Retire the returned **second** list of expired previews first. Also call `cues.sweep(now)` during quiet periods. A sweep costs one scan of the bounded cache.

| Result | Render |
|---|---|
| preview | Start reversible anticipation |
| confirm | Resolve existing preview and play contact once |
| play | Accepted without preview, play contact |
| cancel | Fade rejected preview |
| ignore / full | Skip cosmetic and log capacity pressure for full |

Retain IDs past the expected duplicate window. A delayed acceptance after expiry plays fresh. Keep required warnings independent of the cache. Destroy previews on teardown. Use separate IDs for a swing and each actual damage event.

Replay a single hit, miss, denial and six-hit overlap. Review frame by frame with particles off, then on. Record first visible response, first confirmed contact and when the next attack becomes readable. A longer trail that hides the next pose is a regression.

[Particles](https://create.roblox.com/docs/effects/particle-emitters) · [Lighting](https://create.roblox.com/docs/environment/lighting) · [Audio objects](https://create.roblox.com/docs/audio/objects)
