# SoundEcho

*Node class*

An echo effect on a sound or group.

<!-- generated:begin -->
Base chain: SoundEffect → Node

## Properties (12)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the effect is not applied to its Sound or SoundGroup. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| volume | number | 1 | — | — |  |  | Loudness, 1 is the source level. |
| effectType | string | 'echo' | — | — |  |  | Kind of the effect. |
| status | string | 'Not applied' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |
| delay | number | 0.15 | — | — |  |  | Delay in seconds. |
| tapDelay | number | 0.1 | — | — |  |  | Delay of the second echo tap in seconds. |
| damping | number | 0.5 | — | — |  |  | Damping of the soft constraint. |
| feedback | number | 0.4 | — | — |  |  | Amount fed back into the effect. |
| spread | number | -1 | — | — |  |  | Cone angle of the emission in degrees. |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
<!-- generated:end -->
