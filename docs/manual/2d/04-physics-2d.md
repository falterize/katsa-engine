# 2D physics

Bodies and colliders in a `World2D`, the way the 2D tutorial uses them.

**You will learn**

- how to switch physics on and step it,
- bodies, colliders and triggers,
- moving a body, ray casts and units.

## Switch on and step

```lua
-- fragment
local physics = scene:createPhysics2D({
    unitsPerMeter = 64,           -- how many world units are one meter
    gravity = 700,                -- magnitude, in units per second squared
    gravityDirection = { 0, -1 }, -- down is -Y
    fixedDelta = 1 / 60,
    interpolate = true,
})

-- in update2D(dt2D), where dt2D = scene.time:scaled(world2D)
world2D.physics:update(dt2D)
world2D:updateNodes(dt2D)
```

Step each world **exactly once** per frame, and step the physics before `updateNodes` and before the camera follows. Physics runs in fixed steps (see [The frame](../core-concepts/03-the-frame.md)); `interpolate` draws between two steps.

## Bodies and colliders

```lua
-- example
local floor = ui:create('Body2D', { name = 'Floor', bodyType = 'Static', position = { 0, 0 } })
ui:create('Collider2D', { shape = 'Box', size = { 2000, 40 }, position = { 0, -20 } }, floor)

local crate = ui:create('Body2D', { name = 'Crate', position = { 100, 200 }, friction = 0.6, density = 1 })
local box = ui:create('Collider2D', { shape = 'Box', size = { 40, 40 } }, crate)
ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.8, 0.5, 0.2 }, backgroundTransparency = 0 }, box)
```

- `bodyType`: `Static` never moves (floors, walls), `Dynamic` is moved by forces, `Kinematic` moves only when you move it and pushes dynamic bodies.
- A `Collider2D` has `shape` `Box`, `Circle`, `Polygon` (with `points`) or `Image` (cut from the transparent pixels of a picture). Several colliders under one body make a compound shape.
- `friction`, `restitution` (bounce), `density`, `linearDamping`, `angularDamping`, `fixedRotation` (a character that never tips over), `bullet` (continuous detection for fast bodies), `gravityScale`.
- Collision filtering: `collisionGroup` names a group; `canCollide` and `canQuery` switch a body off for collisions or for queries.

## Triggers

A body with `isTrigger = true` does not block anything; it reports who is inside:

```lua
-- example
local zone = ui:create('Body2D', { name = 'Zone', bodyType = 'Static', isTrigger = true, position = { 300, 0 } })
ui:create('Collider2D', { size = { 80, 80 } }, zone)
zone.triggerEnter:connect(function(other) print(other.name .. ' entered') end)
zone.triggerExit:connect(function(other) print(other.name .. ' left') end)
```

Do not destroy a body inside a contact or trigger callback: mark it and destroy it after the step.

## Moving a body

Let physics do the moving where you can (forces, gravity). A character is steered through its velocity:

```lua
-- fragment
local body = player.physics                  -- the physics object of a Body2D node
body:setVelocity({ speed, vy })          -- keep the vertical part, set the horizontal
body:applyImpulse({ 0, 400 })
body:teleport({ 0, 100 }, 0)                 -- a jump to a place: position and angle
local v = body:getVelocity()                 -- { x, y }, as for a 3D body
local carry = platform.physics:getPointVelocity(player.position)   -- what a platform gives its rider
```

`node.physics` is the physics object of a body node (the world nodes have their own `.physics`, the service, so generic code uses `source.engine.physics.bodyOf(node)`). `node.velocity` and `node.angularVelocity` are live properties.

## Queries

```lua
-- fragment
local hit = world2D.physics:raycast({ x, y }, { x, y - 30 })   -- node, collider, fraction, position, normal
local hits = world2D.physics:raycastAll({ 0, 100 }, { 1000, 100 })
local inside = world2D.physics:overlapBox({ 400, 100 }, { 100, 80 })
local near = world2D.physics:overlapCircle({ 400, 100 }, 50)
```

A short ray down from the feet is the usual "am I on the ground?" test. Queries return **nodes**.

## Units

A world unit is not a meter. `unitsPerMeter` (default 64) converts: gravity of 9.81 m/s² at 64 units per meter is 628 units/s². Never change the global `katsa.physics` scale for one world; convert through that world's own physics. Sizes of colliders follow the same units as positions, so a 40-wide box is 40 units, with the picture the same size.

!!! warning
    Bodies must not be tiny or huge compared with the meter: the solver is tuned for objects from about 0.1 to 10 meters. At 64 units per meter that is 6 to 640 units.

**Next:** [Joints](05-joints.md).
