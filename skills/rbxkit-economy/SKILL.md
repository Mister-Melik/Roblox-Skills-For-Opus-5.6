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

**Check who misses the target.** Feed equal-length, dense arrays of net currency deltas to [Yields.measure(price, initial, rounds, runs)](assets/Yields.luau). Include failed rounds as zero and milestone costs as negatives. Keep the same seeds when changing prices. The nearest-rank p50 and p90 include players still short at the horizon. A nil percentile exceeds the observation window. Report the stalled fraction and show one stalled trace. Avoid padding real player dropouts as zero-income rounds. Report those separately. For paid items follow rbxkit-commerce.

[Economy events](https://create.roblox.com/docs/production/analytics/economy-events) · [Funnels](https://create.roblox.com/docs/production/analytics/funnel-events) · [Data stores](https://create.roblox.com/docs/cloud-services/data-stores)
