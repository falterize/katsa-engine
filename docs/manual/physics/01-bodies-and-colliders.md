# Bodies and colliders

The core of 3D physics: a body that moves, colliders that give it a shape.

**You will learn**

- `Body3D` types and `Collider3D` shapes,
- gravity, forces and velocity,
- triggers.

## A body with a collider

```lua
-- example
local floor = world:create('Body3D', { name = 'Floor', bodyType = 'Static', position = { 0, -0.5, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)
world:create('Mesh3D', { shape = 'Box', size = { 40, 1, 40 } }, floor)       -- the picture rides the body

local ball = world:create('Body3D', { name = 'Ball', position = { 0, 10, 0 }, restitution = 0.5 })
world:create('Collider3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
world:create('Mesh3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
```

A **body** holds the physical state, a **collider** the shape, a **mesh** the picture. The collider and the mesh are children of the body, so they move together. A body without a collider is a box of its `size` and logs a warning.

| `bodyType` | Behaviour |
| --- | --- |
| `Static` | never moves: floors, walls |
| `Dynamic` | moved by forces, gravity and contacts |
| `Kinematic` | moved only by you; pushes dynamic bodies |

## Colliders

`shape` is `Box`, `Sphere`, `Capsule`, `Cylinder`, `Cone`, `Geometry` or `Points`. The first five are sized by `size` in world units, the same way a `Mesh3D` of that shape is: a box by its edges, a sphere by its diameter, a capsule or cylinder by its diameter in X and Z and its **total** height in Y.

| Setting | On | Meaning |
| --- | --- | --- |
| `friction`, `restitution` | body | grip and bounce |
| `density`, `mass` | body | the mass comes from the shapes' volume times density unless `mass` is set |
| `linearDamping`, `angularDamping` | body | slow-down like air drag |
| `gravityScale` | body | multiplier of the world gravity (0 floats) |
| `autoSleep` | body | resting bodies stop costing time |
| `bullet` | body | sweeps a fast body along its path so it cannot sink into or pass through a thin floor (Jolt only; Oimo ignores it and logs a warning) |
| `canCollide`, `canQuery`, `isTrigger`, `collisionGroup` | collider | whether it collides, whether queries see it, is it only a zone, and its group name |

The world's `gravity` (9.81 by default, in units per second squared) and `gravityDirection` (default down) are properties of the `World3D`. A zero direction switches gravity off.

## Moving a body

```lua
-- fragment
ball.velocity = { 3, 0, 0 }                  -- the live state is a property
ball.physics:applyImpulse({ 0, 40, 0 })      -- every method is on node.physics
ball.physics:teleport({ 0, 20, 0 })          -- moves the solver body and its picture together
local scratch = {}
ball.physics:getVelocity(scratch)            -- no new table; use it in a loop
```

`node.physics` is the physics object that the solver simulates; it has `teleport`, `setVelocity`, `applyForce`, `applyImpulse`, `applyTorque`, `applyForceAt(value, point)`, `setMass`, `wake`, `sleep` and `getContacts`. Calling them inside a contact callback is safe: changes are applied right after the step. Angular velocity is in radians per second in 3D.

!!! warning
    Do not set `position` of a dynamic body every frame to move it: you fight the solver. Use `velocity`, forces, or a `Kinematic` body.

## Triggers

A collider with `isTrigger = true` blocks nothing and reports who is inside:

```lua
-- example
local zone = world:create('Body3D', { name = 'Zone', bodyType = 'Static', position = { 0, 1, 0 } })
world:create('Collider3D', { shape = 'Box', size = { 6, 2, 6 }, isTrigger = true }, zone)
zone.triggerEnter:connect(function(other) print('entered', other.name) end)
zone.triggerExit:connect(function(other) print('left', other.name) end)
```

Adding or removing bodies inside a contact callback is queued until the step ends.

## The step

Physics runs in fixed steps (60 a second) with the picture interpolated between two steps, so a body is smooth at any frame rate. The world has a `timeScale` (0 pauses, 1 is normal). Your scene steps its worlds once per frame in its `update` (`scene.physics3D:update(dt)`, see [The frame](../core-concepts/03-the-frame.md)); only a world with no scene, inside a `ViewportFrame`, steps itself.

**Next:** [Collision shapes](02-collision-shapes.md).
