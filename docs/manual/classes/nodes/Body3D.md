# Body3D

*Node class*

A physical object of a `World3D`. The body holds the physical data (type, mass, friction, damping); the shape
of the body is given by its `Collider3D` children, and its picture by `Mesh3D` children, which follow it.

```lua
-- example
local ball = world:create('Body3D', { position = { 0, 10, 0 }, restitution = 0.6 })
world:create('Collider3D', { shape = 'Sphere', size = { 1, 1, 1 } }, ball)
world:create('Mesh3D', { shape = 'Sphere', size = { 1, 1, 1 } }, ball)

local floor = world:create('Body3D', { bodyType = 'Static' })
world:create('Collider3D', { shape = 'Box', size = { 20, 1, 20 } }, floor)
```

`bodyType` is `'Static'` (never moves), `'Dynamic'` (moved by forces and contacts) or `'Kinematic'` (moved by your
code, pushes dynamic bodies). Read and write `velocity` as a property.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (26)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| bodyType | string | 'Dynamic' | — | — | Static, Dynamic, Kinematic |  | Static, Kinematic or Dynamic. |
| autoSleep | boolean | true | — | — |  | bodyType = 'Dynamic' | Allow the solver to put the body to sleep when it rests. |
| bullet | boolean | false | — | — |  |  | Continuous collision detection against fast-moving bodies. |
| mass | nil | — | 1e-05 | — |  | bodyType = 'Dynamic' | Mass in kg. Shows density-derived mass until an explicit override is authored; effective only for dynamic bodies. |
| density | number | 1 | 1e-05 | — |  | bodyType = 'Dynamic' | Mass per area (2D) or volume (3D). |
| friction | number | 0.5 | — | — |  |  | Friction coefficient. |
| restitution | number | 0 | 0 | — |  |  | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| gravityScale | number | 1 | — | — |  | bodyType = 'Dynamic' | Multiplier of the world gravity for this body. |
| linearDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Linear velocity decay in 1/second (>=0). 0 has no drag; 1 slows free movement to about 37% in one second. Gravity still applies. |
| angularDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Angular velocity decay in 1/second (>=0). 0 preserves spin; 2 makes rotation settle quickly. Independent of friction. |
| rotationFactor | nil | — | — | — |  |  | Per-axis factor on the rotation the solver may apply. |
| velocity | table | {0, 0, 0} | — | — |  |  | Linear velocity. |
| angularVelocity | table | {0, 0, 0} | — | — |  |  | Angular velocity. |
| isSleeping | boolean | false | — | — |  |  | Read-only: the solver has put the body to sleep. |
| navFloor | number | 0 | 0 | — |  |  | The NavMap3D floor this collider is the ground of. 0 or 1 = the first floor; ramps, decks and other upper storeys use 2, 3... |
| navWalkable | boolean | true | — | — |  |  | NavMap3D baking takes this collider into account. Turn off to ignore it (a trigger volume, a decoration, a moving platform). |

## Own methods

- `applyCollision` — source/engine/nodes/physics/3d/body3D.lua:186
- `getCollider` — source/engine/nodes/physics/3d/body3D.lua:176
- `initialize` — source/engine/nodes/physics/3d/body3D.lua:96
- `mount` — source/engine/nodes/physics/3d/body3D.lua:112
- `refreshColliders` — source/engine/nodes/physics/3d/body3D.lua:263
- `update` — source/engine/nodes/physics/3d/body3D.lua:221
<!-- generated:end -->
