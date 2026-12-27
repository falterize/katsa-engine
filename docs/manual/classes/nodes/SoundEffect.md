# SoundEffect

*Node class*

The base of the sound effects: a volume and an effect type.

<!-- generated:begin -->
Base chain: Node

## Properties (7)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the effect is not applied to its Sound or SoundGroup. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| volume | number | 1 | 0 | 1 |  |  | Loudness, 1 is the source level. |
| effectType | nil | — | — | — |  |  | Kind of the effect. |
| status | string | 'Not applied' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |

## Own methods

- `initialize` — source/engine/nodes/audio/soundEffect.lua:14
- `mount` — source/engine/nodes/audio/soundEffect.lua:22
<!-- generated:end -->
