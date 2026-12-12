# SurfaceAppearance3D

Base chain: Node

## Properties (23)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| alphaMode | string | 'Inherit' | — | — | Inherit, Opaque, Mask, Blend |  | NO HINT |
| color | userdata | userdata: 0x7faa3d6f04c8 | — | — |  |  | NO HINT |
| colorMap | string | '' | — | — |  |  | NO HINT |
| emissionColor | userdata | userdata: 0x7faa3d6f0170 | — | — |  |  | NO HINT |
| emissionMap | string | '' | — | — |  |  | NO HINT |
| emissionStrength | number | 0 | 0 | — |  |  | NO HINT |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | NO HINT |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| metalness | number | 0 | 0 | 1 |  |  | NO HINT |
| metalnessMap | string | '' | — | — |  |  | NO HINT |
| normalMap | string | '' | — | — |  |  | NO HINT |
| normalScale | number | 1 | 0 | — |  |  | NO HINT |
| occlusionMap | string | '' | — | — |  |  | NO HINT |
| occlusionStrength | number | 1 | 0 | 1 |  |  | NO HINT |
| pixelate | boolean | false | — | — |  |  | NO HINT |
| roughness | number | 0.6 | 0 | 1 |  |  | NO HINT |
| roughnessMap | string | '' | — | — |  |  | NO HINT |
| transparency | number | 0 | 0 | 1 |  |  | Material blend weight is 1-Transparency; active weights are normalized. Mesh opacity remains separate. |

## Own methods

- `initialize` — source/engine/nodes/render/surfaceAppearance3D.lua:31
- `mount` — source/engine/nodes/render/surfaceAppearance3D.lua:57
