# katsa.event

Event queue.

a FIFO of events plus the pump that moves OS events into it.

## Functions

| Function | Description |
| --- | --- |
| `katsa.event.clear()` | Removes all contents. |
| `katsa.event.defer(fn)` | Runs `fn` at the start of the next pump (the next frame). Programmatic input uses it to release what it pressed one frame later, so a press is visible for a whole frame. |
| `katsa.event.poll()` | Iterator over queued events: for name, a, b, c in katsa.event.poll() do ... end |
| `katsa.event.pump()` | Collects pending events and runs the actions queued with `katsa.event.defer`. |
| `katsa.event.push(name, ...)` | Saves the current state on a stack. |
| `katsa.event.quit(exitStatus)` | Asks the application to quit. |
| `katsa.event.setSource(iteratorFactory)` | The platform registers the function that yields OS events as tables { name, ... }. |
| `katsa.event.wait()` | Waits until an event is available. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 6 of 25

[← katsa.dialog](dialog.md) · [Contents](../../book/README.md) · [katsa.filesystem →](filesystem.md)
<!-- /book:nav -->
