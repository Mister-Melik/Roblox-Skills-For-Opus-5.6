# Roblox Fieldkit 0.1.0 engineering report

Local review · 2026-12-27 · Windows · branch `toolkit/v0.1.0`

## Baseline and scope

The authenticated GitHub account owned the public repository [Mister-Melik/Roblox-Skills-For-Opus-5.6](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6). The title, owner's description and modeling preference matched the request. The similarly named workspace checkout pointed to another owner and was left untouched.

At inspection the complete history was ac633a1 and 453ddf3, both README-only. There was one remote branch, main, with no tags, release, license, issues, pull requests, repository rulesets, automation or source implementation. Work branched from 453ddf3 in a new clone. Main and the remote were left unchanged. The supplied spelling “Sculpta” was resolved to the locally installed Sculta engine. The original preference for procedural modeling was retained, with Blender as an additional inspection and motion path.

## Design

A skill is a self-contained folder. Names and activation descriptions remain cheap to discover. The body provides decision rules, failure modes and validation steps. Larger examples and references stay on disk until needed. The [catalog](../README.md) documents all twelve skills.

| Workflow | Implemented handoff |
|---|---|
| rbxkit-studio | Feature contract for source ownership, lifecycle, integration and rollback |
| rbxkit-luau | Typed cleanup scope with stale-completion checks and failing-cleanup isolation |
| rbxkit-combat | Server cadence, replay and state guard, damage eligibility and lag lab |
| rbxkit-data | Inventory transaction, migration decoder, injectable single-key writer and recovery guide |
| rbxkit-npc | Aggro, sight memory, leash, path-worker tickets and bounded backoff |
| rbxkit-world | Reproducible layout generator with reachability and geometry checks |
| rbxkit-art | Original Sculta assembly, Blender audit and character rig and clip procedure |
| rbxkit-effects | Client burst limiter, cue synchronization, lighting and sound review |
| rbxkit-ui | Responsive grid and interaction matrix for touch, keyboard and gamepad |
| rbxkit-economy | Carry-over, income changes and stalled progression simulation |
| rbxkit-profile | Regression procedure and normalized frame-time analyzer |
| rbxkit-release | Live operations decision record, exposure criteria and recovery drill |

The nine Luau modules and two Python helpers complement the workflows. Studio scripts in [Signal Yard](../demo/README.md) use shared modules directly. The plugin manifest and installer consume the same source, and the release allowlist excludes logs, local environments and raw benchmark code. Versioned packages contain no credentials, third-party binaries, hooks or auto-publish paths. A separate paid tier was deferred. See [research](Research.md), [cross-skill examples](../WORKFLOWS.md) and [roadmap](Roadmap.md).

## Verification and findings

- **Format and delivery.** Twelve quick validations passed. Claude Code's strict validator discovered twelve plugin entries. Four Python integration tests cover conflicting and linked destinations, previews, independent archive rebuilds, checksums, full installs for two clients, individual archive structure and frame summary error cases. The installer needs no runtime package dependency. PyYAML was installed only in an ignored validation environment.
- **Code.** The pure modules passed standard-platform analysis. Four Lune suites covered immutable updates, cleanup, schema migration and failure recovery, attack cadence, duplicate hits, path races, 202 layouts, 2,049 widths, burst limits and progression. A type issue with a frozen literal was fixed by typing the catalog before freezing it. Static checking also caught an insufficiently narrowed stored stack count.
- **Playtest.** Built the Rojo demo and played in local Studio. The empty wallet rejected a purchase. Three pulses funded one beacon. Replay left the server at zero charge and one beacon. Fixed a spawn property that imported at the origin, singular text and a landscape HUD that covered the play area. On the final simulated iPhone 7 landscape viewport of 666 × 374, the panel measured 234 × 124, all four text elements fit and the client agreed with server attributes. Restored the default viewport, stopped play and closed the scratch places. The simulator used automated pointer activation.
- **Art.** Sculta strict scene export and Blender import yielded three meshes, 164 triangles and a 1.44 m extent on each axis. The 300-triangle exercise budget passed. A 100-triangle run failed for the expected reason. This was a static GLB only.
- **Agents.** Both inventory submissions passed 35 runtime cases. The control had three strict errors and the assisted one had zero. Both patrol submissions passed 46 runtime cases and analysis. These two independent pairs cannot establish a general gain. A separate Claude Code project smoke test reported Opus 5.6 usage and identified the example path despite a CLI model-recognition warning. [Benchmarks](../benchmarks/README.md) preserve methods, raw submissions, findings and a local performance experiment.

## Installation and reproduction

From the full extracted package or source checkout run `python toolkit.py check`, then `python toolkit.py install --agent claude --project "../MyGame" --dry-run`. Supply a real existing project directory and repeat without the preview option. For Codex change the agent to codex. See [installation](../INSTALL.md) for manual copies and upgrade safety.

From source run `python verify.py --pairs --claude --rojo --blender blender` with the [documented prerequisites](Compatibility.md). This includes an expected diagnostic check for the historic unaided submission. Studio play and actual model calls remain separate. Run `python toolkit.py pack` to produce one full ZIP and twelve standalone ZIPs with hashes. The standalone archives use manual installation. Existing release folders are never replaced.

## Revision record

| Commit | Change |
|---|---|
| b9a0016 | Inventory, lifecycle and first test harness |
| 1dcaf85 | Combat, NPC and generation workflows |
| bb62955 | Seven additional workflows, art lab and playable demo |
| 7243c79 | Plugin, installation, packages and distribution tests |
| de10858 | Explicit active path-worker guard |
| 2584c1d | Matched task evidence, verifier and local performance lab |
| 6961159 | Tested storage adapter and migrations |

The documentation commit contains this report. Use `git log --oneline main..HEAD` to include the current commit. All commits are local. No remote branch, release, listing, sale or marketplace account was created.

## Limits and release decision

This is a local engineering review build. No production certification is implied. The original repository did not specify a license. [The notice](../LICENSE) does not grant redistribution rights. Prioritize two-client tests, real device coverage, isolated persistence rehearsal, animated imports, broader blinded comparisons and cross-platform packaging before external distribution. No live DataStore, production place, paid asset service or deployment was exercised. Automatic Codex activation and model portability beyond the recorded checks remain unverified.
