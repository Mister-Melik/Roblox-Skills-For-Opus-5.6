# Integration

Call `Spend.spend(currentProfile, request)` on the server inside an atomic update for the authenticated player's profile. Initialize `last` to 0. Keep the same request across retries and use the latest stored profile on each attempt. Commit the returned profile only for `"ok"`. Coins, items and the sequence number must be saved together. Rejections leave the next sequence available.

Send notifications only after the store confirms the outcome. A replay means the sequence was already consumed. It does not prove which purchase used that sequence. Read back the saved profile if the commit result is uncertain.

# Testing

An in-memory Lune run passed 46 calls covering malformed requests, non-finite numbers, the safe integer limit, check order, both prices, frozen inputs, table identity and retries. For a quick regression check, start with 35 coins, 15 flares and last 1. Buying five flares at sequence 2 should leave 0 coins and 20 flares. Retrying against the result should return that same profile and `"replay"`. One more flare at sequence 3 should return `"full"` even with zero coins.

Static type checking and live store retries were not tested.
