# The frame

What happens in one frame, in order, and which `dt` each part gets.

**You will learn**

- the order of one frame,
- what `scene.time` holds,
- why physics runs in fixed steps.

## One frame

1. The manager measures the frame time `dt` (never more than 0.1 s, so a stall does not make a huge jump) and applies pause and the application time scale.
2. `scene.time` is filled in.
3. The engine updates what runs in real time: the screen widgets (scrolling, video) and the input.
4. Your scene's `update(state, dt)` runs. **This is where you step the worlds**: physics and nodes.
5. The engine updates the cameras (following a target) and the audio, then draws.

The engine does not step your physics for you. The scene does it, the same way in both dimensions:

```lua
-- fragment
-- 3D
scene.physics3D:update(dt3D)
world3D:updateNodes(dt3D)
-- 2D
world2D.physics:update(dt2D)
world2D:updateNodes(dt2D)
```

`updateNodes` runs the `update` of custom node classes, the tweens and the particles of that world.

## scene.time

| Field | Meaning |
| --- | --- |
| `scene.time.delta` | the frame time after pause and the application time scale: the `dt` your `update` gets |
| `scene.time.unscaledDelta` | the real frame time: for what must never slow down (network timeouts, UI motion) |
| `scene.time.elapsed` | the sum of `delta` |
| `scene.time:scaled(world)` | `delta` times that world's `timeScale` |

Use `scene.time:scaled(world)` for anything that belongs to a world, so slowing the world slows it.

## Fixed steps

Physics does not run once per frame. It runs in *fixed steps* of `fixedDelta` (for example `1 / 60` s): a frame that took 20 ms runs one step and keeps the rest; a frame that took 50 ms runs three. This makes the simulation the same on fast and slow computers. `interpolate = true` draws bodies between two steps, so the picture is smooth even when the frame rate and the step rate differ.

Things that must happen exactly once per step (a character's push, for example) go to `scene.physics3D.beforeStep`, as the 3D tutorial does; things that happen once per frame go to `update`.

!!! tip
    If something moves in jerks, check three things: it must be moved by `dt` and not by a constant per frame, it must be moved before the physics step if it is a body, and `interpolate` should be on.

**Next:** [Worlds and cameras](04-worlds-and-cameras.md).
