# katsa.timer

Monotonic clock, frame delta and FPS.

monotonic clock, frame delta and FPS.

```lua
local dt = katsa.timer.getDelta()
local fps = katsa.timer.getFPS()
```

## Functions

| Function | Description |
| --- | --- |
| `katsa.timer.getAverageDelta()` | Returns the average delta. |
| `katsa.timer.getDelta()` | Returns the delta. |
| `katsa.timer.getFPS()` | Returns the fps. |
| `katsa.timer.getTime()` | Returns the monotonic time in seconds. |
| `katsa.timer.sleep(seconds)` | Pauses the program for the given number of seconds. |
| `katsa.timer.step()` | Advances the frame clock and returns the time since the previous step. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 24 of 25

[← katsa.thread](thread.md) · [Contents](../../book/README.md) · [katsa.window →](window.md)
<!-- /book:nav -->
