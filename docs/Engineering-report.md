# Fieldkit 0.2.0 engineering report

The product is a library of development skills. This version removes the previous place, its project mapping and game scripts. No game, genre selection, mandatory project structure, global prompt, training process or persistent agent service is included.

## Architecture and inventory

The [catalog](../README.md#explore-the-library) lists all 24 skills by responsibility. Each source directory has a short entrypoint and directly linked resources. The director offers optional topic lookup. The other 23 skills cover design, Studio and research, Luau, network security, data, combat, physics, NPCs, rounds, quests, economy, commerce, social interaction, world, art, characters, UI, camera, effects, audio, playtesting, profiling and release operations.

The same reviewed allowlist builds independent skills, the complete plugin and a compact library. The compact form renames specialist entrypoints to GUIDE.md under one discoverable director. It preserves every relative resource. Installation does not run game code, add hooks or modify permissions. There is no required server or runtime dependency for manual reading.

The eight Python tools are a topic router, a Rojo inspector, a lexical Luau source index, GLB and motion auditors, frame and WAV analyzers and an evidence checker. The 27 typed Luau modules are small reference implementations. They require integration with the target game's actual services, authority and state ownership. [Workflow handoffs](../WORKFLOWS.md) connect them without prescribing a game.

## Verification record

Run from the source tree with the [tested tools](Compatibility.md).

```sh
python -I verify.py --pairs --claude --rojo --blender blender
```

| Check | Local result |
|---|---|
| Entry discovery | 24/24 quick validations and 24 Claude plugin entries. The lean layout exposes a single SKILL.md with 23 complete guide folders. |
| Packaging | 26 ZIPs built twice with matching checksums on the same interpreter. Extracted entries matched the release. Tests exercised temporary home, project and portable installs, collision refusal and linked destinations. |
| Python | 20 tests passed across package integrity, tool routing, project scanning, evidence records, audio and frame analysis. |
| Code | StyLua and standard Luau analysis passed on the skill and test trees. Eight Lune suites passed. Rojo assembled 27 modules into a temporary model. |
| Simulation | 202 maze fixtures, 384 directed route graphs, 2,049 grid widths, projection and input checks, cancellation, combat, crowd scheduling, inventory migration, stale saves, timeout recovery, consent, receipts and dialogue. |
| Visual production | Blender imported the three-mesh, 164-triangle calibration asset and rejected a 100-triangle cap. Sculta checked 12 moving/frame pairs at 37 poses and rejected a narrowed opening. The seven-mesh assembly imported at 188 triangles. |
| Motion | Generated a synthetic rig in a disposable process. Checked pose sheet output, drift compensation, bad weights, incorrect binding, loop seam, root travel, stationary action and overwrite protection. |
| Discovery regression | All 23 authored [lookup probes](../benchmarks/routing.json) included their intended specialist in the first two results. This checks the local phrase index, not model reasoning or blind accuracy. |
| CLI smoke test | A lean project install and an explicit director request led Claude Code to audit_motion.py. It correctly used the plant interval, controller velocity and loop distinction for foot drift. No actual user clip was analyzed. In a second fresh install, an ordinary animation question also triggered the director without naming it. See the [test prompt](../benchmarks/README.md#lean-discovery-smoke-test) and [model caveat](Compatibility.md). |

The [hosted workflow](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/actions/runs/52203436440) passed on Ubuntu with Python 3.10 and Windows with Python 3.13. Lune passed independently on Ubuntu. A fresh public clone reproduced all local checks. Both direct bundle downloads matched the checked-in SHA-256 digests after retries for intermittent raw-content HTTP 503 errors.

## What changed after review

- Exact token-refill boundaries could reject an on-time input. Both rate checks now tolerate floating-point rounding and regression tests exercise sustained cadence.
- A queue called validation on rejected values. Closed, full and nil cases short-circuit. An unprintable cleanup error no longer prevents later cleanup.
- A fractional minimum could produce undersized grid cells. Width calculations round the minimum up. Progression summaries reject sparse observations before reporting percentiles.
- An implicit Sculta assertion accepted an obstructed sweep. Explicit numeric clearance and a negative geometry fixture now exercise the failure.

## Evidence limits

[Earlier paired tasks](../benchmarks/README.md) remain reproducible. Each inventory submission passed 35 runtime checks and each patrol submission passed 46. Analysis reported three errors only in the unaided inventory submission. These are versioned historical submissions, not a new randomized comparison of 0.2.0. They cannot support a general improvement factor.

The local evidence checker validates required channels, relative artifacts, basic headers, observations, thresholds and target identity. It cannot inspect meaning, verify authenticity, hear a mix or grant release permission. Actual project integration, player response, production saving, purchases, physical-device performance and cross-client behavior still require real evidence. The art in the README is a Blender illustration, not an in-engine screenshot.

## Delivery

[Install](../INSTALL.md) with the compact archive or the full toolchain. Implementation and packages were committed in [b50e639](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/commit/b50e639). See [history](https://github.com/Mister-Melik/Roblox-Skills-For-Opus-5.6/commits/main/) for subsequent documentation and fixes. [Next validation priorities](Roadmap.md) and [license status](../LICENSE) remain separate decisions.
