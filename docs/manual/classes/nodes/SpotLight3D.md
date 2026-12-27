# SpotLight3D

*Node class*

A cone of light with a range and an angle.

```lua
-- fragment
world:create('SpotLight3D', { position = { 0, 5, 0 }, rotation = { -90, 0, 0 }, range = 15 })
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (16)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the light is ignored (it neither lights nor casts shadows). |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| color | userdata | {255, 255, 255} | — | — |  |  | Colour of the node. |
| brightness | number | 3 | 0 | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| range | number | 100 | 0.501 | — |  |  | Distance at which the light fades out. |
| radius | number | 5 | 0 | — |  |  | Radius of the lit disc at distance `range`, in world units: with `range` it sets the cone (half angle atan(radius / range)); the edge softens over the outer quarter. |
| castShadow | boolean | true | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| shadowGroup | string | 'Default' | — | — | Default, Player, SceneCamera | function | Layer group that decides which lights this node casts into and receives from. |
| rainbow | nil | — | — | — |  |  | Cycles the light colour over time. |
| fogClearing | number | 0.5 | 0 | 1 |  |  | How much of the scene's volumetric fog this light burns away where it shines, like a fog lamp (0..1). Needs Fog > volumetric and lightClearing. |
| forceUpdate | nil | — | — | — |  |  | Refresh the shadow map every frame instead of at the distance-based rate (Lighting > nearUpdateHz / farUpdateHz). For a light that moves with the camera. |

## Own methods

- `initialize` — source/engine/components/illumination/light.lua:9
- `mount` — source/engine/components/illumination/light.lua:14
<!-- generated:end -->
