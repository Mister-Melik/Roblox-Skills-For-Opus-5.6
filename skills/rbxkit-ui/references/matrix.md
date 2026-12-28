# Interaction evidence

Record build, simulated or physical device, safe content bounds, language, input and server action count. Suggested sizes are stress cases in pixels, not platform requirements.

| Setup | Action | Evidence |
|---|---|---|
| 320 × 568 portrait | Long item names, larger text, fill final row | Entire price and primary action reachable, no overlap |
| 844 × 390 landscape | Rotate mid-scroll and switch to controller | Selection remains visible and points to same item |
| Desktop with gamepad | Open, navigate past disabled item, cancel twice | Focus restored, movement resumes, no second purchase |
| Delayed reply | Tap twice, close, reopen, deliver old reply | One debit, current snapshot wins, no ghost notification |
| Empty and offline | Lose connection while pending | Status visible without color alone, safe retry offered |
| Repeated mount | Open and close 30 times, then respawn | One handler, one GUI, no growth in retained row count |

For a clipping probe compare AbsolutePosition and AbsoluteSize against each clipping ancestor after layout settles. Check sibling overlaps separately. Offscreen scroll content is expected. Scroll to each extremity and verify the target can become fully visible. Screenshots alone cannot prove touch dispatch or focus navigation.

## Studio snapshot

Use in a client test with the Targets module required, a safe-area content frame and references to your required controls. Supply measured reserved rectangles in the **same coordinate system**. Different ScreenGui insets may need conversion. Choose a minimum visible side for the target devices. The example uses 44 px as a test value.

```luau
local function box(object)
    local p, s = object.AbsolutePosition, object.AbsoluteSize
    return {x = p.X, y = p.Y, w = s.X, h = s.Y}
end
local function target(id, object)
    local clips = {}
    local node = object
    while node do
        if node:IsA("GuiObject") then
            assert(node.Visible, id .. " hidden")
            assert(node.Rotation == 0, "inspect rotated UI by hand")
            if node ~= object and node.ClipsDescendants then
                table.insert(clips, box(node))
            end
        elseif node:IsA("ScreenGui") then
            assert(node.Enabled, id .. " screen disabled")
        end
        node = node.Parent
    end
    return {id = id, box = box(object), clips = clips}
end
local controls = {target("confirm", confirmButton), target("cancel", cancelButton)}
local reserved = {target("jump", jumpButton)}
for _, issue in Targets.audit(box(safeFrame), controls, reserved, 44) do
    warn(issue.id, issue.issue, issue.other or "")
end
```

Use a small simultaneous set. Pairwise intersections cost quadratic time. Examine ZIndex, opacity, text truncation, disabled actions and modal blockers separately. For touch bindings give the InputAction a dedicated UIButton binding, separate from keyboard and gamepad KeyCode bindings. If the action already dispatches on touch, remove any second Activated handler for the same intent.
