# Compatibility and prerequisites

Recorded on Windows, 2026-12-27. Versions identify the test environment.

| Component | Evidence | Limits |
|---|---|---|
| [Agent Skills](https://agentskills.io/specification) | Lowercase folders, two-field YAML, relative resources. Twelve passed the skill-creator quick validator with PyYAML 6.0.5 | Discovery and execution policies vary |
| [Claude Code](https://code.claude.com/docs/en/skills) 2.1.337 | Strict [plugin](https://code.claude.com/docs/en/plugins) validation listed 12 namespaced skills. A project-folder run of rbxkit-data identified its example and gave retry guidance | One model smoke test. Plugin invocation tested structurally |
| [Claude Opus 5.6](https://platform.claude.com/docs/en/models/opus-5-6/overview) | Successful three-turn response with canonicalModel claude-opus-5-6 in first-party CLI usage | CLI also logged an unrecognized_model warning. Model identity is based on reported usage. Agent comparisons used Codex |
| [Codex](https://developers.openai.com/codex/skills/) | Installer populated .agents/skills and byte checks passed. Independent workers used explicit skill paths | Automatic selection in a fresh Codex project was not tested |
| Python 3.15.2 | Installer, packaging, CSV and verification tests | Python 3.10+ intended. No other OS or Python version tested |
| [Lune](https://github.com/lune-org/lune) 0.11.2, [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) 1.71.0, [StyLua](https://github.com/JohnnyMorganz/StyLua) 2.7.0 | Pure Luau suites, standard-platform analysis and formatting | No Roblox definitions. Studio scripts formatted, built and run outside standard-platform analysis |
| [Rojo](https://rojo.space/docs/v7/getting-started/installation/) 7.7.1, [Studio](https://create.roblox.com/docs/studio/setup) 0.751.0.7511605 | Local build, solo Play, server and client inspection, simulated iPhone 7 landscape | No physical phone, portrait, console, live or two-client test |
| [Sculta](https://github.com/devutilities/sculta-3d) 0.5.1, [Blender](https://www.blender.org/) 5.3.0 | Local CLI geometry, preview and GLB import audited in Blender | No cloud import, avatar certification or animated rig test. Sculta MCP inspection was available. The lab uses CLI |

## Setup by task

- Install only relevant tools from the linked official channels. Prefer project-managed versions. Check that every executable resolves from the project root. A version-manager shim without a pinned tool can fail. The installer performs no downloads or sign-in.
- Use a supported authenticated Claude Code or Codex session. The plugin adds no servers, shell hooks or unattended uploads. Review scripts before allowing execution. For [Studio MCP](https://create.roblox.com/docs/studio/mcp) enable the Studio server separately, connect the agent, enumerate places and select the correct sandbox. Native Studio Assistant skills have a different registration path.
- Core checks require Python, Lune, luau-lsp and StyLua on PATH. Run `python verify.py`. Add `--pairs` for archived submissions, `--claude` for manifest discovery, `--rojo` for the demo build and `--blender "/path/to/blender"` for both Sculta and Blender. No model call is made by verify.py.
- Blender supplies its own Python and bpy. The Sculta example needs no generation service. Importing to Roblox and publishing assets require appropriate account and target permissions.
- Use an isolated authorized test experience for real stores. Enabling Studio API access on a live experience can reach real data. The suites use no store keys. Open Cloud operations and live tests are separate permissioned steps. Keep credentials out of prompts and project files.
