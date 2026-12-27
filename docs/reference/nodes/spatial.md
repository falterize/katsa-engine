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

```lua
-- example
local camera = ui:create('Camera2D', { position = { 640, 360 }, zoom = 2 })
ui:setCurrentCamera(camera)
```

Base class and inherited properties: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `drawDistance` | number | `100000` | 0… | Largest distance from the camera that is drawn. |
| `followTarget` | node | — | — | Node the camera follows. |
| `fov` | number | `60` | 1…179 | Field of view in degrees. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `offset` | table | `{0, 0}` | — | Added to the followed position, in world units {x, y}: the camera looks this far from its target (or from its own position without a target). |
| `referenceHeight` | number | `720` | 1… | Height in pixels that corresponds to a zoom of 1. |
| `zoom` | number | `1` | 0.001… | Zoom factor, 1 is no zoom. |

Methods:

- `Camera2D:apply(width, height)` — Applies the camera transform (centre, zoom, rotation) to the graphics state for a view of width x height pixels.
- `Camera2D:getFocalLength()` — Returns the focal length in pixels that matches fov for the reference height.
- `Camera2D:getVisibleSize(width, height)` — Returns the width and height of the world area the camera shows in a view of width x height pixels, in world units.
- `Camera2D:project(point)` — Converts a world point { x, y } to a pixel of the window: returns x, y, like Camera3D:project. The layout scale and offset of the camera's 2D world are applied (`layoutMode = 'Fit'`).
- `Camera2D:projectionScale(height)` — Returns the pixels per world unit for a view of that height, from zoom and fov. Both must be finite and positive.
- `Camera2D:screenToWorld(x, y, width, height)` — Converts a screen point to a world point for a view of width x height pixels: returns x, y.
- `Camera2D:setFocalLength(value)` — Sets fov so the camera has this focal length in pixels at the reference height.
- `Camera2D:unproject(x, y)` — Converts a pixel of the window (a pointer position) to a world point { x, y }.
- `Camera2D:updateFollow()` — Moves the camera to its follow target (plus offset), using the target's interpolated pose. The world calls it every frame after physics.
- `Camera2D:worldToScreen(x, y, width, height)` — Converts a world point to a screen point for a view of width x height pixels: returns x, y.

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
| `drawDistance` | number | `244.94897427832` | 1… | Largest distance from the camera that is drawn. |
| `followMode` | string | `Free` | `Free`, `FirstPerson`, `ThirdPerson` | Camera follow style. |
| `followTarget` | string | `''` | — | Node the camera follows. |
| `followDistance` | number | `75` | 0… | Distance to the followed target. |
| `followSensitivity` | number | `0.18` | 0…10 | Mouse sensitivity while following. |
| `followSmooth` | number | `12` | 0…120 | Smoothing speed of the follow motion. |
| `pitchMin` | number | `-80` | -89…89 | Lowest look angle in degrees. |
| `pitchMax` | number | `80` | -89…89 | Highest look angle in degrees. |
| `pitchLimit` | number | — | 0…89 | Largest up or down look angle in degrees for `look` on a Free camera; empty means no limit. |

Methods:

