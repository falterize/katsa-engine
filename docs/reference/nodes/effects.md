# Particles and ribbons

Particle emitters and ribbons.


Node index: [Beam3D](#beam3d), [ParticleEmitter2D](#particleemitter2d), [ParticleEmitter3D](#particleemitter3d), [Trail3D](#trail3d)

### Beam3D

Textured ribbon between two attachments along a cubic Bezier curve.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `atlasAnimation` | string | `''` | — | Name of the clip to play from the XML manifest. *Shown when `imageMode` = `XML`.* |
| `atlasEnabled` | boolean | `false` | — | Plays the atlas animation. *Shown when `imageMode` is one of `Decal`, `Atlas`.* |
| `atlasFPS` | number | `12` | — | Frames per second of atlas animation. *Shown when `atlasEnabled` = `true`.* |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{1, 1}` | — | Columns and rows of the atlas image. *Shown when the node state allows it.* |
| `atlasLoop` | boolean | `true` | — | Whether the atlas animation restarts at the end. *Shown when `atlasEnabled` = `true`.* |
| `attachment0` | node | — | — | Start of the beam: any Node3D (an Attachment3D is not required). The curve leaves along its X axis. |
| `attachment1` | node | — | — | End of the beam: any Node3D. |
| `brightness` | number | `1` | 0… | Colour multiplier applied after lighting. 1 keeps the colour, 0 is black, values above 1 brighten. |
| `castShadow` | boolean | `false` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `color` | color | `{1, 1, 1}` | — | Colour of the node. |
| `curveSize0` | number | `0` | — | Distance of the first Bezier control point along attachment0 X axis. |
| `curveSize1` | number | `0` | — | Distance of the second Bezier control point along attachment1 X axis. |
| `faceCamera` | boolean | `true` | — | On: the ribbon always turns its width toward the camera. Off: a flat strip that keeps the orientation of its attachments. |
| `fitMode` | string | `Stretch` | `Fit`, `Crop`, `Stretch` | How the image is fitted to the node (for example stretch or tile). *Shown when `imageMode` is one of `Decal`, `Atlas`, `XML`.* |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `lightEmission` | number | `0` | 0…1 | 0 blends normally, 1 adds the colour to the scene (glow). Values between mix both. |
| `lightInfluence` | number | `0` | 0…1 | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| `maxDistance` | number | `0` | 0… | Render cutoff distance from the camera in world units; 0 disables it. |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `receiveShadow` | boolean | `false` | — | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| `ribbonKind` | string | `Beam3D` | — | Whether the ribbon is a Beam3D or a Trail3D. *Shown when the node state allows it.* |
| `segments` | number | `10` | 1…128 | Straight pieces the curve is cut into. A straight beam needs only 1. |
| `shadowAlphaCutoff` | number | `0.1` | 0…1 | Shadow pass only: texels more transparent than this cast no shadow, so a soft edge does not produce a hard shadow. It never changes how the node is drawn. *Shown when `castShadow` = `true`.* |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `texture` | string | `white` | — | Image path, for example scene://textures/trail.png. Empty or missing files render the diagnostic checker. Use pixelate for nearest filtering. |
| `textureLength` | number | `4` | — | World units covered by one image repeat (Wrap and Static). *Shown when the node state allows it.* |
| `textureMode` | string | `Stretch` | `Stretch`, `Wrap`, `Static` | Stretch: the image covers the whole ribbon. Wrap: it repeats every textureLength units and moves with the ribbon. Static: it repeats in world space and stays put while the ribbon moves. Tiles, Texture, Atlas and XML image modes always use their own mapping. *Shown when `imageMode` is one of `Decal`.* |
| `textureOffset` | vector2 | `{0, 0}` | — | Shifts the texture coordinates. *Shown when `imageMode` = `Texture`.* |
| `textureSize` | vector2 | `{32, 32}` | — | Texture repetition size along surface U/V, in world units. Object resize changes repeat count. *Shown when `imageMode` = `Texture`.* |
| `textureSpeed` | number | `0` | — | Scroll speed of the image along the ribbon in repeats per second. |
| `tileOffset` | vector2 | `{0, 0}` | — | Shifts the tiling. *Shown when `imageMode` = `Tiles`.* |
| `tileSize` | table | `{0, 32, 0, 32}` | — | Tiles mode: size of one tile as a UDim2 (a share of the area plus logical pixels). World-space nodes convert their area with canvasPixelsPerUnit. *Shown when `imageMode` = `Tiles`.* |
| `width0` | number | `1` | 0… | Beam width at attachment0, in world units. |
| `width1` | number | `1` | 0… | Beam width at attachment1, in world units. |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |
| `zOffset` | number | `0` | — | World units added to the sorting depth. Positive values draw the ribbon earlier (behind other transparent objects). |
| `rampBindings` | table | — | — | Creation only: curves along the ribbon 0..1 (width, transparency, color), kept by its Ramp child. |

### ParticleEmitter2D

Particle emitter of a World2D: emission shape, lifetime, motion, collisions and attraction.

Base class and inherited properties: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `acceleration` | table | `{0, 0}` | — | Constant acceleration of particles. |
| `adornee` | node | — | — | Optional emission support in the same World2D; ownership follows Parent. |
| `angularSpeed` | table | `{-45, 45}` | — | Minimum and maximum rotation speed in degrees per second. |
| `atlasAnimation` | string | `''` | — | Name of the clip to play from the XML manifest. *Shown when `imageMode` = `XML`.* |
| `atlasEnabled` | boolean | `false` | — | Plays the atlas animation. |
| `atlasFPS` | number | `16` | — | Frames per second of atlas animation. *Shown when `atlasEnabled` = `true`.* |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{4, 4}` | — | Columns and rows of the atlas image. *Shown when the node state allows it.* |
| `atlasLoop` | boolean | `true` | — | Whether the atlas animation restarts at the end. *Shown when `atlasEnabled` = `true`.* |
| `attractionEnabled` | boolean | `false` | — | Pulls particles toward `attractionPoint`. |
| `attractionPoint` | table | `{0, 30}` | — | Point particles are pulled toward. *Shown when `attractionEnabled` = `true`.* |
| `attractionRange` | number | `200` | — | Distance within which particles are attracted. *Shown when `attractionEnabled` = `true`.* |
| `attractionSoftening` | number | `10` | — | Softening distance that avoids a singularity at the point. *Shown when `attractionEnabled` = `true`.* |
| `attractionStrength` | number | `30` | — | Strength of the pull. *Shown when `attractionEnabled` = `true`.* |
| `axisRight` | table | `{1, 0}` | — | Right axis of the emission plane. *Shown when `orientation` = `Axes`.* |
| `axisUp` | table | `{0, 1}` | — | Up axis of the emission plane. *Shown when `orientation` = `Axes`.* |
| `blendMode` | string | `Alpha` | `Alpha`, `Add`, `Multiply` | How particle colours blend with the scene. |
| `brightness` | number | `1` | 0… | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| `collisionEnabled` | boolean | `false` | — | Particles collide with the world. |
| `collisionFriction` | number | `0.15` | — | Friction of particle collisions. *Shown when `collisionEnabled` = `true`.* |
| `collisionGroup` | string | `Default` | `Default` | Collision group name; groups decide which bodies collide. *Shown when `collisionEnabled` = `true`.* |
| `collisionResponse` | string | `Bounce` | `Bounce`, `Kill` | What a particle does when it hits something. *Shown when `collisionEnabled` = `true`.* |
| `direction` | table | `{0, 1}` | — | Emission direction. |
| `disabledBehavior` | string | `Drain` | `Drain`, `Clear` | What live particles do when the emitter is disabled. |
| `drag` | number | `0` | — | Slows particles down over time. |
| `gravity` | table | `{0, -196.2}` | — | Acceleration magnitude in world units per second squared. *Shown when `useWorldGravity` = `false`.* |
| `gravityScale` | number | `0` | — | Multiplier of the world gravity for this body. |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `lifetime` | table | `{1, 2}` | — | Minimum and maximum particle lifetime in seconds. |
| `lightInfluence` | number | `0` | 0…1 | How much scene lighting affects the result. |
| `liveCount` | number | `0` | — | Read-only count of live particles. |
| `maxDistance` | number | `0` | 0… | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| `maxParticles` | number | `512` | 0…16384 | Most particles alive at once. |
| `offscreenBehavior` | string | `Pause` | `Pause`, `Simulate` | What the emitter does while it is off screen. |
| `orientation` | string | `Camera` | `Camera`, `Velocity`, `Axes` | How particles face the camera. |
| `rate` | number | `30` | — | Particles emitted per second. |
| `restitution` | number | `0.4` | 0… | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. *Shown when `collisionEnabled` = `true`.* |
| `seed` | number | `1` | 0…2147483647 | Random seed of the emitter. |
| `shape` | string | `Point` | `Point`, `Box`, `Disc`, `Line` | Shape of the collider or emitter. |
| `shapeSize` | table | `{32, 32}` | — | Size of the emission shape. *Shown when `shape` is one of `Box`, `Sphere`, `Disc`, `Cylinder`.* |
| `simulationSpace` | string | `World` | `World`, `Local` | Local (LockedOnPart): existing particles follow the emitter/attachment position, rotation and scale. World: existing particles stay in world space. Changes affect new births. |
| `speed` | table | `{40, 100}` | 0… | Speed. |
| `spread` | number | `25` | — | Cone angle of the emission in degrees. |
| `startRotation` | table | `{0, 360}` | — | Minimum and maximum starting rotation in degrees. |
| `startSize` | table | `{8, 16}` | — | Minimum and maximum starting size. |
| `surfaceOnly` | boolean | `false` | — | Emit only from the surface of the emitter shape. *Shown when `shape` is one of `Box`, `Sphere`, `Disc`, `Cylinder`.* |
| `texture` | string | `assets/textures/engine/particles/soft.png` | — | Path of the particle texture. |
| `useWorldGravity` | boolean | `true` | — | Apply the world gravity to the particles. |
| `windInfluence` | number | `1` | — | How strongly the world wind moves the particles. |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |
| `layerGroup` | string | `Default` | — | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `lifetimeBindings` | table | — | — | Creation only: curves over the particle age 0..1 for size, transparency and color, kept by the LifetimeRamp child. |

Methods:

- `ParticleEmitter2D:clear()` — Removes every live particle of the emitter.
- `ParticleEmitter2D:emissionMatrix(render)` — Returns the matrix particles are emitted from: the node pose, or its adornee when one is set. render selects the interpolated pose.
- `ParticleEmitter2D:emit(count)` — Emits count particles at once: emitter:emit(20).
- `ParticleEmitter2D:getEffectiveOpacity()` — Returns the opacity of the emitter: 1 minus the transparency of it and its visible ancestors; 0 when one of them is hidden.
- `ParticleEmitter2D:getRenderWorldMatrix()` — Returns the interpolated world matrix the emitter is drawn from this frame.
- `ParticleEmitter2D:getWorldMatrix()` — Returns the world matrix the emitter emits from this physics step.
- `ParticleEmitter2D:setSeed(seed)` — Seeds the random generator of the emitter, so the same seed gives the same particles.

### ParticleEmitter3D

Particle emitter of a World3D: emission shape, lifetime, motion, collisions and billboard options.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `acceleration` | table | `{0, 0, 0}` | — | Constant acceleration of particles. |
| `adornee` | node | — | — | Independent emission support. None uses spatial Parent. Ownership and cleanup still follow Parent. |
| `angularSpeed` | table | `{-45, 45}` | — | Minimum and maximum rotation speed in degrees per second. |
| `atlasAnimation` | string | `''` | — | Name of the clip to play from the XML manifest. *Shown when `imageMode` = `XML`.* |
| `atlasEnabled` | boolean | `false` | — | Plays the atlas animation. |
| `atlasFPS` | number | `16` | — | Frames per second of atlas animation. *Shown when `atlasEnabled` = `true`.* |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{4, 4}` | — | Columns and rows of the atlas image. *Shown when the node state allows it.* |
| `atlasLoop` | boolean | `true` | — | Whether the atlas animation restarts at the end. *Shown when `atlasEnabled` = `true`.* |
| `attractionEnabled` | boolean | `false` | — | Pulls particles toward `attractionPoint`. |
| `attractionPoint` | table | `{0, 30, 0}` | — | World-space target position, independent of emitter/parent rotation. *Shown when `attractionEnabled` = `true`.* |
| `attractionRange` | number | `200` | — | Distance within which particles are attracted. *Shown when `attractionEnabled` = `true`.* |
| `attractionSoftening` | number | `10` | — | Positive world-unit radius: acceleration is strength / (1 + (distance/radius)^2). *Shown when `attractionEnabled` = `true`.* |
| `attractionStrength` | number | `30` | — | Acceleration at the target in world units/second squared, softened with distance. *Shown when `attractionEnabled` = `true`.* |
| `axisRight` | table | `{1, 0, 0}` | — | Right axis of the emission plane. *Shown when `orientation` = `Axes`.* |
| `axisUp` | table | `{0, 1, 0}` | — | Up axis of the emission plane. *Shown when `orientation` = `Axes`.* |
| `blendMode` | string | `Alpha` | `Alpha`, `Add`, `Multiply` | How particle colours blend with the scene. |
| `brightness` | number | `1` | 0… | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| `castShadow` | boolean | `false` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `collisionEnabled` | boolean | `false` | — | Optional point-segment physics raycasts, sharing a bounded update budget. No rigid body per particle. |
| `collisionFriction` | number | `0.15` | — | Friction of particle collisions. *Shown when `collisionEnabled` = `true`.* |
| `collisionGroup` | string | `Default` | `Default` | Collision group name; groups decide which bodies collide. *Shown when `collisionEnabled` = `true`.* |
| `collisionResponse` | string | `Bounce` | `Bounce`, `Kill` | What a particle does when it hits something. *Shown when `collisionEnabled` = `true`.* |
| `direction` | vector3 | `{0, 1, 0}` | — | Emission direction. |
| `disabledBehavior` | string | `Drain` | `Drain`, `Clear` | Drain: stop automatic births and let particles finish; Clear: immediately remove existing particles. |
| `drag` | number | `0` | — | Per-second velocity relaxation toward wind; 0 gives no wind drag. |
| `fitMode` | string | `Stretch` | `Fit`, `Crop`, `Stretch` | How the image is fitted to the node (for example stretch or tile). *Shown when `imageMode` is one of `Decal`, `Atlas`, `XML`.* |
| `gravity` | table | `{0, -196.2, 0}` | — | Acceleration magnitude in world units per second squared. *Shown when `useWorldGravity` = `false`.* |
| `gravityScale` | number | `0` | — | Dimensionless multiplier of the world-space gravity vector. 0 disables gravity; negative values repel upward. |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `lifetime` | table | `{1, 2}` | — | Seconds: randomized Min / Max at birth. |
| `lightInfluence` | number | `0` | 0…1 | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| `liveCount` | number | `0` | — | Current live particles. Runtime read-only. |
| `maxDistance` | number | `600` | 0… | World-unit render cutoff per particle; 0 disables it. OffscreenBehavior controls simulation outside the camera view. |
| `maxParticles` | number | `512` | 0…16384 | Birth cap, further limited by the shared MaxParticles budget. Existing particles drain after lowering it. |
| `offscreenBehavior` | string | `Pause` | `Pause`, `Simulate` | Pause stops simulation, births and collision queries outside the camera view. Simulate preserves continuous offscreen physics. Existing world-space particles also participate in visibility. |
| `orientation` | string | `Camera` | `Camera`, `Velocity`, `Axes` | How particles face the camera. |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `rate` | number | `30` | — | Births per second, controlled directly by Rate. |
| `receiveShadow` | boolean | `false` | — | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| `restitution` | number | `0.4` | 0… | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. *Shown when `collisionEnabled` = `true`.* |
| `seed` | number | `1` | 0…2147483647 | Random seed of the emitter. |
| `shadowAlphaCutoff` | number | `0.1` | 0…1 | Shadow pass only: texels more transparent than this cast no shadow, so a soft edge does not produce a hard shadow. It never changes how the node is drawn. *Shown when `castShadow` = `true`.* |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `shadowMaxParticles` | number | `128` | — | Most particles that are written into the shadow maps per frame. *Shown when `castShadow` = `true`.* |
| `shape` | string | `Point` | `Point`, `Box`, `Sphere`, `Disc`, `Cylinder` | Shape of the collider or emitter. |
| `shapeSize` | table | `{10, 10, 10}` | — | Full local X/Y/Z extents; cylinder/disc radii are half X/Z. *Shown when `shape` is one of `Box`, `Sphere`, `Disc`, `Cylinder`.* |
| `simulationSpace` | string | `World` | `World`, `Local` | Local (LockedOnPart): existing particles follow the emitter/attachment position, rotation and scale. World: existing particles stay in world space. Changes affect new births. |
| `speed` | table | `{5, 15}` | 0… | Local units per second: Min / Max at birth. |
| `spread` | number | `25` | — | Cone half-angle in degrees, 0 to 180. |
| `startRotation` | table | `{0, 360}` | — | Minimum and maximum starting rotation in degrees. |
| `startSize` | table | `{4, 8}` | — | Full quad width/height in world units at birth, before the lifetime `size` binding. |
| `supportStatus` | string | `Ready` | — | Read-only text telling whether the current hardware can do this. |
| `surfaceOnly` | boolean | `false` | — | Emit only from the surface of the emitter shape. *Shown when `shape` is one of `Box`, `Sphere`, `Disc`, `Cylinder`.* |
| `texture` | string | `assets/textures/engine/particles/soft.png` | — | Path of the particle texture. |
| `textureOffset` | vector2 | `{0, 0}` | — | Shifts the texture coordinates. *Shown when `imageMode` = `Texture`.* |
| `textureSize` | vector2 | `{32, 32}` | — | Texture repetition size along surface U/V, in world units. Object resize changes repeat count. *Shown when `imageMode` = `Texture`.* |
| `tileOffset` | vector2 | `{0, 0}` | — | Shifts the tiling. *Shown when `imageMode` = `Tiles`.* |
| `tileSize` | table | `{0, 32, 0, 32}` | — | Tiles mode: size of one tile as a UDim2 (a share of the area plus logical pixels). World-space nodes convert their area with canvasPixelsPerUnit. *Shown when `imageMode` = `Tiles`.* |
| `useWorldGravity` | boolean | `true` | — | Use Physics.gravity when present; otherwise use the emitter gravity vector. Disable to author an independent field. |
| `windInfluence` | number | `1` | — | How strongly the world wind moves the particles. |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |
| `lifetimeBindings` | table | — | — | Creation only: curves over the particle age 0..1 for size, transparency and color, kept by the LifetimeRamp child. |

Methods:

- `ParticleEmitter3D:clear()` — Removes every live particle of the emitter.
- `ParticleEmitter3D:emissionMatrix(render)` — Returns the matrix particles are emitted from: the node pose, or its adornee when one is set. render selects the interpolated pose.
- `ParticleEmitter3D:emit(count)` — Emits count particles at once: emitter:emit(20).
- `ParticleEmitter3D:getRenderWorldMatrix()` — Returns the interpolated world matrix the emitter is drawn from this frame.
- `ParticleEmitter3D:getWorldMatrix()` — Returns the world matrix the emitter emits from this physics step.
- `ParticleEmitter3D:setAdornee(node)` — Sets the adornee: the node (or surface) the emitter is attached to instead of its parent; nil clears it.
- `ParticleEmitter3D:setSeed(seed)` — Seeds the random generator of the emitter, so the same seed gives the same particles.

### Trail3D

Ribbon that follows a moving node and fades behind it.

Example from the source:

```text
Single  one node (attachment0, or the Trail3D itself) is the centre; the trail always turns its
        width toward the camera and `width` sets the width.
Dual    two nodes mark the top and bottom edge like a Roblox Trail; their distance is the width.
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `atlasAnimation` | string | `''` | — | Name of the clip to play from the XML manifest. *Shown when `imageMode` = `XML`.* |
| `atlasEnabled` | boolean | `false` | — | Plays the atlas animation. *Shown when `imageMode` is one of `Decal`, `Atlas`.* |
| `atlasFPS` | number | `12` | — | Frames per second of atlas animation. *Shown when `atlasEnabled` = `true`.* |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{1, 1}` | — | Columns and rows of the atlas image. *Shown when the node state allows it.* |
| `atlasLoop` | boolean | `true` | — | Whether the atlas animation restarts at the end. *Shown when `atlasEnabled` = `true`.* |
| `attachment0` | node | — | — | Single: the node the trail follows (empty = this Trail3D). Dual: top edge. Any Node3D works, an Attachment3D is not required. |
| `attachment1` | node | — | — | Dual mode only: bottom edge of the trail. *Shown when `trailMode` = `Dual`.* |
| `breakDistance` | number | `10` | 0… | A jump longer than this (teleport) clears the trail instead of stretching it. 0 disables. |
| `brightness` | number | `1` | 0… | Colour multiplier applied after lighting. 1 keeps the colour, 0 is black, values above 1 brighten. |
| `castShadow` | boolean | `false` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `color` | color | `{1, 1, 1}` | — | Colour of the node. |
| `faceCamera` | boolean | `true` | — | Dual mode: on turns the width toward the camera, off keeps the orientation of the two nodes. Single mode always faces the camera. *Shown when `trailMode` = `Dual`.* |
| `fitMode` | string | `Stretch` | `Fit`, `Crop`, `Stretch` | How the image is fitted to the node (for example stretch or tile). *Shown when `imageMode` is one of `Decal`, `Atlas`, `XML`.* |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `lifetime` | number | `1.5` | 0.01… | Seconds a point of the trail lives. |
| `lightEmission` | number | `0` | 0…1 | 0 blends normally, 1 adds the colour to the scene (glow). Values between mix both. |
| `lightInfluence` | number | `0` | 0…1 | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| `maxDistance` | number | `0` | 0… | Render cutoff distance from the camera in world units; 0 disables it. |
| `maxLength` | number | `0` | 0… | Longest path kept behind the head in world units; 0 is unlimited. |
| `maxPoints` | number | `256` | 2…1024 | Hard cap on stored points (memory bound). |
| `minLength` | number | `0.1` | 0… | World units the node must move before a new point is stored. Larger values give angular but cheaper trails. |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `receiveShadow` | boolean | `false` | — | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| `ribbonKind` | string | `Trail3D` | — | Whether the ribbon is a Beam3D or a Trail3D. *Shown when the node state allows it.* |
| `shadowAlphaCutoff` | number | `0.1` | 0…1 | Shadow pass only: texels more transparent than this cast no shadow, so a soft edge does not produce a hard shadow. It never changes how the node is drawn. *Shown when `castShadow` = `true`.* |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `texture` | string | `white` | — | Image path, for example scene://textures/trail.png. Empty or missing files render the diagnostic checker. Use pixelate for nearest filtering. |
| `textureLength` | number | `1` | — | World length covered by one texture repeat. *Shown when the node state allows it.* |
| `textureMode` | string | `Stretch` | `Stretch`, `Wrap`, `Static` | Stretch: the image covers the whole ribbon. Wrap: it repeats every textureLength units and moves with the ribbon. Static: it repeats in world space and stays put while the ribbon moves. Tiles, Texture, Atlas and XML image modes always use their own mapping. *Shown when `imageMode` is one of `Decal`.* |
| `textureOffset` | vector2 | `{0, 0}` | — | Shifts the texture coordinates. *Shown when `imageMode` = `Texture`.* |
| `textureSize` | vector2 | `{32, 32}` | — | Texture repetition size along surface U/V, in world units. Object resize changes repeat count. *Shown when `imageMode` = `Texture`.* |
| `textureSpeed` | number | `0` | — | Scroll speed of the image along the ribbon in repeats per second. |
| `tileOffset` | vector2 | `{0, 0}` | — | Shifts the tiling. *Shown when `imageMode` = `Tiles`.* |
| `tileSize` | table | `{0, 32, 0, 32}` | — | Tiles mode: size of one tile as a UDim2 (a share of the area plus logical pixels). World-space nodes convert their area with canvasPixelsPerUnit. *Shown when `imageMode` = `Tiles`.* |
| `trailMode` | string | `Single` | `Single`, `Dual` | Single: follow one node, always facing the camera. Dual: two nodes mark the top and bottom of the trail (Roblox style). |
| `width` | number | `0.5` | 0… | Single mode: width of the trail in world units. *Shown when `trailMode` = `Single`.* |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |
| `zOffset` | number | `0` | — | World units added to the sorting depth. Positive values draw the ribbon earlier (behind other transparent objects). |
| `rampBindings` | table | — | — | Creation only: curves along the ribbon 0..1 (width, transparency, color), kept by its Ramp child. |

Methods:

- `Trail3D:clear()` — Removes every stored point; the trail grows again from the current pose.
