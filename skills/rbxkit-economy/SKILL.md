---
name: rbxkit-economy
description: "Tune Roblox unlock pace, reward curves and currency sources and sinks. Use to model progression, identify grind or inflation and plan measurable balance changes."
---

# Progression and economy balance

1. Define one decision and a target band, such as minutes until the first meaningful upgrade. Describe who earns, the completed action that pays, optional sinks, failure cost and whether rewards compound. Label assumptions separately from player observations.
2. Use a server-owned ledger. Track source, sink and balance per currency in integer minor units. Keep rewards and deductions in the same profile transaction via rbxkit-data. Validate positive, bounded amounts, unlock prerequisites and duplicate grants. Never trust time played or completion from the client.
3. Build conservative, median and skilled scenarios using observed completion cadence or clearly marked assumptions. [Pace.luau](assets/Pace.luau) computes deterministic upgrade schedules with carry-over. Compare zero income, exact-price, repeated purchases and the last tier. A stalled player needs an achievable route, not a misleading average.
4. For randomness, simulate independent seeded players and report sample count, quantiles and censored runs. For compounding, measure time saved versus price. Include a player who skips optional spending. Keep simulations offline. If per-session net currency grows unchecked, test another useful sink or a flatter source curve one variable at a time.
5. Instrument confirmed economy events and a funnel from first action to first spend. Track failed attempts separately. Use bounded categories and no personal text. Check event counts against actual grants. Predefine stop conditions and reversal with rbxkit-release. Monitor retention and completion alongside revenue.

Example — “The second tool feels impossible.” Starting at zero with 5 coins every 30 seconds, a 12-coin tool leaves 3 after 90 seconds. With a 2-coin income boost, the next 24-coin tool arrives after three more rounds. Re-run without the boost and compare actual completion distributions.

[Economy events](https://create.roblox.com/docs/production/analytics/economy-events) · [Funnels](https://create.roblox.com/docs/production/analytics/funnel-events) · [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
