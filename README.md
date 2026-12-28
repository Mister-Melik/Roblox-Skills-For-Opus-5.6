# Roblox Fieldkit

**Professional Roblox development skills for Claude Code and other coding agents.** Start with your own idea or an existing project. Fieldkit helps the agent research APIs, trace working code, build changes, inspect the result in Studio and catch regressions.

[![Verify Fieldkit](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/actions/workflows/validate.yml/badge.svg)](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/actions/workflows/validate.yml)
**v0.2.0** · [Lean ZIP](https://raw.githubusercontent.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/refs/heads/main/downloads/roblox-fieldkit-0.2.0/roblox-fieldkit-lean-0.2.0.zip) · [Full toolkit](https://raw.githubusercontent.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/refs/heads/main/downloads/roblox-fieldkit-0.2.0/roblox-fieldkit-0.2.0.zip) · [All files and checksums](downloads/roblox-fieldkit-0.2.0) · [Test results](docs/Engineering-report.md)

## Ask Claude Code to install it

```text
Install Roblox Fieldkit from https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6
for my local Claude Code account. Review INSTALL.md and use the lean install.
Preserve existing skills and settings. Confirm the director can find its
specialist guides. Leave my game files untouched.
```

The lean install exposes **one skill** with **23 specialist guides** on demand. The full install exposes all 24 independently. Both include the same 27 Luau modules and eight Python tools. No game templates, genre presets, hooks, telemetry or required background service.

**Prefer a manual install?** Extract the lean ZIP and copy `skills/rbxkit-director` to `~/.claude/skills/`. Start a fresh session and use `/rbxkit-director` with your own request. [Project installs, Codex, plugins and other models](INSTALL.md)

## What changes in a working session?

| Ask your agent | Evidence to expect |
|---|---|
| “Preserve our inventory API and fix the double charge.” | The existing write path by file and line, a lost-acknowledgement reproduction, one durable grant and a retry test |
| “Why do the feet slide when this animation loops?” | A [Blender contact check](skills/rbxkit-character/references/contact.md) that accounts for controller travel, a pose sheet and a separate seam test |
| “Check whether a first-time player can tell what to do.” | Actual player-view captures, the first mismatch between cue and action, a focused correction and a matched retest |
| “Keep the visual detail and fix the hitch.” | A profile separating rendering, simulation and scripts, frame-time percentiles, longest continuous stall and a check that the intended look survived |

The agent needs access to the relevant source and tools. Screenshots require a capture and vision path. Sound quality requires listening. [Studio access](https://create.roblox.com/docs/studio/mcp) is configured separately. A missing observation should be reported as unverified.

## Explore the library

| Discipline | Guides | What comes with them |
|---|---|---|
| Direction and discovery | [Director](skills/rbxkit-director/SKILL.md) · [Design](skills/rbxkit-design/SKILL.md) · [Studio](skills/rbxkit-studio/SKILL.md) | On-demand topic lookup, creative critique, API research, Rojo mapping check and Luau source index |
| Engineering | [Luau](skills/rbxkit-luau/SKILL.md) · [Networking](skills/rbxkit-network/SKILL.md) · [Data](skills/rbxkit-data/SKILL.md) | Lifetime management, queues, security review, snapshot reconciliation, migrations and fenced writes |
| Play and simulation | [Combat](skills/rbxkit-combat/SKILL.md) · [Physics](skills/rbxkit-physics/SKILL.md) · [NPCs](skills/rbxkit-npc/SKILL.md) · [Rounds](skills/rbxkit-rounds/SKILL.md) | Hit windows, projectile sweeps, suspension math, path budgets, matchmaking and stale round rejection |
| Systems and trust | [Quests](skills/rbxkit-quests/SKILL.md) · [Economy](skills/rbxkit-economy/SKILL.md) · [Commerce](skills/rbxkit-commerce/SKILL.md) · [Social](skills/rbxkit-social/SKILL.md) | Dialogue graph checks, crafting, survival, progression distributions, receipts, player permissions and agreement revisions |
| World and character | [World](skills/rbxkit-world/SKILL.md) · [Art](skills/rbxkit-art/SKILL.md) · [Character](skills/rbxkit-character/SKILL.md) | Procedural reachability, terrain, moving environments, Sculta clearance tests, materials, Blender mesh and rig audits, animation markers |
| Player experience | [UI and input](skills/rbxkit-ui/SKILL.md) · [Camera](skills/rbxkit-camera/SKILL.md) · [Effects](skills/rbxkit-effects/SKILL.md) · [Audio](skills/rbxkit-audio/SKILL.md) | Clipping checks, framing, focus, lighting, event reconciliation, sound design and PCM analysis |
| Quality and operations | [Playtest](skills/rbxkit-playtest/SKILL.md) · [Profile](skills/rbxkit-profile/SKILL.md) · [Release](skills/rbxkit-release/SKILL.md) | First-session review, evidence checker, stall measurements, analytics, rollout and recovery |

[How the skills work together](WORKFLOWS.md) · [Compatibility](docs/Compatibility.md) · [Research](docs/Research.md)

![Original Blender lighting study with warm sails, a layered coastline and cool sea haze](docs/images/material-study.png)

*An original Blender study in silhouette, depth and material contrast. This illustration appears only in the documentation. Your project sets the art direction.*

## Try the tools

From the full ZIP or a source checkout, use Python 3.10+ with the standard library. Replace the project path with your source directory.

```sh
python -I toolkit.py check
python -I toolkit.py route "preserve the existing dialogue state after a reconnect" --brief
python -I toolkit.py map ../MyGame/src --focus persistence
python -I toolkit.py install --agent claude --user --lean
```

The source edition includes [repeatable evaluations](benchmarks/README.md) and [tests](tests). Run `python -I verify.py` with Lune, StyLua and luau-lsp available. Add `--claude --pairs --rojo --blender blender` for local plugin discovery, archived task comparisons, Rojo and the Sculta/Blender labs.

Fieldkit supplies instructions and tools to a host agent. It does not train model weights. Current tests cover specific workflows and make no claim about a universal improvement multiplier.

[Changes](CHANGELOG.md) · [Contribute](CONTRIBUTING.md) · [Roadmap](docs/Roadmap.md) · [Attribution](NOTICE.md) · [License status](LICENSE)

**Rights** · The repository owner has not granted an open-source or commercial redistribution license. Review the notice before reuse.
