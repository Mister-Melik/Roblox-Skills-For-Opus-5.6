---
name: rbxkit-effects
description: "Implement Roblox hit feedback, particle bursts, sound cues and scene lighting. Use for muddy combat, excessive overdraw, duplicate effects or inaccessible cues."
---

# Readable VFX, sound and lighting

1. Define the event and the readable silhouette first. For a charged attack distinguish anticipation, release, hit and recovery by shape and timing. Establish key direction, shadow readability, exposure and atmosphere in a neutral reference shot. Check silhouette against both bright sky and dark ground before adding bloom.
2. Source an accepted event from rbxkit-combat. The server selects a cue ID and bounded geometry, each client resolves an allowlisted local preset. Never relay arbitrary asset IDs, counts or effect hierarchies. Predict only reversible cues and join predicted and confirmed events by cast ID.
3. Place bursts on an Attachment oriented to the surface normal. Keep ParticleEmitter.Enabled off for manual Emit. Define lifetime, speed, spread, size and transparency across age. Retire after the longest lifetime including trails or audio. With pooling, clear old particles on reuse and cancel stale retirement callbacks. [Burst.luau](assets/Burst.luau) limits accepted particles per fixed window. Use one budget per client across emitters.
4. For spatial audio check the authorized asset, AudioPlayer to AudioEmitter wiring, matching listener and output route. Test attenuation at near and far ranges. Separate local UI sounds from world cues. Cap concurrent voices and inspect the recorded result. An asset loading or a play call alone cannot prove audibility.
5. Compare the same encounter at low and high quality. Reduce translucent screen coverage and burst overlap before shaving triangles. Preserve telegraph shape and timing under load with a static cue or label. Support reduced flash and motion. Measure frame spikes with rbxkit-profile and repeat after 100 events to verify cleanup.

Example — “Six hits obscure the boss wind-up.” Reserve the warning outline independently of cosmetics. Allocate a shared 40-particle window, request 12 per hit, and log granted counts and the worst frame. Treat 40 as an experiment, not an engine limit.

[Particles](https://create.roblox.com/docs/effects/particle-emitters) · [Lighting](https://create.roblox.com/docs/environment/lighting) · [Audio objects](https://create.roblox.com/docs/audio/objects)
