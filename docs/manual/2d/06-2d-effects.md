# 2D effects

Particles, shaders and the tools for motion in a 2D scene.

**You will learn**

- `ParticleEmitter2D`,
- shaders over the picture,
- tweens and light.

## Particles

A `ParticleEmitter2D` is a spatial node that throws small sprites:

```lua
-- example
local sparks = ui:create('ParticleEmitter2D', {
    name = 'Sparks',
    position = { 200, 100 },
    shape = 'Disc',
    shapeSize = { 20, 20 },
    rate = 0,                       -- bursts only
    lifetime = { 0.4, 0.9 },
    speed = { 120, 260 },
    direction = { 0, 1 },
    spread = 60,
    startSize = { 4, 8 },
    gravityScale = 0.6,
})
sparks:emit(24)                     -- a burst of 24 particles
```

| Property | Meaning |
| --- | --- |
| `rate` | particles per second while it runs; `0` is bursts through `emit(count)` only |
| `lifetime`, `speed`, `startSize` | `{ min, max }`: each particle picks a value in the range |
| `shape`, `shapeSize` | where they appear: `Point`, `Box`, `Disc` or `Line` |
| `direction`, `spread` | the main direction (a vector, Y up) and the spread in degrees |
| `gravityScale` | how much of the world gravity they feel |
| `collisionEnabled`, `collisionResponse` | collide with the world as points: `Bounce` or `Kill` |

A particle is a point for collisions; there is no rigid body per particle. Emitters have a per-world budget (`maxParticles`) and a fixed step, so effects cost what you plan. Settings that belong to the whole world (wind, budgets) are in `world.environment.particles`. The image comes from the same `image`, atlas and XML modes as `ImageRect`, so a burst can play a flipbook.

The world's `updateNodes(dt)` advances the particles; call it once per frame with the 2D world's delta. `emitter:clear()` removes the live particles and `emitter:setSeed(n)` makes a burst repeat exactly.

## Shaders

A `Shader2D` runs a shader on its parent: a hit flash on a sprite, frosted glass on a panel, a heat haze over the whole screen. It has no position or size: it processes the parent and everything drawn inside it, and on the `World2D` the whole screen.

```lua
-- fragment
local flash = ui:create('Shader2D', {
    shaderPath = 'scene://shaders/flash.glsl',
    transparency = 1,               -- invisible until a hit
}, playerSprite)
flash.transparency = 0              -- full effect; animate it back to 1
```

The shaders use the engine's Godot-style language (`shader_type canvas_item`): `COLOR` arrives holding the parent's pixel, `UV` runs 0..1 inside the parent and `SCREEN_UV` over the screen. The [Shaders](../shaders/01-overview.md) section explains the language, lists every [built-in](../shaders/03-built-ins.md#canvas_item) and has [screen effects to copy](../shaders/06-examples.md#screen-and-interface-canvas_item-shader2d).

## Motion

Animate numbers with tweens or by hand in `update`: a pop of a score label (`size`), a fade of a group (`transparency`), a bob of a sprite. For physics bodies animate through physics (a kinematic platform moves by velocity), not by writing `position`, so contacts stay correct.

## Light

A 2D world has the ambient light of its `Environment` (`ui:find('Environment')`), brightness among the adjustments, and `lightInfluence`-style tinting through colors. There is no scene graph of 2D lights and shadows: for a lit look, draw gradients (`Ramp`) or sprites with additive blending, or move to the 3D side with an orthographic `Camera3D`, which has the full lighting.

!!! note
    Particle and shader costs were measured on software OpenGL only. Check the particle budget on the weakest device you ship to.

You have finished the 2D section. The next sections explain the 3D world and physics.
