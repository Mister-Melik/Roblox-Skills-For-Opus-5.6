# One key, one writer model

The sample assumes a validated profile, positive safe operation numbers and a server-authorized shop. Bind the player from OnServerEvent, enforce a per-player budget, range and current shop eligibility before calling it. Queue one in-flight intent per user. A retry must reuse its sequence and body. A duplicate only means the sequence was consumed. Resync from authoritative state, never claim that this particular payload won.

For a **direct update** integration use ShopStore.purchase with the existing store bound by a server script. The sample decoder accepts a v0 fixture with balance and items, or a v1 record with coins, last and items. Both permit only tonic and beacon stacks. Additional top-level fields are retained and must be validated by the owning system before use. Adapt schema, configured limits and migration before connecting an existing game. A successful callback with nil old value can initialize, but the sample starting balance cannot fund a purchase.

```luau
-- Supply an isolated store, required modules, server-authenticated player
-- and the validated, authorized request. Reserve this user's worker first.
local function update(key, transform)
    local committed = store:UpdateAsync(key, transform)
    return committed
end
local saved, status = ShopStore.purchase(update, Inventory.buy, player.UserId, request)
```

Check status after the call. Only "committed" is a new success. A malformed, duplicate, incompatible or unaffordable operation cancels the update and maps to "resync". A service exception returns "unknown". The example has no automatic retry loop. Choose a budget based on the host and never silently retry with a new ID.

A cancelled write (nil) needs a resync. A thrown error is ambiguous. Reconcile using an uncached read or a bounded retry of the same operation. Never grant a second reward in response to a retry. A later read may include other operations. Use durable per-operation outcomes if exact attribution matters. Budget reads and writes together, coalesce high-frequency play through the existing session owner instead of writing per hit. Do not use this example for developer-product receipts.

For **session ownership**, acquire with UpdateAsync only if unlocked or expired, record a fresh session nonce and increasing generation. Renew well before expiry using server time and a safety margin. Check nonce, generation and expiry in each transform. Freeze new grants before losing ownership. Save and clear ownership conditionally in the same update. Never unconditionally clear a key on leave. Track a dirty generation so a completing save cannot mark newer changes clean. Bound shutdown draining via BindToClose and coordinate with PlayerRemoving.

For migrations, snapshot recovery data with authorization, canary old and new readers, keep one previous reader compatible, and test rollback against newly written records. Rolling back code cannot undo writes. Test two mock writers racing against the same base and a late release arriving after reacquisition.
