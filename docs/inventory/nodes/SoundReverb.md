# SoundReverb

Base chain: SoundEffect → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| effectType | string | 'reverb' | — | — |  |  | NO HINT |
| status | string | 'Not applied' | — | — |  |  | NO HINT |
| gain | number | 0.35 | — | — |  |  | NO HINT |
| density | number | 1 | — | — |  |  | NO HINT |
| diffusion | number | 1 | — | — |  |  | NO HINT |
| decaytime | number | 1.8 | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/audio/effectTypes/init.lua:22
