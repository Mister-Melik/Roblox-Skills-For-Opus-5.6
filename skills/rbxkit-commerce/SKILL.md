---
name: rbxkit-commerce
description: "Handle Roblox Robux developer products, receipt retries, pass entitlements, paid random item policy and player-safe purchase UX."
---

# Purchase integrity and player trust

1. Identify the entitlement. A pass calls for a server ownership check, with a pending state when the lookup fails. Repeatable products need durable receipt fulfillment. Display platform pricing and exactly what changes before purchase. Preserve play on cancellation. Deduplicate pending prompts. Never grant from a client message or prompt completion event.
2. Audit the server's existing receipt routes. Match each product to one owner, including retired IDs. Check engine availability. [BindReceiptHandler](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService#BindReceiptHandler) can claim specific IDs or catch unclaimed products before [ProcessReceipt](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService#ProcessReceipt). Return the matching enum family. Keep unresolved grants pending.
3. For a coin wallet use [Receipt.apply](assets/Receipt.luau) inside the existing single-key writer from rbxkit-data. Validate stored wallet shape and catalog first. Key by the receipt's player and deduplicate by PurchaseId. A candidate needs a durable write of wallet plus marker. A recorded result still needs proof from committed state. Verify the durable player, product and purchase ID before returning ReceiptDecision.Processed or ProductPurchaseDecision.PurchaseGranted as appropriate. A timeout, conflict, unknown product or full ledger needs NotProcessedYet and investigation. A canceled transform alone proves nothing. Monitor serialized size before capacity and plan migration while retaining deduplication history.
4. For paid randomness, including purchasable currency, check PolicyService per player. Enforce restrictions server-side. On lookup failure withhold the restricted path. Show every possible outcome with current numeric odds before spending, including luck or pity changes. Check paid-item trading eligibility for both sides. Offer a deterministic alternative.
5. Use fake receipts and stores. Deliver two distinct purchases out of order, a duplicate concurrently, a timeout after commit and a replay on another server. Compare committed balances and marker counts. Test unavailable policies, double taps, cancellation and a retired ID. Record unresolved cases without personal identifiers. No real purchases during testing.

[Developer products](https://create.roblox.com/docs/production/monetization/developer-products) · [Passes](https://create.roblox.com/docs/production/monetization/passes) · [Paid random items](https://create.roblox.com/docs/production/monetization/paid-random-items)