- `Camera3D:canSee(position, radius)` — Returns true when a sphere (world position and radius) may be inside the view frustum.
- `Camera3D:checkFov(fov)` — Raises an error unless fov is a number between 0 and 180 degrees (exclusive).
- `Camera3D:getLookRotation()` — Returns the pitch, yaw and roll {x, y, 0} in degrees of the direction the camera looks, in the rotation convention of every Node3D (positive pitch looks down, positive yaw turns left), so it can be written back to `rotation`.
- `Camera3D:isOrthographic()` — Returns true when projectionMode is 'Orthographic'.
- `Camera3D:look(dx, dy, sensitivity)` — Turns the camera by mouse deltas: a positive dx turns right, a positive dy looks down (screen axes), both scaled by sensitivity degrees per unit (default `followSensitivity`). A camera with a follow rig (`followMode`) turns the rig, which smooths the turn and clamps the pitch to pitchMin..pitchMax; otherwise the camera turns at once (pitch clamped to pitchLimit when set).
- `Camera3D:move(x, z, y, dt, speed, verticalSpeed)` — Flies the camera for dt seconds: x strafes, z moves along the heading and y rises, relative to the current yaw; speed is units per second (verticalSpeed defaults to speed).
- `Camera3D:pixelsPerUnitAt(depth)` — Screen pixels covered by one world unit at view depth z.
- `Camera3D:project(p)` — Projects a world point {x, y, z} to screen x, y and the view depth z; returns nothing when the point is behind the near plane or beyond the far plane. Needs a prior `update`.
- `Camera3D:screenRay(x, y, origin, direction)` — World-space ray through a screen pixel. Perspective rays start at the eye; orthographic rays start on the near-parallel plane through the eye and share the forward direction. Fills and returns the optional out tables to keep picking allocation-free.
- `Camera3D:update(width, height)` — Rebuilds the view and projection for a render target of width x height pixels, only when the pose or a lens property changed since the last call.
- `Camera3D:viewToScreen(x, y, z)` — Screen position of a view-space point; the caller handles near-plane clipping.
- `Camera3D:zoomBy(steps)` — Multiplies zoom by 1.1 per step (positive steps zoom in), clamped to a usable range.

### Node2D

Spatial group of a World2D: position, rotation and scale (Y up, counter-clockwise degrees), inherited by its children.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `position` | vector2 | `{0, 0}` | — | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| `rotation` | number | `0` | — | Rotation in degrees. |
| `scale` | vector2 | `{1, 1}` | 1e-06… | Scale along each axis. |
| `size` | vector2 | `{32, 32}` | — | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |

Methods:

- `Node2D:getWorldPose()` — Returns the node pose in world space: x, y and the angle in degrees.
- `Node2D:getWorldTransform()` — Six affine components preserve rotated nonuniform groups, including shear. Native bodies retain rigid poses; the remaining linear transform is baked into fixtures.
- `Node2D:isVisible()` — Returns true when the node and all its ancestors are visible.
- `Node2D:setWorldPose(x, y, angle)` — Moves and turns the node so its world pose is x, y and angle in degrees; the local position is derived through the parents.

### Node3D

Spatial group of a World3D: position, rotation and scale inherited by its children.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `transparency` | number | `0` | 0…1 | 0 is opaque, 1 is invisible. |
| `position` | vector3 | `{0, 0, 0}` | — | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| `rotation` | vector3 | `{0, 0, 0}` | — | Rotation in degrees. |
| `scale` | vector3 | `{1, 1, 1}` | 1e-06… | Scale along each axis. |
| `inheritScale` | boolean | — | — | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| `layerGroup` | string | — | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `poseMatrix` | table | — | — | Matrix applied before the node's own transform: the pose an imported model gives the node. Empty = none. |

Methods:

