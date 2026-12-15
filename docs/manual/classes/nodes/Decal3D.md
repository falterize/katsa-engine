# Decal3D

*Node class*

Projects an image onto the surfaces it overlaps.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (35)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | — | — |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | {0.5, 0, 0.5, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| supportStatus | string | 'Ready' | — | — |  |  | Read-only text telling whether the current hardware can do this. |
| brightness | number | 1 | 0 | — |  |  | Colour multiplier applied after lighting. 1 keeps the colour, 0 is black, values above 1 brighten. |
| supportSize | table | {1, 1, 1} | — | — |  |  | Local bounding dimensions for non-Mesh3D support (including Attachment3D), default 1 x 1 x 1 world unit before support scale. |
| spatialPosition | table | {0, 0, 0} | — | — |  |  | Position in world space. |
| size | userdata | {1, 0, 1, 0} | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| anchorPoint | userdata | Vector2(0.5, 0.5) | — | — |  |  | Point of the node, in 0..1 of its own size, that `position` refers to. |
| relativeTo | string | 'XY' | — | — | XY, XX, YY |  | Layout space the position and size are measured in. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `size`. |
| face | string | 'Front' | — | — | Front, Back, Left, Right, Top, Bottom |  | Face of the target surface the decal is projected onto. |
| surfaceOffset | nil | — | — | — |  |  | Distance from the surface. |
| image | string | '' | — | — |  |  | Path of the image. |
| mode | nil | — | — | — | Decal, Texture, Tiles, Atlas |  | Operating mode. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | How the image is fitted to the node (for example stretch or tile). |
| pixelate | boolean | false | — | — |  |  | Draw with nearest-neighbour sampling instead of smoothing. |
| imageOffset | table | {0, 0} | — | — |  | imageMode = 'Decal' | Offset of the image inside the decal. |
| imageRotation | number | 0 | — | — |  |  | Rotation of the image in degrees. |
| color | userdata | {1, 1, 1} | — | — |  |  | Colour of the node. |
| onTop | boolean | false | — | — |  |  | Draw above the rest of the scene. |
| lightInfluence | number | 0 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| receiveShadow | nil | — | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| maxDistance | number | 500 | 0 | — |  |  | Render cutoff distance from the camera in world units; 0 disables it. |
| zIndex | number | 0 | — | — |  |  | Draw order among siblings; larger draws on top. |
| doubleSided | boolean | false | — | — |  |  | Draw both faces of every triangle. |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | How the image is interpreted: single image, atlas cell or XML sprite. |

## Own methods

- `mount` — source/engine/nodes/render/decal3D.lua:11
- `setAdornee` — source/engine/nodes/render/decal3D.lua:113
- `update` — source/engine/nodes/render/decal3D.lua:83
<!-- generated:end -->
