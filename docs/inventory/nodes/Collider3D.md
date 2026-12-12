# Collider3D

Base chain: Node

## Properties (15)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| shape | string | 'Box' | — | — | Box, Sphere, Capsule, Cylinder, Cone, Geometry, Points |  | NO HINT |
| size | table | {1, 1, 1} | — | — |  |  | NO HINT |
| radius | number | 0.5 | — | — |  |  | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| height | number | 1 | — | — |  |  | NO HINT |
| position | table | {0, 0, 0} | — | — |  |  | NO HINT |
| rotation | table | {0, 0, 0} | — | — |  |  | NO HINT |
| canCollide | boolean | true | — | — |  |  | NO HINT |
| canQuery | boolean | true | — | — |  |  | NO HINT |
| isTrigger | boolean | false | — | — |  |  | NO HINT |
| collisionGroup | string | 'Default' | — | — | Default |  | NO HINT |
| status | string | 'Ready' | — | — |  |  | NO HINT |

## Own methods

- `decompositionKey` — source/engine/nodes/physics/3d/collider3D.lua:107
- `descriptor` — source/engine/nodes/physics/3d/collider3D.lua:111
- `getPointsFromMesh` — source/engine/nodes/physics/3d/collider3D.lua:198
- `getPointsFromModel` — source/engine/nodes/physics/3d/collider3D.lua:198
- `initialize` — source/engine/nodes/physics/3d/collider3D.lua:64
- `mount` — source/engine/nodes/physics/3d/collider3D.lua:87
- `setPoints` — source/engine/nodes/physics/3d/collider3D.lua:207
- `setPointsFromMesh` — source/engine/nodes/physics/3d/collider3D.lua:221
- `setPointsFromModel` — source/engine/nodes/physics/3d/collider3D.lua:221
- `update` — source/engine/nodes/physics/3d/collider3D.lua:104
