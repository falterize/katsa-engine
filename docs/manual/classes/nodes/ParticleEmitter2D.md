# ParticleEmitter2D

*Node class*

Makes 2D particles: sparks, smoke, dust. It emits continuously at `rate` particles per second, or only on demand with `emit`.

```lua
-- example
local sparks = ui:create('ParticleEmitter2D', {
    position = { 300, 200 },
    rate = 0,
    lifetime = { 0.3, 0.7 },
    speed = { 80, 220 },
    spread = 180,
    startSize = { 5, 10 },
    maxParticles = 120,
})
sparks:emit(24)
```

`lifetime`, `speed` and `startSize` take a range `{ min, max }`. `spread` is the cone in degrees around `direction`. `gravityScale` tells how much gravity pulls the particles. `maxParticles` caps the number alive, which caps the cost.

<!-- generated:begin -->
Base chain: Node2D → Node

## Properties (41)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off here or on any ancestor: no new particles; disabledBehavior decides whether the living ones finish or are cleared. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | number | 0 | — | — |  |  | Rotation in degrees. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| acceleration | table | {0, 0} | — | — |  |  | Constant acceleration of particles. |
| adornee | nil | — | — | — |  |  | Optional emission support in the same World2D; ownership follows Parent. |
| angularSpeed | table | {-45, 45} | — | — |  |  | Minimum and maximum rotation speed in degrees per second. |
| atlasEnabled | boolean | false | — | — |  |  | Plays the atlas animation. |
| attractionEnabled | boolean | false | — | — |  |  | Pulls particles toward `attractionPoint`. |
| blendMode | string | 'Alpha' | — | — | Alpha, Add, Multiply |  | How particle colours blend with the scene. |
| brightness | number | 1 | 0 | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| collisionEnabled | boolean | false | — | — |  |  | Particles collide with the world. |
| direction | table | {0, 1} | — | — |  |  | Emission direction. |
| disabledBehavior | string | 'Drain' | — | — | Drain, Clear |  | What live particles do when the emitter is disabled. |
| drag | number | 0 | — | — |  |  | Slows particles down over time. |
| gravityScale | number | 0 | — | — |  |  | Multiplier of the world gravity for this body. |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | How the image is interpreted: single image, atlas cell or XML sprite. |
| lifetime | table | {1, 2} | — | — |  |  | Minimum and maximum particle lifetime in seconds. |
| lightInfluence | number | 0 | 0 | 1 |  |  | How much scene lighting affects the result. |
| liveCount | number | 0 | — | — |  |  | Read-only count of live particles. |
| maxDistance | number | 0 | 0 | — |  |  | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| maxParticles | number | 512 | 0 | 16384 |  |  | Most particles alive at once. |
| offscreenBehavior | string | 'Pause' | — | — | Pause, Simulate |  | What the emitter does while it is off screen. |
| orientation | string | 'Camera' | — | — | Camera, Velocity, Axes |  | How particles face the camera. |
| rate | number | 30 | — | — |  |  | Particles emitted per second. |
| seed | number | 1 | 0 | 2147483647 |  |  | Random seed of the emitter. |
| shape | string | 'Point' | — | — | Point, Box, Disc, Line |  | Shape of the collider or emitter. |
| simulationSpace | string | 'World' | — | — | World, Local |  | Local (LockedOnPart): existing particles follow the emitter/attachment position, rotation and scale. World: existing particles stay in world space. Changes affect new births. |
| speed | table | {40, 100} | 0 | — |  |  | Speed. |
| spread | number | 25 | — | — |  |  | Cone angle of the emission in degrees. |
| startRotation | table | {0, 360} | — | — |  |  | Minimum and maximum starting rotation in degrees. |
| startSize | table | {8, 16} | — | — |  |  | Minimum and maximum starting size. |
| texture | string | 'assets/textures/engine/particles/soft.png' | — | — |  |  | Path of the particle texture. |
| useWorldGravity | boolean | true | — | — |  |  | Apply the world gravity to the particles. |
| windInfluence | number | 1 | — | — |  |  | How strongly the world wind moves the particles. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

## Own methods

- `clear` — source/engine/nodes/effects/particleEmitter3D.lua:213
- `emissionMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:139
- `emit` — source/engine/nodes/effects/particleEmitter2D.lua:184
- `getEffectiveOpacity` — source/engine/nodes/effects/particleEmitter2D.lua:125
- `getRenderWorldMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:179
- `getWorldMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:174
- `initialize` — source/engine/nodes/effects/particleEmitter2D.lua:96
- `mount` — source/engine/nodes/effects/particleEmitter2D.lua:108
- `setSeed` — source/engine/nodes/effects/particleEmitter3D.lua:222
<!-- generated:end -->
