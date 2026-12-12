# Node2D

Base chain: Node

## Properties (9)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| rotation | number | 0 | — | — |  |  | NO HINT |
| scale | userdata | Vector2(1, 1) | — | — |  |  | NO HINT |
| size | userdata | Vector2(32, 32) | — | — |  |  | NO HINT |
| transparency | number | 0 | 0 | 1 |  |  | NO HINT |

## Own methods

- `getWorldPose` — source/engine/nodes/spatial/node2D.lua:74
- `getWorldTransform` — source/engine/nodes/spatial/node2D.lua:44
- `initialize` — source/engine/nodes/spatial/node2D.lua:13
- `isVisible` — source/engine/nodes/spatial/node2D.lua:93
- `mount` — source/engine/nodes/spatial/node2D.lua:30
- `setWorldPose` — source/engine/nodes/spatial/node2D.lua:79