- `Node3D:getEffectiveOpacity()` — Returns the opacity of the node (1 opaque, 0 invisible) after multiplying the transparency of it and of its Node3D ancestors.
- `Node3D:getLocalMatrix(out)` — Returns the local transform (relative to the parent) as a 4x4 row-major matrix; pass out to reuse a table.
- `Node3D:getLocalTransform()` — Returns the local transform as a table { position, rotation, scale }, rotation in Euler degrees.
- `Node3D:getRenderWorldMatrix()` — Explicit visual transform: never changes Position/Rotation or the solver pose.
- `Node3D:getRenderWorldPosition(out)` — Returns the world position the renderer uses this frame (interpolated between physics steps) as { x, y, z }.
- `Node3D:getVisibilityState()` — Rendering needs both results; collect them in one ancestor traversal.
- `Node3D:getWorldCFrame()` — Returns the world transform as a CFrame.
- `Node3D:getWorldMatrix()` — Returns the world transform as a 4x4 row-major matrix, with the translation in elements 4, 8 and 12.
- `Node3D:getWorldPosition(out)` — Returns the world position as { x, y, z }; pass out to reuse a table.
- `Node3D:getWorldTransform()` — Returns the world transform as a table { position, rotation, scale }, rotation in Euler degrees.
- `Node3D:isVisible()` — Returns true when the node and all its ancestors are visible.
- `Node3D:pointToLocalSpace(point, out)` — Converts a point from world space into the local space of the node: { x, y, z }.
- `Node3D:pointToWorldSpace(point, out)` — Converts a point from the local space of the node into world space: { x, y, z }.
- `Node3D:setCFrame(frame)` — Sets the local transform from a CFrame.
- `Node3D:setLocalMatrix(matrix)` — Sets the local transform from a 4x4 row-major matrix.
- `Node3D:setLocalTransform(transform)` — Sets the local transform from a table with any of position, rotation (Euler degrees) and scale; missing fields keep their value.
- `Node3D:setParent(parent, options)` — Moves the node under another node. With { keepWorldTransform = true } the node stays where it is in the world: its local transform is recomputed for the new parent.
- `Node3D:setWorldCFrame(frame)` — Sets the world transform from a CFrame, keeping the scale.
- `Node3D:setWorldMatrix(matrix)` — Sets the world transform from a 4x4 row-major matrix; the local transform is derived through the parents.
- `Node3D:setWorldTransform(transform)` — Sets the world transform from a table with any of position, rotation (Euler degrees) and scale.
- `Node3D:vectorToLocalSpace(vector, out)` — Converts a direction from world space into the local space of the node, ignoring translation.
- `Node3D:vectorToWorldSpace(vector, out)` — Converts a direction from the local space of the node into world space, ignoring translation.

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

- `RemoteTransform3D:apply()` — Copies the pose now. Returns true when the target moved.

### World3D

A 3D world: owns the Node3D tree, physics, lighting, audio and one Environment.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `currentCamera` | node | — | — | The camera that renders this world. |
| `timeScale` | number | `1` | 0…100 | Speed of this world clock, 1 is real time, 0 pauses (range 0..100). |
| `gravity` | number | — | 0… | Acceleration magnitude in world units per second squared. |
| `gravityDirection` | vector3 | — | — | World-space direction; normalized by the solver. Zero disables gravity. |

Methods:

- `World3D:create(name, properties, parent)` — Creates a node of a class inside this world: world:create('Mesh3D', { shape = 'Box' }, parent). Without a parent the node goes to the world root.
- `World3D:updateNodes(dt)` — Steps the world's scripts, animations, particles and other processed nodes by `dt` (seconds, already scaled by this world's TimeScale). A scene calls it once per frame after the physics.
- `World3D:setCurrentCamera(camera, seconds)` — `seconds` blends from the previous camera when it has a controller.
- `World3D:configure(values)` — Merges lighting/environment settings (`{ sky = { enabled = false } }`) into this world.
- `World3D:setInteractionSource(node)` — The Node3D whose interaction (pick/hover) range is measured from, for example the player.
- `World3D:registerNodeType(name, definition)` — Defines a custom node class for this world (see docs/manual/plugins-and-tools/01-plugins.md).
- `World3D.environment`, `World3D.resources`, `World3D.prefabs`, `World3D.byName`, `World3D.lights`, `World3D.particles`, `World3D.shaderLayers`, `World3D.layerGroups`, `World3D.audio` — The world's services (read only); `World3D.physics` is read and written (`world3D.physics = scene.physics3D`).
- `World3D:advance(dt)` — A World3D with no scene to step it (a nested viewport): its physics, UI, nodes and cameras by its own TimeScale. The 2D counterpart is World2D:advance; a scene steps its own worlds itself.
