# UICorner

*Node class*

Rounds the corners of its parent UI node.

```lua
-- fragment
ui:create('UICorner', { radius = { 0, 12 } }, panel)
```

<!-- generated:begin -->
Base chain: UINode → Node

## Properties (4)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| radius | userdata | Vector2(0, 12) | — | — |  |  | Corner radius as {scale, offset}: scale is a share of the parent's shorter side, offset is in pixels; clamped to half the shorter side. |

## Own methods

- `applyLayout` — source/engine/ui/nodes/uiCorner.lua:13
- `drawSelf` — source/engine/ui/nodes/uiCorner.lua:21
- `initialize` — source/engine/ui/nodes/uiCorner.lua:7
<!-- generated:end -->
