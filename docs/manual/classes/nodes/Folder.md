# Folder

*Node class*

A plain container that groups nodes and draws nothing. It has no transform: use `Node3D` or `Node2D` when children must move together.

```lua
-- fragment
local folder = world:create('Folder', { name = 'Props' })
world:create('Mesh3D', { shape = 'Box' }, folder)
```

<!-- generated:begin -->
Base chain: Node

## Properties (4)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |

## Own methods
<!-- generated:end -->
