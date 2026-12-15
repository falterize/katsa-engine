# DirectionalLight3D

*Node class*

A light with parallel rays, like the sun. It casts cascaded shadows.

```lua
-- fragment
world:create('DirectionalLight3D', { rotation = { -50, 30, 0 }, brightness = 1.2, castShadow = true })
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (11)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the light is ignored (it neither lights nor casts shadows). |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| color | userdata | {255, 245, 220} | — | — |  |  | Colour of the node. |
| brightness | number | 1 | — | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| castShadow | boolean | true | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| shadowGroup | string | 'Default' | — | — | Default, Player, SceneCamera | function | Layer group that decides which lights this node casts into and receives from. |
| priority | number | 0 | — | — |  |  | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |

## Own methods

- `initialize` — source/engine/nodes/lighting/directionalLight3D.lua:11
- `mount` — source/engine/nodes/lighting/directionalLight3D.lua:29
<!-- generated:end -->
