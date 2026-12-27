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
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| radius | userdata | Vector2(0, 12) | 0 | — |  |  | Corner radius as {scale, offset}: scale is a share of the parent's shorter side, offset is in pixels; clamped to half the shorter side. |

## Own methods

- `applyLayout` — source/engine/ui/nodes/uiCorner.lua:16
- `drawSelf` — source/engine/ui/nodes/uiCorner.lua:24
- `initialize` — source/engine/ui/nodes/uiCorner.lua:11
<!-- generated:end -->
