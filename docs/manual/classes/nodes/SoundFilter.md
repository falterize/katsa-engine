# SoundFilter

*Node class*

A low-pass, high-pass or band-pass filter on a sound or group.

<!-- generated:begin -->
Base chain: SoundEffect → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the effect is not applied to its Sound or SoundGroup. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| volume | number | 1 | — | — |  |  | Loudness, 1 is the source level. |
| effectType | string | 'filter' | — | — |  |  | Kind of the effect. |
| status | string | 'Not applied' | — | — |  |  | Read-only text describing the current state of the node (for example why it is not working). |
| filterType | string | 'Lowpass' | — | — | Lowpass, Highpass, Bandpass |  | Low-pass, high-pass or band-pass. |
| gain | nil | — | — | — |  |  | Gain of the effect. |
| highGain | number | 0.15 | — | — |  |  | Gain of the high frequencies. |
| lowGain | number | 1 | — | — |  |  | Gain of the low frequencies. |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
<!-- generated:end -->
