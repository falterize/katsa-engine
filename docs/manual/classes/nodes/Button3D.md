# Button3D

*Node class*

Makes a 3D object clickable by a pointer ray, with a radius and priority.

<!-- generated:begin -->
Base chain: Node

## Properties (9)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the button ignores pointer input. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| includeDescendants | boolean | true | — | — |  |  | The whole model below the target is clickable, not only the target node. |
| radius | number | 32 | 0 | — |  |  | Largest distance, in world units, from the interaction source to the target's origin for a click to count. |
| priority | number | 0 | — | — |  |  | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |
| positionSource | nil | — | — | — |  |  | Player position source for the Radius check, not the clicked target. None uses World3D.interactionSource. The target is Parent Mesh3D; distance is measured to its origin. No camera fallback. |

## Own methods

- `canActivate` — source/engine/nodes/interactions/button3D.lua:66
- `contains` — source/engine/nodes/interactions/button3D.lua:100
- `getTarget` — source/engine/nodes/interactions/button3D.lua:57
- `initialize` — source/engine/nodes/interactions/button3D.lua:20
- `mount` — source/engine/nodes/interactions/button3D.lua:30
- `pointerCancel` — source/engine/components/interaction/pointerVerbs.lua:42
- `pointerDown` — source/engine/components/interaction/pointerVerbs.lua:16
- `pointerUp` — source/engine/components/interaction/pointerVerbs.lua:29
- `setAdornee` — source/engine/nodes/interactions/button3D.lua:49
- `tap` — source/engine/components/interaction/pointerVerbs.lua:53
<!-- generated:end -->
