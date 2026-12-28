---
name: rbxkit-data
description: "Implement or repair Roblox inventory transactions, DataStore saves, migrations and rejoin recovery. Use when a grant, purchase or unlock must survive retries."
---

# Durable inventory and progression

1. Trace the writer for each key. Diagram load → owned session → dirty → saving → released. If an existing profile library owns the session, use its mutation and release rules. Never mix direct writes into its keys. A missing record after a successful read may initialize. A failed read must block play or stay read-only, never save defaults over it.
2. Define a versioned, serializable profile. Use string keys, finite bounded numbers and dense arrays. Validate **stored** shape too. Preserve unknown fields on compatible upgrades and refuse a newer schema. Test migrations twice against a copied old record. Keep the player ID in per-user keys and account for associated user IDs and metadata on update.
3. For a single-key action, put the balance check, grant and deduplication marker in one pure transform. See [Inventory.luau](assets/Inventory.luau) for a bounded, ordered shop stream. Validate exact payload shape and finite integer range before indexing a catalog. Reject unknown keys as you iterate, stop at the field budget. Shallow copies still alias nested inventory. Copy each changed branch. Do not trust client prices, totals or a client-chosen next operation as proof of entitlement.
4. Decide concurrency. A per-key UpdateAsync transform can run again against a newer value. Recompute there without yielding, emitting effects, or modifying captured state. For session snapshots require a renewable owner token, expiry and fencing on **every** write. Stop on lease loss. Serialize overlapping autosaves and final save, stagger flushes and bound retries by budget and deadline. For cross-key trades require a durable recovery protocol. For the direct writer use [ShopStore.luau](assets/ShopStore.luau) and [storage and recovery](references/storage.md).
5. Validate a duplicate, gap, malformed request, two simultaneous spends, stale snapshot, timeout after commit, shutdown mid-save and rapid rejoin. Record which cases used a fake. Only exercise real stores in a separate authorized test experience. Use rbxkit-economy to verify price pacing and rbxkit-ui for pending and resync states.

**For a custom session writer** use [Lease.luau](assets/Lease.luau). Initialize an empty header only on validated creation or migration. In each transform read the latest header, sample trusted cross-server time as whole seconds and use a positive integer TTL in seconds, and acquire with a fresh nonce. Attach a snapshot to `commit(current, captured, now, ttl, release)` only if it returns a header. Nil cancels the whole write. Advance the local header from the durable result. A timeout freezes writes until reconciled. Exercise a delayed old save after renewal, expiry at equality and a stale release after takeover. For Robux receipts use rbxkit-commerce.

**Recovery invariant** — A repeated operation must yield one debit, one grant and one marker after reload. Two distinct valid operations need a separate product rule if accidental taps must collapse.

[Data stores](https://create.roblox.com/docs/cloud-services/data-stores) · [UpdateAsync semantics](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore#UpdateAsync) · [Client validation](https://create.roblox.com/docs/scripting/security/client-server-boundary)
