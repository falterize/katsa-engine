# ParticleEmitter2D

Base chain: Node2D → Node

## Properties (40)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| rotation | number | 0 | — | — |  |  | NO HINT |
| scale | userdata | Vector2(1, 1) | — | — |  |  | NO HINT |
| size | userdata | Vector2(32, 32) | — | — |  |  | NO HINT |
| transparency | number | 0 | 0 | 1 |  |  | NO HINT |
| acceleration | table | {0, 0} | — | — |  |  | NO HINT |
| adornee | nil | — | — | — |  |  | Optional emission support in the same World2D; ownership follows Parent. |
| angularSpeed | table | {-45, 45} | — | — |  |  | NO HINT |
| atlasEnabled | boolean | false | — | — |  |  | NO HINT |
| attractionEnabled | boolean | false | — | — |  |  | NO HINT |
| blendMode | string | 'Alpha' | — | — | Alpha, Add, Multiply |  | NO HINT |
| brightness | number | 1 | 0 | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| collisionEnabled | boolean | false | — | — |  |  | NO HINT |
| direction | table | {0, 1} | — | — |  |  | NO HINT |
| disabledBehavior | string | 'Drain' | — | — | Drain, Clear |  | NO HINT |
| drag | number | 0 | — | — |  |  | NO HINT |
| gravityScale | number | 0 | — | — |  |  | NO HINT |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | NO HINT |
| lifetime | table | {1, 2} | — | — |  |  | NO HINT |
| lightInfluence | number | 0 | 0 | 1 |  |  | NO HINT |
| liveCount | number | 0 | — | — |  |  | NO HINT |
| maxDistance | number | 0 | — | — |  |  | NO HINT |
| maxParticles | number | 512 | — | — |  |  | NO HINT |
| offscreenBehavior | string | 'Pause' | — | — | Pause, Simulate |  | NO HINT |
| orientation | string | 'Camera' | — | — | Camera, Velocity, Axes |  | NO HINT |
| rate | number | 30 | — | — |  |  | NO HINT |
| seed | number | 1 | — | — |  |  | NO HINT |
| shape | string | 'Point' | — | — | Point, Box, Disc, Line |  | NO HINT |
| simulationSpace | string | 'World' | — | — | World, Local |  | Local (LockedOnPart): existing particles follow the emitter/attachment position, rotation and scale. World: existing particles stay in world space. Changes affect new births. |
| speed | table | {40, 100} | — | — |  |  | NO HINT |
| spread | number | 25 | — | — |  |  | NO HINT |
| startRotation | table | {0, 360} | — | — |  |  | NO HINT |
| startSize | table | {8, 16} | — | — |  |  | NO HINT |
| texture | string | 'assets/textures/engine/particles/soft.png' | — | — |  |  | NO HINT |
| useWorldGravity | boolean | true | — | — |  |  | NO HINT |
| windInfluence | number | 1 | — | — |  |  | NO HINT |

## Own methods

- `clear` — source/engine/nodes/effects/particleEmitter3D.lua:138
- `emissionMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:75
- `emit` — source/engine/nodes/effects/particleEmitter2D.lua:115
- `getEffectiveOpacity` — source/engine/nodes/effects/particleEmitter2D.lua:63
- `getRenderWorldMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:111
- `getWorldMatrix` — source/engine/nodes/effects/particleEmitter2D.lua:107
- `initialize` — source/engine/nodes/effects/particleEmitter2D.lua:36
- `mount` — source/engine/nodes/effects/particleEmitter2D.lua:48
- `setSeed` — source/engine/nodes/effects/particleEmitter3D.lua:146
