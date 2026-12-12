# AnimationTree

Base chain: Node

## Properties (9)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| active | boolean | true | — | — |  |  | Drives the Animator when on. Turn off to freeze the blend weights. |
| animator | nil | — | — | — |  |  | The Animator of the model to drive. Empty uses the model this node sits under. |
| definitionFile | nil | — | — | — |  |  | NO HINT |
| liveEdit | boolean | true | — | — |  |  | When the graph is built from AnimationGraphNode children, rebuild it as soon as they are edited. |
| state | nil | — | — | — |  |  | Active state of the first state machine in the graph. |

## Own methods

- `connect` — source/engine/nodes/animation/animationTree.lua:49
- `get` — source/engine/nodes/animation/animationTree.lua:137
- `initialize` — source/engine/nodes/animation/animationTree.lua:36
- `mount` — source/engine/nodes/animation/animationTree.lua:41
- `rebuild` — source/engine/nodes/animation/animationTree.lua:94
- `set` — source/engine/nodes/animation/animationTree.lua:129
- `travel` — source/engine/nodes/animation/animationTree.lua:147
- `trigger` — source/engine/nodes/animation/animationTree.lua:141
- `update` — source/engine/nodes/animation/animationTree.lua:110
