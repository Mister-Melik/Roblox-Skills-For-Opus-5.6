# Defensive review of a Roblox change

Start with the server effect and trace every inbound path. For an audit record the file, function, caller, validation, costly work, yield points, commit and response audience. Include shared handlers reached from multiple remotes, prompts, detectors, touch signals, physics ownership, chat commands, plugin code and cloud integrations. Treat client-visible code and replicated values as public. Keep credentials and privileged operations in an appropriate protected server or external environment.

## Review each boundary

| Boundary | Required control | Evidence |
| --- | --- | --- |
| Identity | Bind the engine-supplied sender. Resolve role, ownership, team, live session and entitlement on the server. Recheck after a yield. | An unauthorized request changes no state and starts no expensive work. |
| Shape | Specify arity, types, bounded integer and finite vector components, allowed keys, valid UTF-8, byte limits, nesting and array density. Stop at the field budget. Accept only allowlisted asset and action IDs. | Malformed fixture inputs produce a defined rejection, no exception and no durable write. |
| World | Resolve a trusted target from a server registry. Verify ancestry, life, equipped state, range, obstruction and movement authority. Independently validate interaction time. Client-owned physics and a prompt trigger alone cannot prove eligibility. | Changing or removing the target before resolution cancels the effect. |
| Cost | Budget per sender, per expensive operation and across the server. Bound queued and concurrent work. Charge before spatial queries, pathfinding, storage, logs or broadcasts. Clean up per-session state. | Instrument counters for admitted, dropped, queried and sent work. An offline burst stays within the design cap. |
| Replay | Use a connection epoch, monotone sequence and server-generated outcome. Reconcile a stale prediction from state. Keep durable grant IDs separate from transport sequence. | Repetition yields one authorized effect. A delayed old session cannot mutate a new one. |
| Data | Validate stored shape and size. Commit the effect and deduplication marker together. Refuse defaults after a failed read. Scope writes by authenticated player. | Fake-store race, timeout and reconnect preserve balance and ownership invariants. |
| Outputs | Construct an allowlisted response from server values. Restrict audience, filter user text through the appropriate Roblox service, and cap repeat notifications. | A bystander's view excludes private fields. Logs contain bounded reason codes, never payloads or secrets. |
| Dependencies | Review source, permissions and provenance before running imported models, plugins, packages or HTTP helpers. Reject dynamic module IDs and paths derived from untrusted requests. | Record the reviewed version and permitted destinations. No unreviewed script runs during inspection. |

## Close each finding

Use local fixtures, fake services or a disposable authorized test place. Keep production data and purchases out of tests. Capture the failing invariant before the fix, then run the same check and a valid neighboring action afterward. Record the affected scope, smallest patch, evidence, unresolved assumptions and rollback. A successful static check cannot demonstrate replicated behavior.

[Client-server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary) · [Network ownership](https://create.roblox.com/docs/physics/network-ownership) · [Data stores](https://create.roblox.com/docs/cloud-services/data-stores) · [Text filtering](https://create.roblox.com/docs/ui/text-filtering)
