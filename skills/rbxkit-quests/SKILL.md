---
name: rbxkit-quests
description: "Build Roblox RPG dialogue trees, objectives, quest rewards, crafting recipes and survival loops. Diagnose softlocks, missing items and stalled progression."
---

# Quests, conversations and crafting

1. Trace the requested interaction from a legitimate starting state and a partially completed save. Check available information, eligibility and reachable outcomes. When timing navigation, walk the route without developer movement. Test an exhausted resource node and the loss of a required tool. Provide a recovery path.
2. Write the quest as stable node IDs and transitions. Each edge needs eligibility, visible choice, authoritative effect and resume location. Keep localized lines separate. Open dialogue only after a server check of range, NPC availability and current quest. Bind a fresh session ID. Revalidate after choices, combat interruption or streaming. Show why a choice is locked, support skip and back, and restore movement, camera and gamepad focus on every exit.
3. Run [Dialogue.audit](assets/Dialogue.luau) on each allowed graph. Use node IDs mapped to dictionaries of choice ID → destination. Keep choice IDs within 64 bytes. An empty choice table means an intentional terminal. Detect missing destinations, inaccessible nodes and cycles with no exit. A pass proves structural reachability only. Use `choose` with the server's current cursor, expected revision and choice ID. Save the cursor and one-time effect atomically via rbxkit-data.
4. For crafting, resolve a server recipe after checking the station, tools, unlock, proximity and operation ID. [Craft.make](assets/Craft.luau) checks the entire batch against inventory, total units and per-item stack limits. Swap only an ok result. Never debit on failure. Preview quantities and capacity from the same rules. Price the cheapest recipe cycle and test disassembly loops with rbxkit-economy.
5. Drive hunger or temperature by elapsed server time and define spawn protection, offline decay and disconnect rules. Test long frames, simultaneous harvesters, stale dialogue, full packs, a missing quest NPC, a repeated claim after reconnect, and migration from a removed node. Capture the first unclear objective and replay after fixing it.

[Prompts](https://create.roblox.com/docs/ui/proximity-prompts) · [Client validation](https://create.roblox.com/docs/scripting/security/client-server-boundary) · [Storage](https://create.roblox.com/docs/cloud-services/data-stores)
