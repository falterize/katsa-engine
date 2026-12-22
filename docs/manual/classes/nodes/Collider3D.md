# Collider3D

*Node class*

The shape of a 3D body: box, sphere, capsule, cylinder, cone, mesh or model, with trigger and collision-group settings.

<!-- generated:begin -->
Base chain: Node

## Properties (13)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the body ignores this collider (no collision, query or trigger). |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| shape | string | 'Box' | — | — | Box, Sphere, Capsule, Cylinder, Cone, Geometry, Points |  | Shape of the collider or emitter. |
| size | table | {1, 1, 1} | — | — |  |  | Size in world units, like a Mesh3D. Box: edge lengths. Sphere: the diameter (the largest of X, Y, Z is used). Cylinder and Cone: the diameter (the larger of X and Z) and the height Y. Capsule: the diameter (the larger of X and Z) and the total height Y. Geometry sources use it as a local scale. |
| position | table | {0, 0, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | table | {0, 0, 0} | — | — |  |  | Rotation in degrees. |
| canCollide | boolean | true | — | — |  |  | Whether the body takes part in collisions. |
| canQuery | boolean | true | — | — |  |  | Whether ray casts and overlap queries can hit it. |
| isTrigger | boolean | false | — | — |  |  | Reports overlaps but does not collide. |
| collisionGroup | string | 'Default' | — | — | Default |  | Collision group name; groups decide which bodies collide. |
| status | string | 'Ready' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |

## Own methods

- `decompositionKey` — source/engine/nodes/physics/3d/collider3D.lua:120
- `descriptor` — source/engine/nodes/physics/3d/collider3D.lua:126
- `getPointsFromMesh` — source/engine/nodes/physics/3d/collider3D.lua:219
- `getPointsFromModel` — source/engine/nodes/physics/3d/collider3D.lua:219
- `initialize` — source/engine/nodes/physics/3d/collider3D.lua:65
- `mount` — source/engine/nodes/physics/3d/collider3D.lua:86
- `setPoints` — source/engine/nodes/physics/3d/collider3D.lua:230
- `setPointsFromMesh` — source/engine/nodes/physics/3d/collider3D.lua:245
- `setPointsFromModel` — source/engine/nodes/physics/3d/collider3D.lua:245
- `update` — source/engine/nodes/physics/3d/collider3D.lua:117
- `warnSize` — source/engine/nodes/physics/3d/collider3D.lua:105
<!-- generated:end -->
