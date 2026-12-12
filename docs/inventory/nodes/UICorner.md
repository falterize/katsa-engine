# UICorner

Base chain: UINode → Node

## Properties (4)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| radius | userdata | Vector2(0, 12) | — | — |  |  | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |

## Own methods

- `applyLayout` — source/engine/ui/nodes/uiCorner.lua:12
- `drawSelf` — source/engine/ui/nodes/uiCorner.lua:19
- `initialize` — source/engine/ui/nodes/uiCorner.lua:7
