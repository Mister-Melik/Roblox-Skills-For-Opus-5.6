# Contributing

Start with a failing task or a specific gap in an existing workflow. Prefer a small improvement to the current skill when trigger and artifact still match. New skills should represent a distinct decision that can be made independently.

## Change checklist

1. Name the user-visible failure, expected behavior, affected client and source of truth. Link current official documentation. Label assumptions, observed behavior and recommendations separately.
2. Use a matching lowercase rbxkit folder and name. Write the description as a single JSON-quoted YAML string. Include when to use it, the decision sequence, a failure case, security and performance tradeoffs, a concrete example, verification and a useful handoff.
3. Put substantial detail in one-hop references. Link every resource from SKILL.md and add it to FILES in toolkit.py. For a specialist, include its discovery vocabulary in the director's references/index.json and one reproducible lookup in benchmarks/routing.json. Keep game projects and creative presets outside this library. Avoid dependencies on a sibling folder or on the author's machine. Keep raw benchmarks out of packages.
4. Exercise the failure before and after. Test strict Luau, automation error paths and install conflict handling. Record unavailable environments. Use a disposable place, no live keys, uploads or publishing.
5. Run `python verify.py` and the applicable [optional checks](docs/Compatibility.md). Inspect the staged diff, licenses, attribution and ZIP contents. For new cross-client behavior document how to reproduce it.

## Local release procedure

Use semantic versions. A breaking installer, skill rename or removed contract changes major after 1.0. Use minor for compatible features and patch for fixes. Before 1.0 document incompatible changes explicitly. Update VERSION, plugin.json, README, CHANGELOG and support evidence together.

Recheck official docs on platform changes and each release. Repeat the provider validator, model smoke test if authorized, relevant Studio checks and selected benchmarks. Keep the original prompt and raw output when results change. Never silently edit an archived failure to pass an analyzer. Record the tool version and explain any expected diagnostic changes.

Build with `python toolkit.py pack` into an unused output directory. Verify SHA256SUMS, extract the full archive to a fresh location, check both discovery paths and compare both installation layouts and one standalone skill. Checksums detect accidental changes and do not authenticate a publisher. Retain the previous release for recovery. Creating a GitHub release, uploading files, changing licenses and publishing are separate decisions.
