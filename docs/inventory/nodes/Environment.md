# Environment

Base chain: Node

## Properties (8)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Environment' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| ambient | table | {65, 70, 80} | — | — |  |  | NO HINT |
| toneMapping | boolean | true | — | — |  |  | NO HINT |
| exposure | number | 1 | — | — |  |  | NO HINT |
| systemLayers | table | {…} | — | — |  |  | NO HINT |

## Own methods

- `applyQualityProfile` — source/engine/nodes/lighting/environment.lua:79
- `destroy` — source/engine/nodes/lighting/environment.lua:107
- `initialize` — source/engine/nodes/lighting/environment.lua:8
- `mount` — source/engine/nodes/lighting/environment.lua:84
