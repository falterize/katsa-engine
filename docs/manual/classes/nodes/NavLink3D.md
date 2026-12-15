# NavLink3D

*Node class*

A special link in a navigation map, such as a jump or a ladder.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (13)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| action | string | 'jump' | — | — |  |  | Name of the action that crosses the link. Agents price it with actionCosts. |
| active | boolean | true | — | — |  |  | Turn the link on and off (a door, a bridge). Routes are renewed. |
| arcHeight | number | 1 | 0 | — |  |  | Height of the arc a jump script draws (the plugin only stores it). |
| bidirectional | boolean | true | — | — |  |  | Agents may cross both ways. Off: from this node to the far end only. |
| duration | number | 0 | 0 | — |  |  | Seconds the action should take for scripts that honour it (0 = their choice). |
| endNode | nil | — | — | — |  |  | Node at the far end. Empty = the node position plus endOffset. |
| endOffset | table | {0, 0, 4} | — | — |  |  | Far end relative to this node (world axes), used when endNode is empty. |
| navMap | nil | — | — | — |  |  | NavMap3D to join. Empty = the first baked NavMap3D of the world. |
| state | string | 'unlinked' | — | — |  |  | linked once a NavMap3D has accepted the link. |

## Own methods

- `getLink` — source/plugins/world/pathfinding/nodes/navLink3D.lua:108
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `scriptUpdate` — source/plugins/world/pathfinding/nodes/navLink3D.lua:112
- `update` — source/plugins/world/pathfinding/nodes/navLink3D.lua:112
<!-- generated:end -->
