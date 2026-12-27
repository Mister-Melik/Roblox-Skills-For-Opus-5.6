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
