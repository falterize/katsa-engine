# Body3D

Base chain: Node3D → Node

## Properties (24)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| bodyType | string | 'Dynamic' | — | — | Static, Dynamic, Kinematic |  | NO HINT |
| autoSleep | boolean | true | — | — |  |  | NO HINT |
| mass | nil | — | 1e-05 | — |  |  | Mass in kg. Shows density-derived mass until an explicit override is authored; effective only for dynamic bodies. |
| density | number | 1 | 1e-05 | — |  |  | NO HINT |
| friction | number | 0.5 | — | — |  |  | NO HINT |
| restitution | number | 0 | — | — |  |  | Bounce coefficient (dimensionless, >=0). Usually 0..1; >1 adds energy. Example: 0.7 for a bouncing ball. Contact uses both materials. |
| gravityScale | number | 1 | — | — |  |  | NO HINT |
| linearDamping | number | 0.05 | — | — |  |  | Linear velocity decay in 1/second (>=0). 0 has no drag; 1 slows free movement to about 37% in one second. Gravity still applies. |
| angularDamping | number | 0.05 | — | — |  |  | Angular velocity decay in 1/second (>=0). 0 preserves spin; 2 makes rotation settle quickly. Independent of friction. |
| rotationFactor | nil | — | — | — |  |  | NO HINT |
| velocity | table | {0, 0, 0} | — | — |  |  | NO HINT |
| angularVelocity | table | {0, 0, 0} | — | — |  |  | NO HINT |
| isSleeping | boolean | false | — | — |  |  | NO HINT |
| navFloor | number | 0 | 0 | — |  |  | The NavMap3D floor this collider is the ground of. 0 or 1 = the first floor; ramps, decks and other upper storeys use 2, 3... |
| navWalkable | boolean | true | — | — |  |  | NavMap3D baking takes this collider into account. Turn off to ignore it (a trigger volume, a decoration, a moving platform). |

## Own methods

- `addCollider` — source/engine/nodes/physics/3d/body3D.lua:136
- `applyCollision` — source/engine/nodes/physics/3d/body3D.lua:144
- `getCollider` — source/engine/nodes/physics/3d/body3D.lua:128
- `initialize` — source/engine/nodes/physics/3d/body3D.lua:53
- `mount` — source/engine/nodes/physics/3d/body3D.lua:68
- `update` — source/engine/nodes/physics/3d/body3D.lua:176
