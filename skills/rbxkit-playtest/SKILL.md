---
name: rbxkit-playtest
description: "Audit Roblox onboarding, player enjoyment, core loops and game quality through Studio play, screenshots, listening, failure cases and measured retests."
---

# Play the cold start, then try to break it

1. Choose a player and a promise. Express the loop as a verb, a readable consequence, a changing decision and a reason to repeat. Write a falsifiable prediction e.g. “From spawn a new player can reach the first lift without reading chat or opening settings.” Define a pass threshold before measuring. Do not invent a persona's feelings.
2. Run the existing build in the intended sandbox. Start with clean test state, normal camera, no admin tools and no walkthrough. Record time to first visible goal, first intentional input, first meaningful change, first failure and next attempt. Include dead time. Follow what is visible even if source code reveals a shortcut. A scripted route verifies mechanics. Reserve claims about real novice behavior for observed, consented sessions.
3. Follow the [capture protocol](references/capture.md). Actually open the images or video, and play relevant sounds. At each stop name the strongest visible cue, the action you predicted, what happened and the first mismatch. Use one concrete frame detail or audible event per finding. Do not grade a screenshot from its filename, hierarchy or pixel count.
4. Rank by player cost. Fix data loss, blocked progress and agency before delayed feedback, legibility and decoration. For each high-impact issue identify the owning system, a minimal change and a counterexample that could disprove your diagnosis. Use rbxkit-studio for drift, rbxkit-ui for safe areas and rbxkit-profile for spikes.
5. Re-run the exact route from fresh state, then break it once on purpose. Compare same viewpoint, graphics, inputs, load and audio gain. Include another form factor when layout changes. Verify the next choice became clearer without removing challenge or increasing frame cost beyond budget. Iterate on regressions. Record what still needs a person, device or second client.

For a repeatable review copy the [record](assets/review.json), then run `python -I scripts/review.py path/to/review.json --target local-demo --build rev2` from this folder. The [checker](scripts/review.py) tests evidence consistency only. Use local relative files, no account details. Change the example IDs, metrics and filenames. Include every relevant channel using `--require audio` or `--require multiplayer`. State omitted channels and the reason separately.
