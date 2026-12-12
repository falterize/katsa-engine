# SpotLight3D

Base chain: Node3D → Node

## Properties (15)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| color | userdata | userdata: 0x7faa3d76e4a8 | — | — |  |  | NO HINT |
| brightness | number | 3 | — | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| range | number | 100 | — | — |  |  | NO HINT |
| radius | number | 5 | — | — |  |  | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| castShadow | boolean | true | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| shadowGroup | string | 'Default' | — | — | Default, Player, SceneCamera | function | Layer group that decides which lights this node casts into and receives from. |
| rainbow | nil | — | — | — |  |  | NO HINT |
| fogClearing | number | 0.5 | — | — |  |  | How much of the scene's volumetric fog this light burns away where it shines, like a fog lamp (0..1). Needs Fog > volumetric and lightClearing. |

## Own methods

- `initialize` — source/engine/components/illumination/light.lua:9
- `mount` — source/engine/components/illumination/light.lua:14
