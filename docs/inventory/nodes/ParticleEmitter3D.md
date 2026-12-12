# ParticleEmitter3D

Base chain: Node3D → Node

## Properties (46)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| acceleration | table | {0, 0, 0} | — | — |  |  | NO HINT |
| adornee | nil | — | — | — |  |  | Independent emission support. None uses spatial Parent. Ownership and cleanup still follow Parent. |
| angularSpeed | table | {-45, 45} | — | — |  |  | NO HINT |
| atlasEnabled | boolean | false | — | — |  |  | NO HINT |
| attractionEnabled | boolean | false | — | — |  |  | NO HINT |
| blendMode | string | 'Alpha' | — | — | Alpha, Add, Multiply |  | NO HINT |
| brightness | number | 1 | 0 | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| castShadow | boolean | false | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| collisionEnabled | boolean | false | — | — |  |  | Optional point-segment physics raycasts, sharing a bounded update budget. No rigid body per particle. |
| direction | userdata | Vector3(0, 1, 0) | — | — |  |  | NO HINT |
| disabledBehavior | string | 'Drain' | — | — | Drain, Clear |  | Drain: stop automatic births and let particles finish; Clear: immediately remove existing particles. |
| drag | number | 0 | — | — |  |  | Per-second velocity relaxation toward wind; 0 gives no wind drag. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | NO HINT |
| gravityScale | number | 0 | — | — |  |  | Dimensionless multiplier of the world-space gravity vector. 0 disables gravity; negative values repel upward. |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | NO HINT |
| lifetime | table | {1, 2} | — | — |  |  | Seconds: randomized Min / Max at birth. |
| lightInfluence | number | 0 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| liveCount | number | 0 | — | — |  |  | Current live particles. Runtime read-only. |
| maxDistance | number | 600 | — | — |  |  | World-unit render cutoff per particle; 0 disables it. OffscreenBehavior controls simulation outside the camera view. |
| maxParticles | number | 512 | — | — |  |  | Birth cap, further limited by the shared MaxParticles budget. Existing particles drain after lowering it. |
| offscreenBehavior | string | 'Pause' | — | — | Pause, Simulate |  | Pause stops simulation, births and collision queries outside the camera view. Simulate preserves continuous offscreen physics. Existing world-space particles also participate in visibility. |
| orientation | string | 'Camera' | — | — | Camera, Velocity, Axes |  | NO HINT |
| pixelate | boolean | false | — | — |  |  | NO HINT |
| rate | number | 30 | — | — |  |  | Births per second, controlled directly by Rate. |
| receiveShadow | boolean | false | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| seed | number | 1 | — | — |  |  | NO HINT |
| shape | string | 'Point' | — | — | Point, Box, Sphere, Disc, Cylinder |  | NO HINT |
| simulationSpace | string | 'World' | — | — | World, Local |  | Local (LockedOnPart): existing particles follow the emitter/attachment position, rotation and scale. World: existing particles stay in world space. Changes affect new births. |
| speed | table | {5, 15} | — | — |  |  | Local units per second: Min / Max at birth. |
| spread | number | 25 | — | — |  |  | Cone half-angle in degrees, 0 to 180. |
| startRotation | table | {0, 360} | — | — |  |  | NO HINT |
| startSize | table | {4, 8} | — | — |  |  | Full quad width/height in world units at birth, before sizeCurve. |
| supportStatus | string | 'Ready' | — | — |  |  | NO HINT |
| texture | string | 'assets/textures/engine/particles/soft.png' | — | — |  |  | NO HINT |
| useWorldGravity | boolean | true | — | — |  |  | Use Physics.gravity when present; otherwise use the emitter gravity vector. Disable to author an independent field. |
| windInfluence | number | 1 | — | — |  |  | NO HINT |

## Own methods

- `clear` — source/engine/nodes/effects/particleEmitter3D.lua:138
- `emissionMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:106
- `emit` — source/engine/nodes/effects/particleEmitter3D.lua:130
- `getRenderWorldMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:126
- `getWorldMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:122
- `initialize` — source/engine/nodes/effects/particleEmitter3D.lua:67
- `mount` — source/engine/nodes/effects/particleEmitter3D.lua:84
- `setAdornee` — source/engine/nodes/effects/particleEmitter3D.lua:102
- `setSeed` — source/engine/nodes/effects/particleEmitter3D.lua:146
