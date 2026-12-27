# Body2D

*Node class*

A physical object of a `World2D`. Like `Body3D` it holds the physical data (type, density, friction, damping); the shape comes from its `Collider2D` children and the picture from `Frame` or `ImageRect` children of the collider.

```lua
-- example
local box = ui:create('Body2D', { position = { 300, 200 }, fixedRotation = true })
local collider = ui:create('Collider2D', { size = { 40, 40 } }, box)
ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.9, 0.4, 0.3 } }, collider)

local zone = ui:create('Body2D', { position = { 300, 0 }, bodyType = 'Static', isTrigger = true })
zone.triggerEnter:connect(function(other) print(other.name .. ' entered') end)
```

`position` is the center of the body in world units, Y up. `bodyType` is `'Static'`, `'Dynamic'` or `'Kinematic'`. `isTrigger` makes the body report overlaps (`triggerEnter`, `triggerExit`) without blocking. The live solver body is `body.physics`: `getLinearVelocity()`, `setLinearVelocity(x, y)`, `teleport(position, angle)`.

<!-- generated:begin -->
Base chain: Node2D → Node

## Properties (27)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the body is deactivated in the simulation. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | number | 0 | — | — |  |  | Rotation in degrees. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| bodyType | string | 'Dynamic' | — | — | Static, Dynamic, Kinematic |  | Static, Kinematic or Dynamic. |
| mass | nil | — | 0.001 | — |  | bodyType = 'Dynamic' | Mass of the body. |
| density | number | 1 | 0 | — |  | bodyType = 'Dynamic' | Mass per area (2D) or volume (3D). |
| friction | number | 0.5 | 0 | — |  |  | Friction coefficient. |
| restitution | number | 0 | 0 | — |  |  | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| gravityScale | number | 1 | — | — |  | bodyType = 'Dynamic' | Multiplier of the world gravity for this body. |
| linearDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Linear velocity decay in 1/second (>=0). 0 has no drag; 1 slows free movement to about 37% in one second. Gravity still applies. |
| angularDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Angular velocity decay in 1/second (>=0). 0 preserves spin; 2 makes rotation settle quickly. Independent of friction. |
| autoSleep | boolean | true | — | — |  | bodyType = 'Dynamic' | Allow the solver to put the body to sleep when it rests. |
| bullet | nil | — | — | — |  |  | Continuous collision detection against fast-moving bodies. |
| fixedRotation | nil | — | — | — |  |  | Prevents the body from rotating. |
| canCollide | boolean | true | — | — |  |  | Whether the body takes part in collisions. |
| canQuery | boolean | true | — | — |  |  | Whether ray casts and overlap queries can hit it. |
| isTrigger | boolean | false | — | — |  |  | Reports overlaps but does not collide. |
| collisionGroup | string | 'Default' | — | — | Default |  | Collision group name; groups decide which bodies collide. |
| angularVelocity | number | 0 | — | — |  |  | Angular velocity. |
| isSleeping | boolean | false | — | — |  |  | Read-only: the solver has put the body to sleep. |
| velocity | table | {0, 0} | — | — |  |  | Linear velocity. |

## Own methods

- `initialize` — source/engine/nodes/physics/2d/body2D.lua:90
- `mount` — source/engine/nodes/physics/2d/body2D.lua:106
<!-- generated:end -->
