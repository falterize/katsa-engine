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
| `katsa.timer.getAverageDelta()` | Returns the average time of one frame in seconds (1 / getFPS()), or 0 before the first frame. |
| `katsa.timer.getDelta()` | Returns the time of the last frame in seconds. |
| `katsa.timer.getFPS()` | Returns the frames per second, measured over the last full second and rounded to a whole number. |
| `katsa.timer.getTime()` | Returns the seconds since the program started (a monotonic clock, not the date). |
| `katsa.timer.sleep(seconds)` | Pauses the program for that many seconds (fractions allowed). |
| `katsa.timer.step()` | Advances the frame clock and returns the time since the previous step. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 24 of 25

[← katsa.thread](thread.md) · [Contents](../../book/README.md) · [katsa.window →](window.md)
<!-- /book:nav -->
