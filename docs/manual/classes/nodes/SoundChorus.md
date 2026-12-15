# SoundChorus

*Node class*

A chorus effect on a sound or group.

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
| effectType | string | 'chorus' | — | — |  |  | Kind of the effect. |
| status | string | 'Not applied' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |
| waveform | string | 'Sine' | — | — | Sine, Triangle |  | Waveform of the modulation. |
| rate | number | 1.1 | — | — |  |  | Particles emitted per second. |
| depth | number | 0.3 | — | — |  |  | Depth of the effect. |
| feedback | number | 0.2 | — | — |  |  | Amount fed back into the effect. |
| delay | number | 0.016 | — | — |  |  | Delay in seconds. |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
<!-- generated:end -->
