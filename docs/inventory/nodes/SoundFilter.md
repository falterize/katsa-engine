# SoundFilter

Base chain: SoundEffect → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| effectType | string | 'filter' | — | — |  |  | NO HINT |
| status | string | 'Not applied' | — | — |  |  | NO HINT |
| filterType | string | 'Lowpass' | — | — | Lowpass, Highpass, Bandpass |  | NO HINT |
| gain | nil | — | — | — |  |  | NO HINT |
| highgain | number | 0.15 | — | — |  |  | NO HINT |
| lowgain | number | 1 | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
