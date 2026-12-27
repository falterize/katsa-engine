# AnimationTree

*Node class*

A state machine and blend graph that drives an Animator from parameters, triggers and transitions.

<!-- generated:begin -->
Base chain: Node

## Properties (10)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| active | boolean | true | — | — |  |  | Drives the Animator when on. Turn off to freeze the blend weights. |
| liveEdit | boolean | true | — | — |  |  | When the graph is built from AnimationGraphNode children, rebuild it as soon as they are edited. |
| animator | nil | — | — | — |  |  | The Animator of the model to drive. Empty uses the model this node sits under. |
| definition | nil | — | — | — |  |  | The graph table (see `engine/animation/tree`); used instead of `definitionFile` when set. |
| definitionFile | nil | — | — | — |  |  | File that defines the graph. |
| state | nil | — | — | — |  |  | Active state of the first state machine in the graph. |

## Own methods

- `connect` — source/engine/nodes/animation/animationTree.lua:53
- `get` — source/engine/nodes/animation/animationTree.lua:145
- `initialize` — source/engine/nodes/animation/animationTree.lua:40
- `mount` — source/engine/nodes/animation/animationTree.lua:45
- `rebuild` — source/engine/nodes/animation/animationTree.lua:98
- `set` — source/engine/nodes/animation/animationTree.lua:135
- `travel` — source/engine/nodes/animation/animationTree.lua:158
- `trigger` — source/engine/nodes/animation/animationTree.lua:150
- `update` — source/engine/nodes/animation/animationTree.lua:116
<!-- generated:end -->
