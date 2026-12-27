# Signal Yard

This scratch place connects a server guard, a transaction, two buttons and a particle budget. Each player starts with a separate in-memory session. No DataStore, purchase service, uploaded model, plugin or live place is required.

## Build and play

1. From the source root run `rojo build demo.project.json -o SignalYard.rbxl`. Choose a new output name if that file already exists. Open the local file in Studio.
2. Press Play. Try buying at zero. Expect “Need 18 charge.” Wait at least half a second between actions. Press Pulse three times to collect 18 charge, then Beacon once. Expect zero charge, one beacon and a burst.
3. In the server view inspect the player's Charge and Beacons attributes. Walk outside the relay and try another pulse. Respawn and check the panel is still connected once. Stop and start again for a fresh wallet.
4. For a second observer start Server & Clients with two clients. Buy on one client and compare both wallets on the server. Record session count and observed deltas. This is an additional test beyond the recorded solo pass.

## Boundaries

The client sends an action and sequence. The server checks character, activity radius and command stream before applying a capped training reward or purchase. Sequence deduplication covers a repeated command in this session. The server generates an independent item operation number. The UI timeout allows another action. A durable purchase flow needs explicit reconciliation before a new purchase.

Replace repeatable rewards with server-verified progression, add authoritative movement checks where position matters and integrate the existing session writer before production use. Inspect the [server](Yard.server.luau) and [client](Panel.client.luau). The Sculta lab stays separate so this demo can run without uploads.
