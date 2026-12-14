# 3D physics

Bodies, colliders and the 3D constraint family (Oimo/Jolt).


Node index: [BallSocketConstraint3D](#ballsocketconstraint3d), [Body3D](#body3d), [Collider3D](#collider3d), [Constraint3D](#constraint3d), [CylindricalConstraint3D](#cylindricalconstraint3d), [GenericConstraint3D](#genericconstraint3d), [HingeConstraint3D](#hingeconstraint3d), [RagdollConstraint3D](#ragdollconstraint3d), [RopeConstraint3D](#ropeconstraint3d), [SliderConstraint3D](#sliderconstraint3d), [SpringConstraint3D](#springconstraint3d), [UniversalConstraint3D](#universalconstraint3d), [WeldConstraint3D](#weldconstraint3d)

### BallSocketConstraint3D

Pins two bodies at a point and lets them rotate freely.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### Body3D

Rigid body of a 3D physics world. Collider3D children give it shape.

```lua
-- example
local ball = world:create('Body3D', { name = 'Ball', position = { 0, 10, 0 } })
world:create('Collider3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
world:create('Mesh3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
ball.velocity = { 0, 5, 0 }
```

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `bodyType` | string | `Dynamic` | `Static`, `Dynamic`, `Kinematic` | Static, Kinematic or Dynamic. |
| `autoSleep` | boolean | `true` | — | Allow the solver to put the body to sleep when it rests. |
| `mass` | number | — | 1e-05… | Mass in kg. Shows density-derived mass until an explicit override is authored; effective only for dynamic bodies. |
| `density` | number | `1` | 1e-05… | Mass per area (2D) or volume (3D). |
| `friction` | number | `0.5` | — | Friction coefficient. |
| `restitution` | number | `0` | — | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| `gravityScale` | number | `1` | — | Multiplier of the world gravity for this body. |
| `linearDamping` | number | `0.05` | — | Linear velocity decay in 1/second (>=0). 0 has no drag; 1 slows free movement to about 37% in one second. Gravity still applies. |
| `angularDamping` | number | `0.05` | — | Angular velocity decay in 1/second (>=0). 0 preserves spin; 2 makes rotation settle quickly. Independent of friction. |
| `rotationFactor` | vector | — | — | Per-axis factor on the rotation the solver may apply. |
| `velocity` | table | `{0, 0, 0}` | — | Linear velocity. |
| `angularVelocity` | table | `{0, 0, 0}` | — | Angular velocity. |
| `isSleeping` | boolean | `false` | — | Read-only: the solver has put the body to sleep. |
| `navFloor` | number | `0` | 0… | The NavMap3D floor this collider is the ground of. 0 or 1 = the first floor; ramps, decks and other upper storeys use 2, 3... |
| `navWalkable` | boolean | `true` | — | NavMap3D baking takes this collider into account. Turn off to ignore it (a trigger volume, a decoration, a moving platform). |

Methods:

- `Body3D:addCollider(properties)` — Creates a Collider3D child with the given properties and returns it: body:addCollider({ shape = 'Box', size = { 2, 1, 2 } }).
- `Body3D:applyCollision(canCollide, canQuery, isTrigger, group)` — A body collides, is queried or triggers when any enabled collider does; the first enabled collider names its collision group.
- `Body3D:getCollider()` — Adds a Collider3D child with `properties` and applies it now, so the body has its shape before the next physics step. Returns the collider.
- `Body3D:update(dt)` — Keeps the physics body in step with the node: creates it from the colliders and settings, pushes changed settings and reads the result back.

### Collider3D

Collision shape of a Body3D: primitive, convex hulls or a mesh/model geometry source.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the body ignores this collider (no collision, query or trigger). |
| `shape` | string | `Box` | `Box`, `Sphere`, `Capsule`, `Cylinder`, `Cone`, `Geometry`, `Points` | Shape of the collider or emitter. |
| `size` | table | `{1, 1, 1}` | — | Size in world units, like a Mesh3D. Box: edge lengths. Sphere: the diameter (the largest of X, Y, Z is used). Cylinder and Cone: the diameter (the larger of X and Z) and the height Y. Capsule: the diameter (the larger of X and Z) and the total height Y. Geometry sources use it as a local scale. |
| `position` | table | `{0, 0, 0}` | — | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| `rotation` | table | `{0, 0, 0}` | — | Rotation in degrees. |
| `canCollide` | boolean | `true` | — | Whether the body takes part in collisions. |
| `canQuery` | boolean | `true` | — | Whether ray casts and overlap queries can hit it. |
| `isTrigger` | boolean | `false` | — | Reports overlaps but does not collide. |
| `collisionGroup` | string | `Default` | `Default` | Collision group name; groups decide which bodies collide. |
| `collisionLevel` | string | `Bounding Box` | `Trimesh`, `Single Convex`, `Simplified Convex`, `Multiple Convex`, `Bounding Box` | Trimesh: exact triangles (static bodies). Single Convex: one hull for the whole source. Simplified Convex: one hull with few vertices. Multiple Convex: several hulls that follow a concave model (cars, rooms, arches). Bounding Box: one box. *Shown when `shape` is one of `Geometry`, `Points`.* |
| `concavity` | number | `0.02` | 0…1 | How much of the model volume a piece may leave empty inside its hull before it is cut again (0.02 = 2%). Lower values fit tighter and make more pieces. |
| `geometrySource` | node | — | — | Select a Node3D / Mesh3D or enter an OBJ, GLB or glTF model path. File sources use Size as local scale. *Shown when `shape` = `Geometry`.* |
| `hullPoints` | number | `32` | 4…128 | Most vertices of each convex hull. |
| `indices` | table | — | — | Triangle indices into `points`. *Shown when `shape` = `Points`.* |
| `maxHulls` | number | `8` | 1…64 | Most convex pieces the model is cut into. |
| `maxTriangles` | number | `4096` | 1…100000 | Most triangles an extracted mesh collider may keep. *Shown when `shape` is one of `Geometry`, `Points`.* |
| `points` | table | — | — | Polygon points in local coordinates. *Shown when `shape` = `Points`.* |
| `resolution` | number | `32` | 8…96 | Voxels along the longest side used to find concave regions. Higher is slower. |
| `status` | string | `Ready` | — | Read-only text describing the current state of the node (for example why it is not working). |

Methods:

- `Collider3D:decompositionKey()` — The settings that change the hulls a Simplified / Multiple Convex level builds.
- `Collider3D:descriptor(body)` — Returns the shape description of the collider for the body: shape, size, offset, filters and points, rebuilt when its inputs change.
- `Collider3D:getPointsFromMesh(source, options)` — Returns points and triangle indices copied from a mesh or model (default the geometrySource), without changing the source.
- `Collider3D:getPointsFromModel(source, options)` — Returns points and triangle indices copied from a mesh or model (default the geometrySource), without changing the source.
- `Collider3D:setPoints(points, indices)` — Sets the points (and optional triangle indices) the collider is built from, in body-local coordinates.
- `Collider3D:setPointsFromMesh(source, options)` — Copies points from a mesh or model into the collider (getPointsFromMesh then setPoints).
- `Collider3D:setPointsFromModel(source, options)` — Copies points from a mesh or model into the collider (getPointsFromMesh then setPoints).
- `Collider3D:update(dt)` — Keeps the collider description up to date every frame.

### Constraint3D

Base class of the 3D constraints. A concrete constraint class connects two attachments.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the joint is released and not simulated (status reads Disabled). |
| `allowCollision` | boolean | — | — | Whether the two connected bodies may still collide with each other. |
| `attachment0` | node | — | — | First endpoint attachment. |
| `attachment1` | node | — | — | Second endpoint attachment. |
| `breakForce` | number | `0` | 0… | Force above which the constraint breaks. 0 never breaks. |
| `breakTorque` | number | `0` | 0… | Torque above which the constraint breaks. 0 never breaks. |
| `damping` | number | `2` | 0… | Damping of the soft constraint. *Shown when the node state allows it.* |
| `dampingRatio` | number | `0.7` | 0… | Damping of a soft constraint, 0 = undamped, 1 = critically damped. |
| `frequency` | number | `0` | 0… | Stiffness of a soft constraint in hertz. 0 makes it rigid. |
| `length` | number | `30` | 0… | Rest length in world units. *Shown when the node state allows it.* |
| `lowerLimit` | number | `-45` | — | Lower limit of the constraint motion (degrees for rotation, units for translation). |
| `motorForce` | number | `0` | 0… | Maximum force or torque the motor may apply. |
| `motorSpeed` | number | `0` | — | Target speed of the motor. |
| `rotationLower` | table | `{0, 0, 0}` | — | Lower rotation limit per axis in degrees. *Shown when the node state allows it.* |
| `rotationUpper` | table | `{0, 0, 0}` | — | Upper rotation limit per axis in degrees. *Shown when the node state allows it.* |
| `status` | string | `Waiting for attachments` | — | Read-only text describing the current state of the node (for example why it is not working). |
| `stiffness` | number | `15` | 0… | Stiffness of the soft constraint. *Shown when the node state allows it.* |
| `translationLower` | table | `{0, 0, 0}` | — | Lower translation limit per axis in world units. *Shown when the node state allows it.* |
| `translationUpper` | table | `{0, 0, 0}` | — | Upper translation limit per axis in world units. *Shown when the node state allows it.* |
| `upperLimit` | number | `45` | — | Upper limit of the constraint motion (degrees for rotation, units for translation). |

Methods:

- `Constraint3D:releaseJoint(preserveInputs)` — Removes the physics joint of the constraint without destroying the node; preserveInputs keeps the settings for a rebuild.
- `Constraint3D:step(dt)` — Keeps the physics joint in step with the node every physics step: creates it, applies limits and motors, and releases it when disabled.

### CylindricalConstraint3D

Slide along and rotate around one axis.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### GenericConstraint3D

Per-axis translation and rotation limits.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### HingeConstraint3D

Rotation around one axis, with limits and a motor.

```lua
-- example
local door = world:create('Body3D', { name = 'Door', position = { 0, 2, 0 } })
local frame = world:create('Body3D', { name = 'Frame', bodyType = 'Static' })
local a = world:create('Attachment3D', { name = 'A' }, door)
local b = world:create('Attachment3D', { name = 'B' }, frame)
world:create('HingeConstraint3D', {
    attachment0 = a, attachment1 = b, lowerLimit = -90, upperLimit = 90,
})
```

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.


### RagdollConstraint3D

Cone/twist joint for ragdoll limbs.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### RopeConstraint3D

Limits the maximum distance between two points.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### SliderConstraint3D

Slider along one axis, with limits and a motor.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### SpringConstraint3D

Soft distance joint (stiffness and damping).

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### UniversalConstraint3D

Two perpendicular rotation axes (a cardan joint).

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

### WeldConstraint3D

Glues two bodies together.

Base class and inherited properties: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Properties: see [Constraint3D](#constraint3d); the inspector shows the ones that apply to this type.

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 11 of 14

[← 2D physics](physics2d.md) · [Contents](../../book/README.md) · [UI nodes →](ui.md)
<!-- /book:nav -->
