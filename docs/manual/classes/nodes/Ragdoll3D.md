# Ragdoll3D

*Node class*

Turns a skinned model into a physical ragdoll. Needs the `ragdoll` plugin.

<!-- generated:begin -->
Base chain: Node

## Properties (14)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| active | boolean | false | — | — |  |  | On: the skeleton follows physical bodies. Off: the animation drives it. |
| damping | number | 0.15 | 0 | 10 |  |  | Linear and angular damping: higher settles sooner. |
| density | number | 1 | 0.01 | — |  |  | Mass per volume of every segment. |
| friction | number | 0.8 | 0 | 4 |  |  | Surface friction of the segments. |
| jointLimit | number | 55 | 0 | 180 |  |  | Swing and twist limit of the joints in degrees (scaled per joint). |
| priority | number | 100 | — | — |  |  | Order among the modifiers of one model; lower runs first. |
| rig | string | 'Humanoid' | — | — | Humanoid |  | How the bones are grouped into segments. |
| source | nil | — | — | — |  |  | Body whose velocity the ragdoll starts with (the character body). |
| status | string | '' | — | — |  |  | Why the ragdoll could not start, if it could not. |
| thickness | number | 0.22 | 0.05 | 0.5 |  |  | Capsule radius as a fraction of the segment length. |

## Own methods

- `getBody` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:121
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `process` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:113
- `scriptUpdate` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:100
- `update` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:100
<!-- generated:end -->
