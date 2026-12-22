# Button2D

Base chain: Node

## Properties (6)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the button ignores pointer input. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| includeDescendants | boolean | true | — | — |  |  | Descendants of the parent that overflow its rectangle also count as part of the button. |
| priority | number | 0 | — | — |  |  | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |

## Own methods

- `canActivate` — source/engine/nodes/interactions/button2D.lua:39
- `getTarget` — source/engine/nodes/interactions/button2D.lua:34
- `initialize` — source/engine/nodes/interactions/button2D.lua:14
- `mount` — source/engine/nodes/interactions/button2D.lua:20
- `pointerCancel` — source/engine/components/interaction/pointerVerbs.lua:42
- `pointerDown` — source/engine/components/interaction/pointerVerbs.lua:16
- `pointerUp` — source/engine/components/interaction/pointerVerbs.lua:29
- `tap` — source/engine/components/interaction/pointerVerbs.lua:53
