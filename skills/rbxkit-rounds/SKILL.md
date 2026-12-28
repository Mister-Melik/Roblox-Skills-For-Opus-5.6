---
name: rbxkit-rounds
description: "Design Roblox lobby queues, matchmaking, teleport recovery, roster readiness, round deadlines, spectator joins and rematches. Diagnose split parties or duplicate payouts."
---

# Separate assignment, arrival and participation

Write down the first playable action, eligibility rule, roster lock, tie policy, leave policy and where a failed transition returns the player. A player waiting alone needs status, a way out and a useful fallback. Keep a same-server round local when the experience permits.

## Crossing servers

1. Give each queued party a ticket ID, immutable membership revision, enqueue time and expiry. Validate players server-side. Keep parties together within capacity, widen skill bands with wait time and bound waiting. Cancel stale tickets on roster changes.
2. Treat [MemoryStore queue](https://create.roblox.com/docs/cloud-services/memory-stores/queue) reads as temporary. A read batch can reappear after the invisibility timeout. Conditionally claim each ticket under a match ID and lease. Reject competing claims, release partial claims on failure, and reconcile expired ones. Before removing a batch by read ID, account for **every** ticket, including unmatched ones. Bound retries and expiry.
3. Persist a short-lived authoritative assignment containing roster, destination and expiry. On the source server use [TeleportAsync](https://create.roblox.com/docs/projects/teleport) with protected calls. Track immediate errors and TeleportInitFailed separately by player and current attempt. Ignore stale callbacks. Retry a transient failure only for a still-present, assigned player, with bounded backoff toward the same destination.
4. On arrival, validate server-side assignment, user, destination and expiry. Use teleport data only as a lookup hint. Keep reserved-server credentials private. Record arrivals idempotently. Reconcile partial parties at a defined deadline. Release missing seats and offer recovery to those left behind. Never infer arrival from departure.

## Running the round

Use [Round.luau](assets/Round.luau) for a local deadline policy. Call `Round.new(minimum, countdownSeconds, durationSeconds)` and `step(now, eligibleCount)` from one server owner on roster changes and timer ticks. Count only ready participants with loaded characters and required state. Freeze the active roster at start. Late arrivals spectate or queue for the next generation.

The countdown restarts after losing quorum. Actual activation gets the full duration even after a delayed tick. Active quorum loss aborts. At the exact deadline elapsed wins over quorum loss or a new result. Step before `resolve(generation, now)` with fresh server time and validate the objective separately. Resolve elapsed scores and ties from the locked ledger. Settle once by server session, generation and participant. Call `reset(generation)` only after cleanup and durable settlement. Replicate snapshots on transitions, display remaining time from a shared clock and ignore old callbacks.

**Exercise failure paths.** Stop a worker between claim and removal, cancel during countdown, deliver an old win during a rematch, duplicate a result and drop one party member in transit. Assert at most one assignment and one payout per eligible player. Test actual teleports only in an authorized published test experience using the Roblox client. Studio verifies local transitions only.
