# SoundEcho

Base chain: SoundEffect → Node

## Properties (12)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| effectType | string | 'echo' | — | — |  |  | NO HINT |
| status | string | 'Not applied' | — | — |  |  | NO HINT |
| delay | number | 0.15 | — | — |  |  | NO HINT |
| tapdelay | number | 0.1 | — | — |  |  | NO HINT |
| damping | number | 0.5 | — | — |  |  | NO HINT |
| feedback | number | 0.4 | — | — |  |  | NO HINT |
| spread | number | -1 | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
