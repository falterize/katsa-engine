# StorageFolder

*Node class*

A folder whose contents are templates: nodes inside are inert and never drawn, simulated or replicated until you clone them out.

```lua
-- fragment
local template = world:create('Mesh3D', { name = 'Crate' }, storage)
local crate = template:clone({ position = { 0, 2, 0 } }, world)
```

<!-- generated:begin -->
Base chain: Folder → Node

## Properties (3)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |

## Own methods
<!-- generated:end -->
