# Button3D

Base chain: Node

## Properties (9)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| includeDescendants | boolean | true | — | — |  |  | Button3D: the whole model below the target is clickable, not only the target node. Button2D: descendants overflowing the parent rectangle also count. |
| radius | number | 32 | — | — |  |  | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| priority | number | 0 | — | — |  |  | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |
| positionSource | nil | — | — | — |  |  | Player position source for the Radius check, not the clicked target. None uses World3D.interactionSource. The target is Parent Mesh3D; distance is measured to its origin. No camera fallback. |

## Own methods

- `canActivate` — source/engine/nodes/interactions/button3D.lua:45
- `cancel` — source/engine/components/interaction/pointerVerbs.lua:35
- `click` — source/engine/components/interaction/pointerVerbs.lua:46
- `contains` — source/engine/nodes/interactions/button3D.lua:79
- `getTarget` — source/engine/nodes/interactions/button3D.lua:38
- `initialize` — source/engine/nodes/interactions/button3D.lua:8
- `mount` — source/engine/nodes/interactions/button3D.lua:18
- `press` — source/engine/components/interaction/pointerVerbs.lua:13
- `release` — source/engine/components/interaction/pointerVerbs.lua:24
- `setAdornee` — source/engine/nodes/interactions/button3D.lua:33
