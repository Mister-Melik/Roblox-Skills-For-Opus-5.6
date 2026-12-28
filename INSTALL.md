# Install Roblox Fieldkit

Use **one** installation method per scope. A personal install is available to your local projects. A project install belongs to one working tree. Installation copies local text, scripts and example modules. It never changes models, permissions, hooks, game files, Studio plugins, project instructions or global configuration.

## Let Claude Code install it

Paste this into Claude Code for a personal install.

> Install Roblox Fieldkit from https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6 for my local Claude Code account. Inspect the source and existing skills first. Use the lean install described in INSTALL.md. Preserve existing files and settings. Verify the director and its character guide are readable. Do not change my game.

## Without Python

Unzip the **lean** download. Copy the entire `skills/rbxkit-director` folder, with its library, to `~/.claude/skills/` (Windows `%USERPROFILE%\.claude\skills\`). The resulting file is `~/.claude/skills/rbxkit-director/SKILL.md`. To limit it to a project, use that project's `.claude/skills/` instead. An individual specialist ZIP works the same way with its named folder. The individual director ZIP contains navigation alone. Choose the lean ZIP to include all specialists.

Start a fresh Claude Code session. Ask `/rbxkit-director Inspect the project structure and identify the owner of the behavior I want to change. Make no edits.` The agent can also select a skill automatically. Explicit invocation is the most reliable check. For [Claude Code scope and discovery](https://code.claude.com/docs/en/skills) consult the host documentation.

## From source or the full ZIP

Use Python 3.10+ from the directory containing toolkit.py. Only the standard library is required. On Windows use `py -3` if `python` is an app alias. Review the source or compare your ZIP with the release's SHA256SUMS before using it. A checksum detects corruption and cannot establish publisher identity.

```sh
python -I toolkit.py check
python -I toolkit.py install --agent claude --user --lean --dry-run
python -I toolkit.py install --agent claude --user --lean
```

Choose one alternative if it better matches your environment.

| Goal | Command from the toolkit root |
|---|---|
| One project, one discoverable skill | `python -I toolkit.py install --agent claude --project "../MyGame" --lean` |
| Every skill independently discoverable | `python -I toolkit.py install --agent claude --user` |
| Only selected skills | `python -I toolkit.py install --agent claude --project "../MyGame" --skill rbxkit-data --skill rbxkit-network` |
| Temporary Claude Code plugin | `claude --plugin-dir "/absolute/path/to/fieldkit"` |
| Codex project | `python -I toolkit.py install --agent codex --project "../MyGame" --lean` |
| Plain files for a different agent | `python -I toolkit.py install --agent portable --project "../MyGame" --lean` |

Replace the example project with an existing directory. Project installs write under `.claude/skills`, `.agents/skills` or `.fieldkit/skills` respectively. The full plugin uses `/roblox-fieldkit:rbxkit-director`. Individually installed specialists use names like `/rbxkit-data`. The lean layout has one discoverable entry and every specialist under `library/rbxkit-<topic>/GUIDE.md`. There are no separate slash commands in that layout.

## Other agents

Point a file-reading agent at the installed director's SKILL.md or a specialist directly. For a chat model without file access, run `python -I toolkit.py route "your Roblox task" --brief` from the full kit and paste the output. Attach only the referenced resources relevant to your task. The brief includes instructions and guide bodies, without access to your machine. A model, including Astra, needs its own tools and compatible host for direct editing. No adapter, Studio connection or model account is added by these files.

## Tools and upgrades

- To work in Studio connect a supported [Studio integration](https://create.roblox.com/docs/studio/mcp) separately. Confirm the exact place and mode. For visual feedback the agent must actually be able to retrieve and view captures. For audio review it must be able to listen. A missing capability should appear as an unverified check.
- The standalone guides explain their own optional tools. Luau examples use project-controlled imports. Blender audits require a disposable background process with trusted inputs. Sculta is optional. Run resource commands from the folder containing the relevant SKILL.md or GUIDE.md.
- The installer refuses an existing destination and checks all selected names before copying. It does not merge local edits. To upgrade, compare the incoming copy with the installed one, move the previous Fieldkit folders outside discovery into a backup, install the new version and retest. Never move unrelated skills. To undo, remove only the installed Fieldkit folders and restore your backup. Avoid mixing old standalone guides and the lean library.
- Installation and guide lookup send no telemetry. The installer makes no network requests. A connected agent and any external tools have their own permissions and data policies. Review LICENSE and NOTICE.md for terms.
