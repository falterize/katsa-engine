# SoundGroup

*Node class*

A bus: sounds placed under it share its volume and mute.

<!-- generated:begin -->
Base chain: Node

## Properties (6)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| volume | number | 1 | 0 | 1 |  |  | Loudness, 1 is the source level. |
| muted | boolean | false | — | — |  |  | Silences the group. |

## Own methods

- `initialize` — source/engine/nodes/audio/soundGroup.lua:12
- `mount` — source/engine/nodes/audio/soundGroup.lua:17
<!-- generated:end -->
