---
name: rbxkit-ui
description: "Build Roblox HUDs, shops, inventory panels and input flows across touch, keyboard and gamepad. Use for clipping, focus, duplicate actions and stale UI."
---

# Mobile-first UI and interaction

1. Specify the primary action, information hierarchy and loading, empty, ready, pending, failure and recovery states. Separate the authoritative snapshot from local selection. Preserve focus and scroll position by stable item ID. Never read a price from a label to authorize a purchase.
2. Measure the available ScreenGui area with safe insets, not just the camera viewport. Anchor a constrained root and use layouts, padding, automatic sizing and size constraints. Avoid circular parent/child sizing. Let long lists scroll and recycle rows for large inventories. [Grid.luau](assets/Grid.luau) chooses whole columns or signals a compact layout. Recompute on actual container resize, not every frame.
3. Connect GuiButton.Activated once per action. Bind gameplay actions through the project's Input Action System and suspend conflicting actions while modal. Set initial gamepad selection, keep focus inside the panel and restore it on dismissal. Observe UserInputService.PreferredInput changes for prompts. A touchscreen may also have a keyboard. Keep controls clear of movement and jump zones.
4. On activation, disable repeat while a correlated request is pending. Show pending state immediately. Apply only current authoritative revisions. A timeout offers resync using the same operation ID where applicable. On close, invalidate stale callbacks and detach connections with rbxkit-luau. Use rbxkit-data for the server protocol.
5. Exercise the [interaction matrix](references/matrix.md). Capture clipping, scroll reach, focus and server action count. Include one low-end physical device before making device performance claims. Consult rbxkit-effects for feedback with redundant text and motion cues.

## Inspect the rendered state

On a fresh spawn, capture the actual screen before interacting. Identify the next action without reading source. Hide instructions and test whether shape, label and placement still explain what matters. Inspect at larger text size, high background opacity and reduced motion. Reflow content when these [GuiService preferences](https://create.roblox.com/docs/reference/engine/classes/GuiService) change. Keep objective text clear of the avatar, aiming reticle, thumb zones and subtitles. Compare a second capture after the first success or failure.

Run [Targets.luau](assets/Targets.luau) on the required visible controls at each checkpoint. Pass their clipping ancestors and reserved controls to catch a nominally large button that loses most of its hit area. The matrix includes a Studio adapter. Recheck the flagged corner with an actual input and verify the resulting server action.

Example — “Four shop columns overflow in portrait.” At 320 px with 12 px side padding, 8 px gaps and a 92 px minimum, three 93 px tiles fit. At 100 px switch to a compact design.

[Input](https://create.roblox.com/docs/input) · [Constraints](https://create.roblox.com/docs/ui/size-modifiers) · [ScreenGui](https://create.roblox.com/docs/reference/engine/classes/ScreenGui) · [GuiButton](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Activated)
