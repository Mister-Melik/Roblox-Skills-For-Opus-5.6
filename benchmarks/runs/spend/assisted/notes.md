# Integration

Bind the player on the server, check shop eligibility and rate limits, and serialize purchases per player. Use the existing profile owner if present. Never initialize defaults after a failed read.

For direct UpdateAsync use, run Spend.spend on the latest validated profile each callback. Persist only the "ok" result, preserving user IDs and metadata. Return nil on rejection. Keep effects outside the callback. Untouched nested fields stay shared.

After an uncertain commit, reconcile or retry the same detached request with a bounded budget. On "gap" or "replay", resync. A replay only proves that the sequence was consumed.

# Testing

Lune passed 53,752 in-memory calls covering both prices, stock and balance boundaries, malformed input, status precedence, safe integers, rejection identity and copy isolation. Two buyers using the same sequence could both succeed on the original snapshot. Retrying either against the winner returned "replay" without another debit.

No static analysis, Studio or live store testing was run. In an isolated store, check concurrent writers, timeout after commit, shutdown during save and immediate rejoin.
