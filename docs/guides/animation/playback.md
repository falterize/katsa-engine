# Playing and enabled

`playing` and `enabled` are ordinary properties; assigning them takes effect immediately.

| Node | `playing = false` | `playing = true` | `enabled = false` |
| --- | --- | --- | --- |
| Sound | Pauses the source | Plays or resumes it | Sets the dry gain to zero and disconnects effect sends; playback continues |
| Animated Ramp | Pauses and keeps its values | Restarts from time zero | Time advances but writes to the target are suppressed |

```lua
-- fragment
ramp.playing = true
ramp.enabled = false   -- the timeline continues, the target holds its last applied values
ramp.enabled = true    -- applies the current timeline sample
ramp.playing = false   -- pause
ramp.playing = true    -- restarts, unlike ramp:resume()
sound.playing = true
sound.enabled = false  -- inaudible while the source keeps running
```

## Sound

`play`, `pause`, `stop`, `seek` and `tell` stay available. `stop` releases the voice and `playing = true` loads it
again; `enabled = true` restores the current gain at once. Effects and output depend on the device and OpenAL;
the null-audio checks verify source state and gain, not audible output.

## Ramp

An Animated Ramp has `play`, `stop`, `pause` and `resume`. An explicit `resume` continues the elapsed time;
`playing = true` restarts. `enabled = true` immediately applies the current sample when a track exists, and
never changes the target's own `enabled` or `transparency`. Completion sets `playing` to false. A Static Ramp has
no `playing`: its `enabled` switch turns the application of its gradient or property effect on and off.

<!-- book:nav -->
---
**Katsa book** · chapter 5, Models and animation · page 5 of 10

[← Mesh skin limits](../rendering/skinLimits.md) · [Contents](../../book/README.md) · [AnimationTree and retargeting →](animationTree.md)
<!-- /book:nav -->
