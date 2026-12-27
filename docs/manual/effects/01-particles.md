# Particles

Smoke, sparks, rain and magic with `ParticleEmitter3D`.

**You will learn**

- an emitter with a shape, a speed and a lifetime,
- how particles change over their life,
- forces, collisions and the budgets.

## An emitter

```lua
-- example
local pad = world:create('Attachment3D', { name = 'Exhaust', position = { 0, 2, 0 } })
local smoke = world:create('ParticleEmitter3D', {
    name = 'Smoke',
    rate = 30,                       -- births per second
    lifetime = { 2, 4 },             -- seconds, picked per particle
    speed = { 4, 10 },
    direction = { 0, 1, 0 },
    spread = 25,                     -- cone half angle in degrees
    startSize = { 5, 10 },
    gravityScale = 0,
    acceleration = { 0, 2, 0 },
    drag = 0.5,
    lifetimeBindings = {
        size = { { time = 0, value = 1 }, { time = 1, value = 3 } },
        transparency = { { time = 0, value = 0.2 }, { time = 1, value = 1 } },
        color = { { time = 0, value = { 0.5, 0.5, 0.5 } }, { time = 1, value = { 0.2, 0.2, 0.2 } } },
    },
}, pad)
smoke:emit(40)           -- a burst; returns how many were accepted
```

An emitter has no per-particle node or physics body: particles are data drawn as camera-facing quads, so thousands are cheap. Parent it to any `Node3D`, an `Attachment3D` or a `Bone3D`.

## Birth

| Property | Meaning |
| --- | --- |
| `rate` | births per second (a burst is `emit(count)`) |
| `lifetime`, `speed`, `startSize`, `startRotation`, `angularSpeed` | `{ min, max }`, picked at birth |
| `shape`, `shapeSize`, `surfaceOnly` | where they appear: `Point`, `Box`, `Sphere`, `Disc`, `Cylinder`; the whole extents; only the surface |
| `direction`, `spread` | the main direction and the cone half-angle (0 to 180) |
| `simulationSpace` | `World` (particles stay where they were born when the emitter moves: smoke trails) or `Local` (they travel with the emitter: a shield aura) |
| `seed`, `setSeed(n)` | a deterministic random stream: the same burst twice |

## Over their life

`lifetimeBindings` are curves over the normalised age 0 to 1 for `size`, `transparency` and `color`. Particles fade, grow and change colour without any code. A curve with a single point holds that value over the whole life, whatever its `time`: `color = { { time = 0, value = { 0.62, 0.62, 0.64 } } }` is a constant colour. An emitter has no separate `color` property; the colour is this curve.

## Forces

`acceleration` is in units per second squared. `gravityScale` multiplies the world gravity (0 none, 1 full, negative up). `drag` slows particles toward the wind; `world.environment.particles.wind` sets a wind and `windInfluence` scales it per emitter. `attractionEnabled` pulls toward a point (a vortex, a pickup spark).

## Look

`texture`, `imageMode` (`Decal`, `Texture`, `Tiles`, `Atlas`, `XML`) and `pixelate` work like on every image node; with `atlasEnabled` a flipbook plays on each particle. `blendMode` is `Alpha`, `Add` (fire, magic) or `Multiply`; `orientation` is `Camera`, `Velocity` (streaks) or `Axes`. `lightInfluence` lights particles, `castShadow` and `receiveShadow` add shadows.

## Collisions

`collisionEnabled` makes particles collide with the world as points: they bounce or die on a surface. There is no rigid body per particle.

## Budgets

`maxParticles` (512 by default) caps live particles per emitter; `maxDistance` stops drawing far emitters; `offscreenBehavior` is `Pause` (cheap) or `Simulate`; `disabledBehavior` decides what happens to live particles when `enabled = false` (`Drain` lets them finish, `Clear` removes them). `liveCount` shows the number now. `emitter:clear()` removes all.

!!! tip
    For a one-off effect (an explosion) create the emitter with `rate = 0` once, and call `emit(n)` each time. Do not create and destroy emitters in a loop.

**Next:** [Ribbons](02-ribbons.md).
