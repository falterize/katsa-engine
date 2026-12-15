# Environment

*Node class*

The one required settings node of a world: sky, ambient light, fog, tone mapping, shadows, particles, quality and debug views.

```lua
-- fragment
local environment = world.environment
environment:applyQualityProfile('Medium')
```

<!-- generated:begin -->
Base chain: Node

## Properties (8)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Environment' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| ambient | table | {65, 70, 80} | — | — |  |  | Ambient light colour. |
| toneMapping | boolean | true | — | — |  |  | Tone-mapping operator. |
| exposure | number | 1 | — | — |  |  | Exposure of tone mapping. |
| systemLayers | table | {…} | — | — |  |  | Engine layers drawn by this environment. |

## Own methods

- `applyQualityProfile` — source/engine/nodes/lighting/environment.lua:79
- `destroy` — source/engine/nodes/lighting/environment.lua:109
- `initialize` — source/engine/nodes/lighting/environment.lua:8
- `mount` — source/engine/nodes/lighting/environment.lua:84
<!-- generated:end -->
