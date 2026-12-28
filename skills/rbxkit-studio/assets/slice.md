# Integration questions

- Player outcome and one failure the player can recover from
- File or Studio owner per subtree, baseline revision and rollback copy
- Smallest device, maximum concurrent actors and agreed frame budget
- Entry, exit, death, rejoin and shutdown rules

| Boundary | Owner and path | Input and invariant | Evidence |
|---|---|---|---|
| Intent | Input owner | Defined behavior for hold, repeat and interruption | Repeat after respawn |
| Admission | Server service | Identity from transport, bounded payload and cadence | Duplicate and malformed intent |
| Commit | State owner | Atomic change with monotonic revision | Two racing actors |
| Presentation | Client projection | Stale revisions ignored | Deliver replies backwards |
| Cleanup | Lifecycle owner | No handlers after teardown | Repeat 30 times |

List migrations, dependencies, unavailable tests and decisions the next engineer must know. Keep live identifiers and secrets out of shared examples.
