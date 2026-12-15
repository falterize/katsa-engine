# SurfaceAppearance3D

*Node class*

The material of a mesh: colour, metalness, roughness, normal and emission maps, alpha mode.

<!-- generated:begin -->
Base chain: Node

## Properties (23)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| alphaMode | string | 'Inherit' | — | — | Inherit, Opaque, Mask, Blend |  | How the material alpha is used. |
| color | userdata | {1, 1, 1} | — | — |  |  | Colour of the node. |
| colorMap | string | '' | — | — |  |  | Base colour texture. |
| emissionColor | userdata | {1, 1, 1} | — | — |  |  | Colour of the emission. |
| emissionMap | string | '' | — | — |  |  | Emission texture. |
| emissionStrength | number | 0 | 0 | — |  |  | Brightness of the emission. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | How the image is fitted to the node (for example stretch or tile). |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | How the image is interpreted: single image, atlas cell or XML sprite. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| metalness | number | 0 | 0 | 1 |  |  | Metalness, 0 dielectric to 1 metal. |
| metalnessMap | string | '' | — | — |  |  | Metalness texture. |
| normalMap | string | '' | — | — |  |  | Normal map texture. |
| normalScale | number | 1 | 0 | — |  |  | Strength of the normal map. |
| occlusionMap | string | '' | — | — |  |  | Ambient occlusion texture. |
| occlusionStrength | number | 1 | 0 | 1 |  |  | Strength of the occlusion map. |
| pixelate | boolean | false | — | — |  |  | Draw with nearest-neighbour sampling instead of smoothing. |
| roughness | number | 0.6 | 0 | 1 |  |  | Surface roughness, 0 mirror to 1 matte. |
| roughnessMap | string | '' | — | — |  |  | Roughness texture. |
| transparency | number | 0 | 0 | 1 |  |  | Material blend weight is 1-Transparency; active weights are normalized. Mesh opacity remains separate. |

## Own methods

- `initialize` — source/engine/nodes/render/surfaceAppearance3D.lua:31
- `mount` — source/engine/nodes/render/surfaceAppearance3D.lua:57
<!-- generated:end -->
