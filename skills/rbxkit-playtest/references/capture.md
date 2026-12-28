# Capture in Studio

## Establish the boundary

Confirm the place and Edit state before play. If a Studio integration is available enumerate its current capabilities, select the verified instance, and use its actual play, input, screenshot, output and stop operations. Otherwise use [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes) when available. Source access alone supports a static review. Keep the baseline, test profile and current device settings recoverable.

## Record a route someone else can repeat

| Stop | Observe at native scale | Failure to probe |
|---|---|---|
| First controllable frame | Which landmark or control wins attention, contrast against sky and ground, camera continuity from loading | Slow stream, turn 180°, hide HUD |
| First interaction | Where the cue sits relative to thumb, prompt, reticle, feet and subject | Switch input while focused, press twice, lose range |
| Rejection and reward | Separate immediate input response, confirmed result and persistent state. Read amounts and location of the next action | Delay or deny confirmation, close view mid-response |
| Busy encounter | Watch the full motion at normal speed, then inspect contact, recovery and destination frames. Listen for masking | Occlusion, crowded VFX, muted device, reduced shake |
| Second cycle | Compare restored camera, focus, cooldowns, music layers, active connections and frame times | Death, respawn, rejoin, late join, second client |

Capture client view without selection adornments. Attach viewport dimensions, input, graphics level, build, session type and timestamps. Compare at the same pose and crop. If possible use an independent fresh run. Confirm server truth and both perspectives for shared outcomes. Report simulated touch, position overrides and single-client results separately. Do not record private chat, player IDs, voice or unrelated desktop audio.

## Diagnose from evidence

“Players ignore the exit” is a hypothesis. Example observation — in the phone frame the quest banner covers the only exit sign and a glowing vendor remains centered. Put the sign back in view. Compare the same spawn before increasing its brightness. Check long localization and an empty quest log. For subjective issues ask an uncoached tester what they thought would happen, then compare their first action. A shorter session can indicate faster success or an earlier quit.

Stop the owned playtest and restore simulations on exit, including when the route fails. Save only requested changes to the authoritative source. See [device and multi-client simulation](https://create.roblox.com/docs/studio/testing-modes) and [funnel events](https://create.roblox.com/docs/production/analytics/funnel-events).
