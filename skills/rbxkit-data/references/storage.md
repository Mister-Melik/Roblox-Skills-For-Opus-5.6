# One key, one writer model

The sample assumes a validated profile, positive safe operation numbers and a server-authorized shop. Bind the player from OnServerEvent, enforce a per-player budget, range and current shop eligibility before calling it. Queue one in-flight intent per user. A retry must reuse its sequence and body. A duplicate only means the sequence was consumed. Resync from authoritative state, never claim that this particular payload won.

For a **direct update** integration, capture a detached request once. Inject a decoder that validates every stored field, rejects corrupt or future records and migrates without mutating its input. A successful callback with nil old value can create the first record. Retain associated IDs and metadata. Sketch inside a server script with store, decode, userId and Inventory supplied by the caller.

```luau
local key = "player/" .. tostring(userId)
local ok, saved = pcall(function()
    return store:UpdateAsync(key, function(old, info)
        local profile = decode(old)
        if not profile then return nil end
        local nextProfile, status = Inventory.buy(profile, request)
        if status ~= "ok" then return nil end
        local ids = if info then table.clone(info:GetUserIds()) else {}
        if not table.find(ids, userId) then table.insert(ids, userId) end
        return nextProfile, ids, if info then info:GetMetadata() else {}
    end)
end)
```

A cancelled write (nil) needs a resync. A thrown error is ambiguous. Reconcile using an uncached read or a bounded retry of the same operation. Never grant a second reward in response to a retry. A later read may include other operations. Use durable per-operation outcomes if exact attribution matters. Budget reads and writes together, coalesce high-frequency play through the existing session owner instead of writing per hit. Do not use this example for developer-product receipts.

For **session ownership**, acquire with UpdateAsync only if unlocked or expired, record a fresh session nonce and increasing generation. Renew well before expiry using server time and a safety margin. Check nonce, generation and expiry in each transform. Freeze new grants before losing ownership. Save and clear ownership conditionally in the same update. Never unconditionally clear a key on leave. Track a dirty generation so a completing save cannot mark newer changes clean. Bound shutdown draining via BindToClose and coordinate with PlayerRemoving.

For migrations, snapshot recovery data with authorization, canary old and new readers, keep one previous reader compatible, and test rollback against newly written records. Rolling back code cannot undo writes. Test two mock writers racing against the same base and a late release arriving after reacquisition.
