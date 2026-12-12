# Spatial nodes and cameras

Node2D/Node3D groups, attachments and the cameras.


Node index: [Attachment2D](#attachment2d), [Attachment3D](#attachment3d), [Camera2D](#camera2d), [Camera3D](#camera3d), [Node2D](#node2d), [Node3D](#node3d), [RemoteTransform3D](#remotetransform3d), [World3D](#world3d)

### Attachment2D

A named point on a Node2D. Constraints and effects use attachments as endpoints.

Base class and inherited properties: [Node2D](spatial.md#node2d) → [Node](core.md#node).

### Attachment3D

A named point on a Node3D (a socket). Constraints and effects use attachments as endpoints.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

### Camera2D

The camera of a World2D: immediate follow, zoom, field of view and a reference height. Make it current with `world:setCurrentCamera(camera)`.

Base class and inherited properties: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `drawDistance` | number | `100000` | 0… | Largest distance from the camera that is drawn. |
| `followTarget` | node | — | — | Node the camera follows. |
| `fov` | number | `60` | 1…179 | Field of view in degrees. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `offset` | table | `{0, 0}` | — | BillboardUI anchor translation on support-local X/Y/Z axes, in world units. Ramp instead uses UDim2: Scale relative to the content area plus pixels. |
| `referenceHeight` | number | `720` | 1… | Height in pixels that corresponds to a zoom of 1. |
| `zoom` | number | `1` | 0.001… | Zoom factor, 1 is no zoom. |

Methods:

- `Camera2D:apply(width, height)`
- `Camera2D:getFocalLength()`
- `Camera2D:getVisibleSize(width, height)`
- `Camera2D:project(point)`
- `Camera2D:projectionScale(height)`
- `Camera2D:screenToWorld(x, y, width, height)`
- `Camera2D:setFocalLength(value)`
- `Camera2D:unproject(x, y)`
- `Camera2D:updateFollow()`
- `Camera2D:worldToScreen(x, y, width, height)`

### Camera3D

The camera of a World3D: perspective or orthographic projection, follow modes and pitch limits. Make it current with `world:setCurrentCamera(camera)`.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `projectionMode` | string | `Perspective` | `Perspective`, `Orthographic` | Perspective shrinks distant objects; Orthographic keeps a constant scale. |
| `fov` | number | `83.974424991633` | 1…179 | Vertical field of view in degrees. *Shown when `projectionMode` = `Perspective`.* |
| `orthoSize` | number | `10` | 0.001… | Visible height in orthographic mode (before zoom). *Shown when `projectionMode` = `Orthographic`.* |
| `zoom` | number | `1` | 0.01… | Zoom factor, 1 is no zoom. *Shown when `projectionMode` = `Orthographic`.* |
| `orthoNear` | number | — | — | Near clip plane in orthographic mode. Defaults to `-far`. *Shown when `projectionMode` = `Orthographic`.* |
| `near` | number | `1` | 0.001… | Perspective near clip distance; must be below far. *Shown when `projectionMode` = `Perspective`.* |
| `far` | number | `5000` | 0.002… | Far clip distance; must be above near. |
| `drawDistance` | number | `244.94897427832` | — | Largest distance from the camera that is drawn. |
| `followMode` | string | `Free` | `Free`, `FirstPerson`, `ThirdPerson` | Camera follow style. |
| `followTarget` | string | `''` | — | Node the camera follows. |
| `followDistance` | number | `75` | — | Distance to the followed target. |
| `followSensitivity` | number | `0.18` | — | Mouse sensitivity while following. |
| `followSmooth` | number | `12` | — | Smoothing speed of the follow motion. |
| `pitchMin` | number | `-80` | — | Lowest look angle in degrees. |
| `pitchMax` | number | `80` | — | Highest look angle in degrees. |

Methods:

- `Camera3D.checkFov(fov)`
- `Camera3D:getLookRotation()`
- `Camera3D:isOrthographic()`
- `Camera3D:look(dx, dy, sensitivity)`
- `Camera3D:move(x, z, y, dt, speed, verticalSpeed)`
- `Camera3D:pixelsPerUnitAt(depth)` — Screen pixels covered by one world unit at view depth z.
- `Camera3D:project(p)`
- `Camera3D:screenRay(x, y, origin, direction)` — World-space ray through a screen pixel. Perspective rays start at the eye; orthographic rays start on the near-parallel plane through the eye and share the forward direction. Fills and returns the optional out tables to keep picking allocation-free.
- `Camera3D:update(width, height)`
- `Camera3D:viewToScreen(x, y, z)` — Screen position of a view-space point; the caller handles near-plane clipping.
- `Camera3D:visible(position, radius)`
- `Camera3D:zoomBy(steps)` — Multiplies zoom by 1.1 per step (positive steps zoom in), clamped to a usable range.

### Node2D

Spatial group of a World2D: position, rotation and scale (Y up, counter-clockwise degrees), inherited by its children.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `position` | vector2 | `{0, 0}` | — | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| `rotation` | number | `0` | — | Rotation in degrees. |
| `scale` | vector2 | `{1, 1}` | — | Scale along each axis. |
| `size` | vector2 | `{32, 32}` | — | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |

Methods:

- `Node2D:getWorldPose()`
- `Node2D:getWorldTransform()` — Six affine components preserve rotated nonuniform groups, including shear. Native bodies retain rigid poses; the remaining linear transform is baked into fixtures.
- `Node2D:isVisible()`
- `Node2D:setWorldPose(x, y, angle)`

### Node3D

Spatial group of a World3D: position, rotation and scale inherited by its children.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `transparency` | number | `0` | — | 0 is opaque, 1 is invisible. |
| `position` | vector3 | `{0, 0, 0}` | — | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| `rotation` | vector3 | `{0, 0, 0}` | — | Rotation in degrees. |
| `scale` | vector3 | `{1, 1, 1}` | — | Scale along each axis. |
| `inheritScale` | boolean | — | — | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| `layerGroup` | string | — | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |

Methods:

- `Node3D:getEffectiveOpacity()`
- `Node3D:getLocalMatrix(out)`
- `Node3D:getLocalTransform()`
- `Node3D:getRenderWorldMatrix()` — Explicit visual transform: never changes Position/Rotation or the solver pose.
- `Node3D:getRenderWorldPosition(out)`
- `Node3D:getVisibilityState()` — Rendering needs both results; collect them in one ancestor traversal.
- `Node3D:getWorldCFrame()`
- `Node3D:getWorldMatrix()`
- `Node3D:getWorldPosition(out)`
- `Node3D:getWorldTransform()`
- `Node3D:isVisible()`
- `Node3D:pointToLocalSpace(point, out)`
- `Node3D:pointToWorldSpace(point, out)`
- `Node3D:setCFrame(frame)`
- `Node3D:setLocalMatrix(matrix)`
- `Node3D:setLocalTransform(transform)`
- `Node3D:setParent(parent, options)`
- `Node3D:setWorldCFrame(frame)`
- `Node3D:setWorldMatrix(matrix)`
- `Node3D:setWorldTransform(transform)`
- `Node3D:vectorToLocalSpace(vector, out)`
- `Node3D:vectorToWorldSpace(vector, out)`

### RemoteTransform3D

Pushes its pose (or the pose of `source`) onto another node every frame, so the target follows without becoming a child (like the Godot node of the same name).

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `source` | node | — | — | Node3D whose pose is copied. Empty: this node itself, so the node can sit under the source or anywhere else. |
| `target` | node | — | — | Node3D that receives the pose. It stays where it is in the hierarchy; it must not be this node or one of its ancestors. |
| `enabled` | boolean | `true` | — | Off: the target keeps its own pose. |
| `useGlobal` | boolean | `true` | — | On: the world pose is copied (the target ends up at the same place in the world). Off: the local pose is copied. |
| `updatePosition` | boolean | `true` | — | Copy the position to the target. |
| `updateRotation` | boolean | `true` | — | Copy the rotation to the target. |
| `updateScale` | boolean | `true` | — | Copy the scale to the target. Body3D scale cannot change after creation. |

Methods:

- `RemoteTransform3D:apply()` — Copies the pose now; returns true when the target moved.

### World3D

A 3D world: owns the Node3D tree, physics, lighting, audio and one Environment.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `currentCamera` | node | — | — | The camera that renders this world. |
| `timeScale` | number | `1` | — | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| `gravity` | number | — | 0… | Acceleration magnitude in world units per second squared. |
| `gravityDirection` | vector | — | — | World-space direction; normalized by the solver. Zero disables gravity. |

Methods:

- `World3D:create(name, properties, parent)` — Creates a node under `parent` (default: the world).
- `World3D:updateNodes(dt)` — Steps the world's scripts, animations, particles and other processed nodes by `dt` seconds (already scaled by this world's TimeScale).
- `World3D:setCurrentCamera(camera, seconds)` — Makes a Camera3D of this world current; `seconds` blends from the previous camera when it has a controller.
- `World3D:configure(values)` — Merges Environment settings (`{ sky = { enabled = false } }`) into this world; returns the world.
- `World3D:setInteractionSource(node)` — The Node3D that pick/hover range is measured from, for example the player.
- `World3D:registerNodeType(name, definition)` — Defines a custom node class for this world.
- `World3D.environment`, `World3D.resources`, `World3D.prefabs`, `World3D.byName`, `World3D.lights`, `World3D.particles`, `World3D.shaderLayers`, `World3D.layerGroups`, `World3D.audio` — The world's services (read only); `World3D.physics` is read and written (`world3D.physics = scene.physics3D`).
- `World3D:advance(dt)` — For a World3D with no scene to step it (a nested viewport): its physics, UI, nodes and cameras by its own TimeScale, like `World2D:advance`.

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 3 of 13

[← Core nodes](core.md) · [Contents](../../book/README.md) · [Rendering nodes →](rendering.md)
<!-- /book:nav -->
