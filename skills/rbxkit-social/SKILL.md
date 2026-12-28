---
name: rbxkit-social
description: "Roblox chat, roleplay text, party invites, player permissions and trading. Audit disclosure, stale confirmations, unauthorized edits and duplicate exchanges."
---

# Preserve consent across delays

Identify the actor, intended audience, permitted action and expiry. Bind the actor to the server connection. Deny by default when eligibility is unknown. Rate-limit actions per player and target, then recheck membership, version and ownership after every yield. Keep raw messages, invite details and policy results out of logs.

## Communication and parties

- Use [TextChatService](https://create.roblox.com/docs/chat/in-experience-text-chat) with native channels and platform permissions for conversations. Respect blocking, moderation and disabled chat. Never relay free text through a gameplay remote or disguise chat as editable signs. Keep gameplay possible without chat.
- For a public non-chat label such as a pet name, bound input and frequency. On the server call [FilterStringAsync](https://create.roblox.com/docs/ui/text-filtering) with the actual author's UserId, then GetNonChatStringForBroadcastAsync. Protect both calls. Keep the prior safe label on failure. Check object ownership and edit revision again before displaying. Disable RichText for user content.
- On explicit input, check [CanSendGameInviteAsync](https://create.roblox.com/docs/reference/engine/classes/SocialService) before PromptGameInvite. A closed prompt proves neither consent nor arrival. Issue expiring, target-bound party offers. Recheck capacity and current leader when accepted. Separate visit, build, delete and invite rights. Revoke outstanding edit grants when the owner leaves.

## Exchange review

Use [Deal.luau](assets/Deal.luau) on the server to bind two approvals to the exact same offers. Create `deal = Deal.new(uniqueId, firstUserId, secondUserId)`. Route requests only to the matching live ID. Each `offer(userId, seenRevision, quoteId)` refers to an immutable server record including item identities, quantities, costs and inventory revisions. Use nil to withdraw. Any change clears both approvals. Display both sides and the revision from `snapshot()`. Convert ID maps to explicit records for transport.

Call `consent(userId, seenRevision)` only on deliberate review. Before `seal(seenRevision)`, recheck both owners, inventory locks, capacity, expiry and applicable [paid trading permissions](https://create.roblox.com/docs/reference/engine/classes/PolicyService). On refusal, disconnect or uncertainty call `cancel()`. Sealing yields a one-time in-memory receipt. It moves no items. Require a durable recoverable transaction with an idempotency key and reconciliation across crashes before enabling real transfers. Two independent balance writes can split a deal.

**Break it** with two clients. Submit a stale approval after replacing an expensive item, disconnect during a policy lookup, then retry a sealed exchange. Expect zero unauthorized transfers. Also test revoked building rights, a failed text filter and a full party before arrival.
