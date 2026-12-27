# Local installation

For a standalone ZIP, copy the one folder inside skills into your project's .claude/skills or .agents/skills directory. The following commands apply to the full toolkit.

Unpack to a fresh folder. Use Python 3.10 or newer for the installer. Run from the folder with toolkit.py. Replace the example path with an existing game project directory.

```sh
python toolkit.py list
python toolkit.py check
python toolkit.py install --agent claude --project "../MyGame" --dry-run
python toolkit.py install --agent claude --project "../MyGame"
```

For Codex use `--agent codex`. To select individual skills append one or more `--skill rbxkit-data` arguments. Claude Code receives `.claude/skills/`, Codex receives `.agents/skills/`. Project installs are visible to anyone who gets the project files. Review licensing before sharing. Start a fresh session at the project root. Try `/rbxkit-data` in Claude Code or `$rbxkit-data` in Codex and ask for a lost-response test.

For a single-skill archive or a manual install copy each chosen **whole folder** under skills, including SKILL.md and its resources, into the corresponding discovery directory. No Python is needed to read a skill. Single-skill archives support manual installation only. Optional companion skills are named for handoff, never loaded as dependencies.

The complete archive also contains a Claude Code plugin manifest. From another project test it for one session with `claude --plugin-dir "/path/to/unpacked-folder"`. Use the namespaced command `/roblox-fieldkit:rbxkit-data`. Choose either plugin or folder discovery in a given project to avoid duplicate entries.

The installer previews paths, refuses existing destinations and never edits configuration or installs MCP servers. For an update compare installed folders with the old package, preserve local edits, move the selected folders to a backup outside discovery and reinstall. To uninstall move only the installed rbxkit folders out of discovery and restart. For a session-only plugin omit the flag next time.

Tools are optional per task. Luau examples run under the host project or a local test runner, Blender audit needs Blender, and the modeling lab needs Sculta. Inspect scripts first. Live Studio operations need an authenticated Studio session with the intended place open and a supported connection. No credentials belong in skill files. No cloud privileges are needed for installation.
