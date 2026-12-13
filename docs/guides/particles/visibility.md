# Particle visibility and budgets

Particles are a visual effect, so the engine spends nothing on them while nobody can see them. Three
settings decide how much work an emitter does: where it may be simulated (`offscreenBehavior`), how
many particles it may hold (`maxParticles`) and how far it renders (`maxDistance`).

## offscreenBehavior

| Value | Meaning |
| --- | --- |
| `Pause` (default) | While neither the emitting source nor its existing particles can affect the active camera view, ages, movement, automatic births and collision queries are frozen, and resume when the effect becomes relevant again. A visual optimisation, not background gameplay. |
| `Simulate` | Time, births, movement and collision queries continue offscreen. Use it when the effect must keep interacting with the world. |

```lua
-- fragment
emitter.offscreenBehavior = 'Simulate'
```

Visibility uses the camera's layer group, `drawDistance`, near and far planes, the frustum, the
emitter's `maxDistance`, ancestor visibility and opacity, and the world-space particles that already
exist: a source outside the view does not freeze particles that are still inside it. These are
conservative CPU checks, not GPU occlusion queries, so hiding an effect behind a wall does not pause
it. An explicit `emit(count)` still queues a bounded burst while the emitter is paused.

While a `Pause` emitter is active because part of it is visible, particles whose whole path lies
outside the view still move and age but skip collision queries; the skipped segments are not replayed.
`Simulate` keeps those collisions.

## Budgets

| Limit | Scope | Effect |
| --- | --- | --- |
| `maxParticles` | one emitter | Birth cap; lowering it lets existing particles drain. |
| `environment.particles.maxParticles` | the whole world | Shared cap over all emitters of the world. |
| `environment.particles.collisionBudget` | the whole world | Collision rays per update, shared by all emitters. |
| `environment.particles.maxSteps` | the whole world | Fixed steps an emitter may catch up in one update. |
| `shadowMaxParticles` | one emitter | Particles written into the shadow maps per frame. |

A draw count of zero in the statistics means no particle was submitted; rays and simulation have their
own counters, and `pausedEmitters` counts emitters currently paused. The renderer skips an irrelevant
emitter before it binds shaders or updates vertex buffers.

<!-- book:nav -->
---
**Katsa book** · chapter 7, Particles and audio · page 4 of 7

[← Particle lighting, shadows and collisions](collisionsLighting.md) · [Contents](../../book/README.md) · [Sound nodes →](../audio/audioNodes.md)
<!-- /book:nav -->
