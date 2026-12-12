# SoundGroup

Base chain: Node

## Properties (6)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| volume | number | 1 | — | — |  |  | NO HINT |
| muted | boolean | false | — | — |  |  | NO HINT |

## Own methods

- `initialize` — source/engine/nodes/audio/soundGroup.lua:6
- `mount` — source/engine/nodes/audio/soundGroup.lua:11
