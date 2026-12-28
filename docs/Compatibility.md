# Compatibility and prerequisites

Windows checks on 2026-12-27. Results describe the tested path, not a guarantee for every host.

| Component | Verified | Boundary |
|---|---|---|
| [Agent Skills](https://agentskills.io/specification) | All 24 entrypoints passed the skill-creator quick validator. Local checks verify names, linked resources, cross-references and package inventory. | Each host has its own discovery and permission behavior. |
| [Claude Code](https://code.claude.com/docs/en/skills) 2.1.337 | Strict [plugin](https://code.claude.com/docs/en/plugins) validation returned 24 skills. A fresh project with the lean install resolved the character guide and used its contact analysis. | One test requested the director explicitly. A second selected it automatically. User-scope installation used a temporary home. No change to personal settings. |
| Claude model | The first smoke test reported claude-opus-5-6 in CLI usage. | The CLI also logged an unrecognized_model warning. The model identifier is self-reported. No comparison across Claude models. |
| [Codex](https://developers.openai.com/codex/skills/) | Source-to-install byte checks for .agents/skills. The archived pairs used explicit skill paths. | Automatic activation in a fresh session was not measured. |
| Portable | Plain Markdown, lean file copy, single-guide lookup and text brief tested offline. | Astra and other model hosts have no verified native adapter here. Use file access or a pasted brief. |
| Python 3.15.2 | CLI, ZIP comparison, offline tests and command failures on Windows. [Hosted checks](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/actions/runs/52203436440) passed on Ubuntu Python 3.10 and Windows Python 3.13. | [CI results](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/actions/workflows/validate.yml) identify any additional tested environments. |
| [Lune](https://github.com/lune-org/lune) 0.11.2, [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp) 1.71.0, [StyLua](https://github.com/JohnnyMorganz/StyLua) 2.7.0 | Eight Luau suites, standard-platform analysis of modules and tests, formatting. | Pure Luau tests do not execute engine services. |
| [Rojo](https://rojo.space/docs/v7/getting-started/installation/) 7.7.1 | Assembled all 27 ModuleScripts into a transient model and inspected XML inventory. | No live sync, template or game project needed. |
| [Sculta](https://github.com/devutilities/sculta-3d) 0.5.1, [Blender](https://www.blender.org/) 5.3.0 | CLI assemblies, GLB reimport, budgets, silhouette sheet and negative motion fixtures. Motion fixtures also tested in Blender 5.1.2. | No Roblox upload, avatar validation, studio rig playback or production art approval. |

## Reproduce locally

Install only the tools you need from the linked official channels. Prefer pinned project versions. Check which executable resolves from the checkout. Run `python -I toolkit.py check` to inspect the package, or `python -I verify.py` in the source checkout with Python, StyLua, luau-lsp and Lune. Add optional checks independently.

- `--pairs` replays the original task submissions, including their expected diagnostics.
- `--claude` calls local plugin validation, with no model request.
- `--rojo` generates a temporary module inventory and checks the result.
- `--blender "/path/to/blender"` also needs Sculta on PATH. Blender supplies bpy and its own interpreter. Use trusted assets in fresh disposable processes.

Studio and model calls are outside the automated harness. [Studio MCP](https://create.roblox.com/docs/studio/mcp) is a separate connection. Confirm the right instance, its capabilities and the edit/play context. Native Studio Assistant registration differs from installing host Agent Skills. Use isolated test experiences and synthetic records for persistence. A Studio client test, server simulation, two real clients, device simulator and physical phone provide different evidence. No credential, production key, live transaction or paid art service is required by these tests.
