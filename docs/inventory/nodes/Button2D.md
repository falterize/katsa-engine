# Button2D

Base chain: Node

## Properties (6)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| includeDescendants | boolean | true | — | — |  |  | Button3D: the whole model below the target is clickable, not only the target node. Button2D: descendants overflowing the parent rectangle also count. |
| priority | number | 0 | — | — |  |  | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |

## Own methods

- `canActivate` — source/engine/nodes/interactions/button2D.lua:36
- `cancel` — source/engine/components/interaction/pointerVerbs.lua:35
- `click` — source/engine/components/interaction/pointerVerbs.lua:46
- `getTarget` — source/engine/nodes/interactions/button2D.lua:31
- `initialize` — source/engine/nodes/interactions/button2D.lua:12
- `mount` — source/engine/nodes/interactions/button2D.lua:18
- `press` — source/engine/components/interaction/pointerVerbs.lua:13
- `release` — source/engine/components/interaction/pointerVerbs.lua:24
