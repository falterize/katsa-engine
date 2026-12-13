# katsa.event

Event queue.

a FIFO of events plus the pump that moves OS events into it.

## Functions

| Function | Description |
| --- | --- |
| `katsa.event.clear()` | Discards every queued event. |
| `katsa.event.defer(fn)` | Runs `fn` at the start of the next pump (the next frame). Programmatic input uses it to release what it pressed one frame later, so a press is visible for a whole frame. |
| `katsa.event.poll()` | Iterator over queued events: for name, a, b, c in katsa.event.poll() do ... end |
| `katsa.event.pump()` | Runs the calls queued with defer, then moves the pending OS events into the queue. Called by the main loop once per frame. |
| `katsa.event.push(name, ...)` | Appends an event to the queue: a name and any arguments, delivered in order by poll. Built-in names are the ones the window layer sends (keypressed, mousepressed, resize, quit ...); any other name is allowed. |
| `katsa.event.quit(exitStatus)` | Asks the program to quit. exitStatus becomes the process exit code (0 when nil). Scenes may refuse through their quit callback. |
| `katsa.event.setSource(iteratorFactory)` | The platform registers the function that yields OS events as tables { name, ... }. |
| `katsa.event.wait()` | Pumps pending work and returns the next event, or nil when the queue is empty. It does not block. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 6 of 25

[← katsa.dialog](dialog.md) · [Contents](../../book/README.md) · [katsa.filesystem →](filesystem.md)
<!-- /book:nav -->
