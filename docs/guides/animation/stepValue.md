# Smoothing per-tick state

Physics advances in fixed steps and bodies are drawn by interpolating between their previous and
current step. State that gameplay code authors once per step (facing angle, animation blend
weights, lean) has no such history. When the world clock is slowed, a 60 Hz step may happen only
every few rendered frames, so those values change in visible jumps while the body still moves smoothly.

`source.engine.animation.values.stepValue` stores the previous and current value and samples them with the
same alpha used by interpolated bodies.

```lua
local StepValue = require('source.engine.animation.values.stepValue')

local yaw = StepValue.new(0, true) -- true: angular, blends along the shortest arc
-- Once per fixed step, from beforeStep or afterStep:
yaw:capture(player.facing)
-- Every rendered frame:
model.root.rotation[2] = math.deg(yaw:sampleFor(physics))
-- After a teleport or scene start, drop stale history:
yaw:reset(player.facing)
```

`sampleFor(physics)` returns the newest value when physics is paused or interpolation is disabled,
matching Body3D (`StepValue.alphaOf(physics)` is the alpha it uses: 1 in those cases, otherwise
`physics.interpolationAlpha`). `sample(alpha)` accepts an explicit 0..1 alpha. Capture exactly once per step; capturing
per frame defeats the purpose.

Camera2D follows the interpolated pose of its target, so a camera following a Body2D does not
drift against interpolated spatial visuals between fixed steps.

## Animator pose rate

`Animator.poseRate` limits how many skeleton poses are evaluated per second of wall-clock time. It is not
scaled by World3D `timeScale`: a world running at 0.1x still re-poses every rendered frame (up to the rate),
while track time advances at the scaled speed. The scene hosts publish the unscaled frame time as
`world.frameRealDelta` for throttles like this; code that gates work on it falls back to the scaled delta when
no host sets it.

<!-- book:nav -->
---
**Katsa book** · chapter 5, Models and animation · page 8 of 10

[← Ramp and Tween](rampTween.md) · [Contents](../../book/README.md) · [Inverse kinematics (`ik` plugin) →](ik.md)
<!-- /book:nav -->
