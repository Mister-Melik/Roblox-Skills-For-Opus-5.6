# Roblox Fieldkit

Twelve project-installable Agent Skills for building and testing Roblox experiences. Start with the workflow that matches the bug or feature. Each skill includes a concrete artifact such as a Luau module, an import check, a test matrix or a release record.

**0.1.0 · Developer preview**

[Download all 12 skills](https://raw.githubusercontent.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/main/downloads/roblox-fieldkit-0.1.0/roblox-fieldkit-0.1.0.zip) · [Individual packages](downloads/roblox-fieldkit-0.1.0) · [Play Signal Yard in Studio](https://raw.githubusercontent.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/ed567e3/downloads/SignalYard-0.1.0.rbxl)

Extract the full skill ZIP before running the installer. For the playable demo, download the RBXL file, open it in Roblox Studio and press Play. The [relay model](downloads/relay.glb) is a separate modeling exercise.

![Relay crystal rendered from four angles](downloads/relay.png)

[Install](INSTALL.md) · [Workflows](WORKFLOWS.md) · [Demo](demo/README.md) · [Benchmark evidence](benchmarks/README.md) · [Compatibility](docs/Compatibility.md) · [Research](docs/Research.md)

## Try it in a game project

From this repository or the full extracted package, point the installer at an **existing** game project. Python 3.10+ is the intended baseline. The installer uses only the standard library.

```sh
python toolkit.py list
python toolkit.py check
python toolkit.py install --agent claude --project "../MyGame" --skill rbxkit-data --dry-run
python toolkit.py install --agent claude --project "../MyGame" --skill rbxkit-data
```

Omit the skill option for a fresh full install. Use `--agent codex` for a Codex project. Existing skill directories block the operation before copying. For manual installation, copy whole skill folders as described in [INSTALL.md](INSTALL.md).

Start Claude Code from the game project and try the following.

> /rbxkit-data Our shop occasionally charges twice after a timeout. Trace the existing writer. Preserve its ownership rules, reproduce the duplicate in a local test and show me what still needs a real rejoin.

For a session-only plugin, use `claude --plugin-dir "/absolute/path/to/Roblox-Skills-For-Opus-5.6"` and invoke `/roblox-fieldkit:rbxkit-data`. No Studio connection, hosting account or API key is needed to read the skills. Live work requires the appropriate tools and authorization.

## Choose a skill

| Skill | Use it for | Included resource |
|---|---|---|
| [rbxkit-studio](skills/rbxkit-studio/SKILL.md) | Architecture, source ownership and safe Studio iteration | Feature contract |
| [rbxkit-luau](skills/rbxkit-luau/SKILL.md) | Typed modules, yielding races and leaked connections | Lifetime scope with tickets and teardown |
| [rbxkit-combat](skills/rbxkit-combat/SKILL.md) | Multiplayer abilities, server checks and hit confirmation | Rate, cooldown and damage guards |
| [rbxkit-data](skills/rbxkit-data/SKILL.md) | Inventory, DataStores, migration and retry safety | Purchase transform, migration and retry adapter |
| [rbxkit-npc](skills/rbxkit-npc/SKILL.md) | Perception, leashing and asynchronous path recovery | Guard state and retry controller |
| [rbxkit-world](skills/rbxkit-world/SKILL.md) | Procedural layout, traversal and streaming | Seeded maze graph and independent connectivity test in source |
| [rbxkit-art](skills/rbxkit-art/SKILL.md) | Sculta modeling, Blender handoff, rigging and animation | Original relay model, mesh audit and posing lab |
| [rbxkit-effects](skills/rbxkit-effects/SKILL.md) | Hit feedback, particle overdraw, lighting and audio | Burst budget |
| [rbxkit-ui](skills/rbxkit-ui/SKILL.md) | Touch-first HUDs, shop state, focus and cross-input UX | Grid solver and device matrix |
| [rbxkit-economy](skills/rbxkit-economy/SKILL.md) | Reward pacing, sinks, stalls and unlocks | Offline progression calculator |
| [rbxkit-profile](skills/rbxkit-profile/SKILL.md) | Debugging, profiling and regression experiments | Frame-time CSV analyzer |
| [rbxkit-release](skills/rbxkit-release/SKILL.md) | Publishing readiness, live changes and recovery | Dry-run decision record |

## Run the examples

With [Lune](https://github.com/lune-org/lune) installed, run `lune run tests/state` to exercise purchase retries and stale callbacks. With [Rojo](https://rojo.space/docs/v7/getting-started/installation/) installed, build a disposable Studio place.

```sh
rojo build demo.project.json -o SignalYard.rbxl
```

Open the file locally in Studio, press Play, stand near the crystal, pulse three times and buy a beacon. The same modules installed by the skills power the server transaction and cue budget. The demo keeps state in memory and makes no cloud writes. For a modeling exercise, [export a relay with Sculta and check it in Blender](skills/rbxkit-art/references/relay.md).

## Evidence

Two small independent task pairs passed the same runtime checks with and without skills. Strict analysis found three type errors in the unaided inventory submission and none in the assisted submission. Both patrol submissions passed analysis. See [raw submissions, commands and limits](benchmarks/README.md). These observations do not establish a general productivity gain.

The full source verification command is `python verify.py --pairs --claude --rojo --blender blender` with the [listed tools](docs/Compatibility.md) installed. Use `python -I tests/test_tools.py` for packaging and frame analysis tests alone. Build local ZIPs with `python toolkit.py pack`. Outputs are written under dist and existing releases are preserved.

## Source layout

- `skills/` holds independent entrypoints, references, assets and scripts.
- `.claude-plugin/` exposes the same tree without duplicating content.
- `demo/` and `demo.project.json` are the playable integration example.
- `tests/` and `benchmarks/` contain local tests, challenge prompts and raw evidence.
- `toolkit.py` manages discovery, checks, project installation and packaging. `verify.py` exercises the source edition.
- `docs/` records research, compatibility, release practice and the engineering review.

[Contributing](CONTRIBUTING.md) · [Changes](CHANGELOG.md) · [Roadmap](docs/Roadmap.md) · [Engineering report](docs/Engineering-report.md) · [License status](LICENSE) · [Attribution](NOTICE.md)

The original repository specified “Sculpta.” This project targets the locally verified **Sculta** tool for procedural modeling and uses Blender for independent measurement, rigging and animation workflows. Distribution terms remain undecided. No marketplace listing or public release is part of this build.
