# Combine expertise around the user's project

Start with the requested result. Follow the evidence across disciplines. A handoff is a concrete artifact, measurement or invariant. Keep decisions with the smallest set of people or tools that can verify them. Any order, subset or combination is valid.

## While exploring

- **Unfamiliar project.** The Studio guide traces real source ownership, mappings and runtime differences. The Luau guide looks at types, yielding and lifetime. Preserve the existing public contract with a characterization test before changing an implementation.
- **New direction.** The design guide separates explicit goals from assumptions. Test competing interpretations with the smallest reversible comparison. Reuse the project's tools and aesthetic. No initial framework, world layout, economy, camera or progression model is assumed.
- **Unfamiliar engine behavior.** Verify the relevant API context, current release notes, availability and permissions. Try an isolated local probe. Record sufficient detail to distinguish documentation from observation.

## At a handoff

| Evidence | Who needs it | What to verify |
|---|---|---|
| Client event trace with IDs, times and revisions | network, combat, effects | One authoritative outcome even when predicted feedback is corrected |
| Existing save owner, migration and retry contract | data, commerce, economy | No grant on an uncertain write, one durable grant after retry |
| Timelines of animation contact, movement and input | character, physics, camera, audio | Motion reads at gameplay scale, feet stay planted and cancellation releases control |
| Route graph, collision and streamed instance lifetime | world, npc, quests | Reachable destinations in actual geometry and a recoverable interruption |
| Roster, consent and snapshot version | rounds, social, network | Stale actions cannot affect a new roster or a changed offer |
| Real viewport, input mode and projected subject size | ui, camera, art | Accessible controls and readable materials, poses and depth at the intended scale |
| First confusing frame, missed cue or stalled choice | playtest, design, profile | Repeatable observation and a measurable correction without a performance regression |
| Baseline, failed cases, version and rollback evidence | release | Missing evidence remains visible and deployment needs separate authorization |

## Local tools in the complete package

```sh
python -I toolkit.py route "trace a double charge after a timeout"
python -I toolkit.py doctor ../MyGame/default.project.json
python -I toolkit.py map ../MyGame/src --focus persistence
python -I toolkit.py review ../test-evidence/review.json --target my-sandbox --build my-revision --require persistence
```

The first command suggests guide locations based on English phrases. It cannot inspect the project or constrain the agent. The second examines Rojo declarations. The third locates likely call sites in Luau without executing source. Read the actual owner, tests and any live divergence. The last checks an existing local evidence record against a named target and revision. The record format ships with rbxkit-playtest. It does not capture, see, hear or approve anything.

## Reduce context cost

Open a guide only when its decision matters. Read references at the point of use. Keep raw logs, captures and large traces local. Hand off one observation, its reproduction and the next uncertain boundary. Narrow fixes can stop once verified. For large changes iterate over the relevant boundaries and rerun previously passing tests.
