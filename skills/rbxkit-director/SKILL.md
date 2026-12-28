---
name: rbxkit-director
description: "Roblox development for new or existing projects. Use for Studio, Luau, gameplay, debugging, multiplayer, UI, Blender, art, animation, performance and playtests. Consult relevant Fieldkit guides on demand."
---

# Roblox development

1. Find the authoritative project, existing instructions, target player, device and current behavior. Preserve unsynced edits. Translate feedback into observable changes to what a player notices, decides, does or feels. For unfamiliar APIs verify the current documentation and runtime context with rbxkit-studio. For design decisions use rbxkit-design. Skip steps unrelated to the request.
2. Use the project's vocabulary. Read only relevant expertise. For optional suggestions run `python -I scripts/route.py "describe the task"` from this skill. The [router](scripts/route.py) uses the [topic index](references/index.json). Follow additional disciplines whenever needed, in any order. Without Python, read `library/rbxkit-<topic>/GUIDE.md` or a sibling skill. A standalone entry can use this workflow alone. If the project already solves part of the request well, protect it with a regression test and leave it in place.
3. For changes that affect the first session, run a cold start when the project is playable. Follow the strongest visible cue without developer knowledge. Capture the first choice, action, outcome and recovery. View the actual frames. Listen to any changed audio. Trace a failure through input, client, server, persistence and presentation until the earliest wrong state. Keep observation separate from hypothesis.
4. Fix that cause in the owning source, including invalid input, interrupted transitions, cleanup and feedback. Rebuild safely. Repeat the same route and one adverse case. Compare before and after from the same device and camera. Check the weakest supported target against the existing frame and memory budgets. Resolve regressions and repeat. For audits alone report ranked findings with reproductions and implement only if authorized.
5. Deliver the diff, observed player outcome, reproducible evidence and remaining uncertainty. If you lack Studio, vision, audio or multiple clients, run available checks and name the missing observation. Do not invent play, user feedback or numbers. Keep releases and cloud writes separately authorized.

## Find the next decision

- Intent and evidence → design, playtest
- Project structure, APIs and debugging → studio, luau, profile
- Shared state and player trust → network, data, commerce, social
- Mechanics and progression → physics, combat, npc, quests, rounds, economy
- What players see, hear and control → ui, camera, effects, audio
- Content production → art, character, world
- Monitoring and recovery → release

Do not assume a genre, reward structure, art style or preferred stack. Let the request and the project supply those choices. For ambiguous creative work offer a small reversible comparison and judge it against the intended experience.
