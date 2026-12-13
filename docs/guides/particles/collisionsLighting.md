# Particle lighting, shadows and collisions

## Lighting

`lightInfluence` runs from 0 to 1. At the default 0 a particle shows its own colour and ignores
lights, shadows, fog and tone mapping, so it never darkens in a shadow. Above 0 the particle is lit
with a sprite approximation: ambient light, the selected directional light and up to eight enabled
point or spot lights (the first eight in world insertion order), with a two-sided billboard response,
blended with the flat colour. `brightness` is a nonnegative RGB multiplier; it does not change alpha,
emit light or add bloom. A shader layer that suppresses lighting also bypasses lit modulation.

## Shadows

- `receiveShadow = true` lets sun and local shadows darken the particles; it only shows on lit
  particles (`lightInfluence` above 0).
- `castShadow = true` writes alpha-tested sprite quads into the shadow maps. This is geometry with a
  cutoff, not volumetric transmission. `shadowAlphaCutoff` drops faint texels, `shadowMaxParticles`
  bounds the count, and `shadowGroup` follows the layer-group interaction rules.
- Orientation (`Camera`, `Velocity`, `Axes`) and the size and rotation over lifetime are shared by the
  visible sprites and the shadow geometry. Disabling shadow participation releases the shadow proxy
  buffer; destroying the node releases every emitter buffer.

## Collisions

```lua
-- example
world:create('ParticleEmitter3D', {
    rate = 40,
    lifetime = { 0.8, 1.4 },
    collisionEnabled = true,    -- point-segment rays against colliders
    lightInfluence = 1,         -- lit by ambient, the sun and up to eight local lights
    brightness = 1.5,
})
```

`collisionEnabled` casts a ray along each particle's path. It is not a sphere or quad collision and
there is no rigid body per particle. `collisionGroup` names a group of `Physics.collisionGroups` (not a
render layer group); the Collision Groups matrix decides which surfaces count, and an unknown name
falls back to `Default`. Triggers, disabled colliders and bodies with `canQuery` or `canCollide` off
are ignored.

`collisionResponse = 'Bounce'` reflects the particle using `restitution` and `collisionFriction`;
`'Kill'` ends it. Queries share the world's `collisionBudget` per rendered update. A particle keeps
its last checked position across skipped steps and its next query spans the whole deferred segment,
so it cannot cross a floor between queries. The segment is straight, so strongly curved motion,
moving obstacles and particles born inside a solid stay approximate. A local-space emitter queries in
world coordinates and converts the response back. With a budget of zero collisions are deferred but
the simulation still advances.

<!-- book:nav -->
---
**Katsa book** · chapter 7, Particles and audio · page 3 of 7

[← 2D particles and shared settings](../physics/particles2D.md) · [Contents](../../book/README.md) · [Particle visibility and budgets →](visibility.md)
<!-- /book:nav -->
