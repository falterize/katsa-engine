# 2D physics

Bodies, colliders and the 2D constraint family (Box2D).


Node index: [BallSocketConstraint2D](#ballsocketconstraint2d), [Body2D](#body2d), [Collider2D](#collider2d), [Constraint2D](#constraint2d), [DistanceConstraint2D](#distanceconstraint2d), [FrictionConstraint2D](#frictionconstraint2d), [GearConstraint2D](#gearconstraint2d), [HingeConstraint2D](#hingeconstraint2d), [MotorConstraint2D](#motorconstraint2d), [MouseConstraint2D](#mouseconstraint2d), [PrismaticConstraint2D](#prismaticconstraint2d), [PulleyConstraint2D](#pulleyconstraint2d), [RopeConstraint2D](#ropeconstraint2d), [SpringConstraint2D](#springconstraint2d), [WeldConstraint2D](#weldconstraint2d), [WheelConstraint2D](#wheelconstraint2d)

### BallSocketConstraint2D

Pins two bodies at a point and lets them rotate freely.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### Body2D

Rigid body of a 2D physics world. Collider2D children give it shape.

```lua
-- example
local crate = ui:create('Body2D', { name = 'Crate', position = { 400, 300 } })
ui:create('Collider2D', { shape = 'Box', size = { 64, 64 } }, crate)
crate.velocity = { 120, 0 }
```

Base class and inherited properties: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the body is deactivated in the simulation. |
| `angularDamping` | number | — | 0… | Angular velocity decay in 1/second (>=0). 0 preserves spin; 2 makes rotation settle quickly. Independent of friction. |
| `angularVelocity` | number | — | — | Angular velocity. |
| `autoSleep` | boolean | `true` | — | Allow the solver to put the body to sleep when it rests. |
| `bodyType` | string | — | `Static`, `Dynamic`, `Kinematic` | Static, Kinematic or Dynamic. |
| `bullet` | boolean | — | — | Continuous collision detection against fast-moving bodies. |
| `canCollide` | boolean | `true` | — | Whether the body takes part in collisions. |
| `canQuery` | boolean | `true` | — | Whether ray casts and overlap queries can hit it. |
| `collisionGroup` | string | `Default` | — | Collision group name; groups decide which bodies collide. |
| `density` | number | — | 0… | Mass per area (2D) or volume (3D). |
| `fixedRotation` | boolean | — | — | Prevents the body from rotating. |
| `friction` | number | — | 0… | Friction coefficient. |
| `gravityScale` | number | `1` | — | Multiplier of the world gravity for this body. |
| `isSleeping` | boolean | — | — | Read-only: the solver has put the body to sleep. |
| `isTrigger` | boolean | — | — | Reports overlaps but does not collide. |
| `linearDamping` | number | — | 0… | Linear velocity decay in 1/second (>=0). 0 has no drag; 1 slows free movement to about 37% in one second. Gravity still applies. |
| `mass` | number | — | 0.001… | Mass of the body. |
| `restitution` | number | — | 0… | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| `velocity` | vector | — | — | Linear velocity. |

### Collider2D

Collision shape of a Body2D: primitive, polygon or a shape built from an image alpha channel.

Base class and inherited properties: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the body ignores this collider (no collision, query or trigger). |
| `alphaThreshold` | number | — | 0…1 | Image shape: pixels with alpha above this value count as solid (0..1). |
| `collisionLevel` | string | — | `Simple`, `Convex`, `Detailed` | Image shape quality. Simple: one outline of the opaque area; Convex: convex pieces; Detailed: keeps transparent holes, within maxFixtures. |
| `density` | number | — | 0… | Mass per area (2D) or volume (3D). |
| `friction` | number | — | 0… | Friction coefficient. |
| `image` | string | — | — | Path of the image. |
| `imageResolution` | number | — | 1…2048 | Image shape: the image is sampled on a grid of at most this many pixels along its longest side before the outline is built. |
| `isTrigger` | boolean | — | — | Reports overlaps but does not collide. |
| `loop` | boolean | — | — | Chain shape: join the last vertex to the first so the chain is closed. |
| `maxFixtures` | number | — | 1…16384 | Upper bound of Box2D fixtures one image or polygon shape may create. |
| `points` | table | — | — | Polygon points in local coordinates. |
| `radius` | number | — | 0.001… | Radius of the Circle shape, in world units. |
| `restitution` | number | — | 0… | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| `shape` | string | — | `Box`, `Circle`, `Polygon`, `Image`, `Edge`, `Chain` | Shape of the collider or emitter. |
| `vertices` | table | — | — | Polygon, Edge and Chain shapes: local points {x, y} in world units, counterclockwise for a polygon. |

Methods:

- `Collider2D:descriptor()` — Returns the shape description handed to Box2D: shape, size, offset, density, friction, filters and, for polygons and images, the vertices.
- `Collider2D:setPoints(points)` — Sets the polygon points {x, y} in local world units and switches the shape to Polygon.

### Constraint2D

Base class of the 2D constraints. A concrete constraint class (Hinge, Weld, ...) connects two attachments.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the joint is not simulated. |
| `allowCollision` | boolean | — | — | Whether the two connected bodies may still collide with each other. |
| `angularOffset` | number | — | — | Target angular offset between the bodies in degrees. |
| `attachment0` | node | — | — | First endpoint attachment. |
| `attachment1` | node | — | — | Second endpoint attachment. |
| `breakForce` | number | — | 0… | Force above which the constraint breaks. 0 never breaks. |
| `breakTorque` | number | — | 0… | Torque above which the constraint breaks. 0 never breaks. |
| `correctionFactor` | number | — | 0…1 | How quickly the position error is corrected, 0..1. |
| `dampingRatio` | number | — | 0…1 | Damping of a soft constraint, 0 = undamped, 1 = critically damped. |
| `frequency` | number | — | 0… | Stiffness of a soft constraint in hertz. 0 makes it rigid. |
| `groundAnchor0` | vector | — | — | Fixed anchor above the first body. |
| `groundAnchor1` | vector | — | — | Fixed anchor above the second body. |
| `joint0` | node | — | — | First joint of the coupling. |
| `joint1` | node | — | — | Second joint of the coupling. |
| `length` | number | — | 0… | Rest length in world units. |
| `limitsEnabled` | boolean | — | — | Turns the lower/upper limits on. |
| `linearOffset` | vector | — | — | Target linear offset between the bodies. |
| `lowerLimit` | number | `-45` | — | Lower limit of the constraint motion (degrees for rotation, units for translation). |
| `maxForce` | number | — | 0… | Largest force the constraint applies. |
| `maxLength` | number | — | 0… | Largest allowed length in world units. |
| `maxTorque` | number | — | 0… | Largest torque the constraint applies. |
| `motorEnabled` | boolean | — | — | Turns the motor on. |
| `motorForce` | number | — | 0… | Maximum force or torque the motor may apply. |
| `motorSpeed` | number | — | — | Target speed of the motor. |
| `ratio` | number | `1` | — | Coupling ratio. |
| `status` | string | `Waiting for attachments` | — | Read-only text describing the current state of the node (for example why it is not working). |
| `target` | vector | — | — | Mouse constraint: the world point {x, y} the body is dragged toward, in world units. |
| `upperLimit` | number | `45` | — | Upper limit of the constraint motion (degrees for rotation, units for translation). |

Methods:

- `Constraint2D:checkBreak(dt)` — Breaks the joint when the force or torque it carries passes breakForce or breakTorque; the constraint becomes broken.
- `Constraint2D:releaseJoint()` — Destroys the Box2D joint of the constraint (and of joints coupled to it) without destroying the node.
- `Constraint2D:repair()` — Repairs a broken constraint: clears broken and builds the joint again.
- `Constraint2D:step()` — Keeps the Box2D joint in step with the node every physics step: creates it, applies motors and limits, and releases it when disabled or broken.

### DistanceConstraint2D

Keeps two points at a fixed distance.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### FrictionConstraint2D

Top-down friction between two bodies (linear and angular).

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### GearConstraint2D

Couples two other joints with a ratio.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### HingeConstraint2D

Pins two bodies at a point and lets them rotate, with optional limits and a motor.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### MotorConstraint2D

Drives the relative position/rotation of two bodies.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### MouseConstraint2D

Drags a body toward a target point.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### PrismaticConstraint2D

Slider: relative motion along one axis, with limits and a motor.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### PulleyConstraint2D

Two bodies connected over ground anchors; one goes up as the other goes down.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### RopeConstraint2D

Limits the maximum distance between two points.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### SpringConstraint2D

Soft distance joint (frequency and damping ratio).

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### WeldConstraint2D

Glues two bodies together.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

### WheelConstraint2D

Wheel joint: rotation axis plus suspension along an axis.

Base class and inherited properties: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Properties: see [Constraint2D](#constraint2d); the inspector shows the ones that apply to this type.

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 10 of 14

[← Interaction](interaction.md) · [Contents](../../book/README.md) · [3D physics →](physics3d.md)
<!-- /book:nav -->
