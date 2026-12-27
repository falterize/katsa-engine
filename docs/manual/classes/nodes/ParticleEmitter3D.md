# ParticleEmitter3D

*Node class*

Emits 3D particles with shapes, forces, colour and size curves, and blend modes.

```lua
-- fragment
world:create('ParticleEmitter3D', { position = { 0, 1, 0 } })
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (46)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off here or on any ancestor: no new particles; disabledBehavior decides whether the living ones finish or are cleared. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| pixelate | boolean | false | — | — |  |  | Draw with nearest-neighbour sampling instead of smoothing. |
| adornee | nil | — | — | — |  |  | Independent emission support. None uses spatial Parent. Ownership and cleanup still follow Parent. |
| supportStatus | string | 'Ready' | — | — |  |  | Read-only text telling whether the current hardware can do this. |
| acceleration | table | {0, 0, 0} | — | — |  |  | Constant acceleration of particles. |
| angularSpeed | table | {-45, 45} | — | — |  |  | Minimum and maximum rotation speed in degrees per second. |
| atlasEnabled | boolean | false | — | — |  |  | Plays the atlas animation. |
| attractionEnabled | boolean | false | — | — |  |  | Pulls particles toward `attractionPoint`. |
| blendMode | string | 'Alpha' | — | — | Alpha, Add, Multiply |  | How particle colours blend with the scene. |
| brightness | number | 1 | 0 | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| castShadow | boolean | false | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| collisionEnabled | boolean | false | — | — |  |  | Optional point-segment physics raycasts, sharing a bounded update budget. No rigid body per particle. |
| direction | userdata | Vector3(0, 1, 0) | — | — |  |  | Emission direction. |
| disabledBehavior | string | 'Drain' | — | — | Drain, Clear |  | Drain: stop automatic births and let particles finish; Clear: immediately remove existing particles. |
| drag | number | 0 | — | — |  |  | Per-second velocity relaxation toward wind; 0 gives no wind drag. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | How the image is fitted to the node (for example stretch or tile). |
| gravityScale | number | 0 | — | — |  |  | Dimensionless multiplier of the world-space gravity vector. 0 disables gravity; negative values repel upward. |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | How the image is interpreted: single image, atlas cell or XML sprite. |
| lifetime | table | {1, 2} | — | — |  |  | Seconds: randomized Min / Max at birth. |
| lightInfluence | number | 0 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| liveCount | number | 0 | — | — |  |  | Current live particles. Runtime read-only. |
| maxDistance | number | 600 | 0 | — |  |  | World-unit render cutoff per particle; 0 disables it. OffscreenBehavior controls simulation outside the camera view. |
| maxParticles | number | 512 | 0 | 16384 |  |  | Birth cap, further limited by the shared MaxParticles budget. Existing particles drain after lowering it. |
| offscreenBehavior | string | 'Pause' | — | — | Pause, Simulate |  | Pause stops simulation, births and collision queries outside the camera view. Simulate preserves continuous offscreen physics. Existing world-space particles also participate in visibility. |
| orientation | string | 'Camera' | — | — | Camera, Velocity, Axes |  | How particles face the camera. |
| rate | number | 30 | — | — |  |  | Births per second, controlled directly by Rate. |
| receiveShadow | boolean | false | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| seed | number | 1 | 0 | 2147483647 |  |  | Random seed of the emitter. |
| shape | string | 'Point' | — | — | Point, Box, Sphere, Disc, Cylinder |  | Shape of the collider or emitter. |
| simulationSpace | string | 'World' | — | — | World, Local |  | Local (LockedOnPart): existing particles follow the emitter/attachment position, rotation and scale. World: existing particles stay in world space. Changes affect new births. |
| speed | table | {5, 15} | 0 | — |  |  | Local units per second: Min / Max at birth. |
| spread | number | 25 | — | — |  |  | Cone half-angle in degrees, 0 to 180. |
| startRotation | table | {0, 360} | — | — |  |  | Minimum and maximum starting rotation in degrees. |
| startSize | table | {4, 8} | — | — |  |  | Full quad width/height in world units at birth, before the lifetime `size` binding. |
| texture | string | 'assets/textures/engine/particles/soft.png' | — | — |  |  | Path of the particle texture. |
| useWorldGravity | boolean | true | — | — |  |  | Use Physics.gravity when present; otherwise use the emitter gravity vector. Disable to author an independent field. |
| windInfluence | number | 1 | — | — |  |  | How strongly the world wind moves the particles. |

## Own methods

- `clear` — source/engine/nodes/effects/particleEmitter3D.lua:213
- `emissionMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:178
- `emit` — source/engine/nodes/effects/particleEmitter3D.lua:205
- `getRenderWorldMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:200
- `getWorldMatrix` — source/engine/nodes/effects/particleEmitter3D.lua:195
- `initialize` — source/engine/nodes/effects/particleEmitter3D.lua:132
- `mount` — source/engine/nodes/effects/particleEmitter3D.lua:149
- `setAdornee` — source/engine/nodes/effects/particleEmitter3D.lua:172
- `setSeed` — source/engine/nodes/effects/particleEmitter3D.lua:222
<!-- generated:end -->
