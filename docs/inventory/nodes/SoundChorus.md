# SoundChorus

Base chain: SoundEffect → Node

## Properties (12)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| effectType | string | 'chorus' | — | — |  |  | NO HINT |
| status | string | 'Not applied' | — | — |  |  | NO HINT |
| waveform | string | 'Sine' | — | — | Sine, Triangle |  | NO HINT |
| rate | number | 1.1 | — | — |  |  | NO HINT |
| depth | number | 0.3 | — | — |  |  | NO HINT |
| feedback | number | 0.2 | — | — |  |  | NO HINT |
| delay | number | 0.016 | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
