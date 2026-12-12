# SoundEffect

Base chain: Node

## Properties (7)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| effectType | nil | — | — | — |  |  | NO HINT |
| status | string | 'Not applied' | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/audio/soundEffect.lua:6
- `mount` — source/engine/nodes/audio/soundEffect.lua:14
