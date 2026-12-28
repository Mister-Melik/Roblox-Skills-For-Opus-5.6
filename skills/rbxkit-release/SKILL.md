---
name: rbxkit-release
description: "Prepare a Roblox publish, staged rollout, balance change or rollback. Check target identity, data compatibility and release evidence before requesting any live action."
---

# Release and live operations review

1. Establish the exact owner, universe, place and intended audience. Separate test and production experiences. Record current version, source revision, linked assets and configuration snapshot. Check current Creator Hub eligibility, audience, content maturity, device support and team permissions. A successful Studio test does not grant shipping permission.
2. Trace every persistent change with rbxkit-data. Can old servers read new records during rollout and rollback? Deploy compatible readers before writers. For an incompatible change require migration rehearsal, recovery evidence and a named operator. Never test live keys from Studio. Use server-controlled, bounded config with a safe default for reversible changes.
3. Use the [release record](assets/release.md). Attach actual results from rbxkit-profile and rbxkit-ui, including join, rejoin, two clients, low-memory behavior and loss of services. Record a baseline for errors, save failures and funnel completion. Define a monitoring window, minimum sample, stop threshold and owner before exposing a cohort.
4. Default to a dry run. Present the diff, target, exposure, cost and rollback. Only perform the authorized action on the confirmed target. For automation verify the current endpoint and least privileges, keep secrets outside files and logs, stop on denied access and reconcile uncertain writes before retrying. This skill contains no uploader.
5. After authorized deployment verify the actual running version in a fresh session and watch old-server coexistence. Compare against baseline and halt expansion on breaches. Disable the feature or follow the rehearsed version recovery procedure. Restoring a place version alone does not reverse writes or automatically roll clients back. Verify the recovered build and data before resuming.

For event design, cohort analysis and old-server recovery use the [measurement and operations guide](references/operations.md). Link the requested version to observed artifacts. For a local review with rbxkit-playtest require evidence for every channel affected by the change.

Example — “Double the weekend reward.” Simulate source and sink deltas with rbxkit-economy. Bind start and end to server time, test missing config, repeated delivery, reconnect and an old server. Dry-run rollback to the normal multiplier. If grants already happened, reconcile separately.

[Publishing](https://create.roblox.com/docs/production/publishing/publish-experiences-and-places) · [Version history](https://create.roblox.com/docs/projects/version-history) · [Economy analytics](https://create.roblox.com/docs/production/analytics/economy-events)
