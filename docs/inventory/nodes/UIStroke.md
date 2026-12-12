# UIStroke

Base chain: UINode → Node

## Properties (7)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| target | string | 'Border' | — | — | Border, Text |  | NO HINT |
| color | userdata | userdata: 0x7feb5cdef468 | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| thickness | userdata | Vector2(0, 2) | — | — |  |  | Vector2 Scale/Offset: min(parent width,height)*Scale + pixel Offset. Rendering clamps Border to 64 px and Text to 8 px. |

## Own methods

- `applyLayout` — source/engine/ui/nodes/uiStroke.lua:15
- `drawSelf` — source/engine/ui/nodes/uiStroke.lua:22
- `initialize` — source/engine/ui/nodes/uiStroke.lua:6
