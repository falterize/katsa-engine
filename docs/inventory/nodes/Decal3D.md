# Decal3D

Base chain: Node3D → Node

## Properties (35)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | nil | — | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| position | userdata | userdata: 0x7feb5cc1e7e8 | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| supportStatus | string | 'Ready' | — | — |  |  | NO HINT |
| brightness | number | 1 | 0 | — |  |  | Colour multiplier applied after lighting. 1 keeps the colour, 0 is black, values above 1 brighten. |
| supportSize | table | {1, 1, 1} | — | — |  |  | Local bounding dimensions for non-Mesh3D support (including Attachment3D), default 1 x 1 x 1 world unit before support scale. |
| spatialPosition | table | {0, 0, 0} | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7feb5cf46858 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0.5, 0.5) | — | — |  |  | NO HINT |
| relativeTo | string | 'XY' | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| face | string | 'Front' | — | — | Front, Back, Left, Right, Top, Bottom |  | NO HINT |
| surfaceOffset | nil | — | — | — |  |  | NO HINT |
| image | string | '' | — | — |  |  | NO HINT |
| mode | nil | — | — | — | Decal, Texture, Tiles, Atlas |  | NO HINT |
| pixelate | boolean | false | — | — |  |  | NO HINT |
| tileSize | userdata | userdata: 0x7feb5cef65b8 | — | — |  | imageMode = 'Tiles' | UDim2 tile size relative to the selected area plus logical pixels. Decal3D Tiles converts world area using canvasPixelsPerUnit. |
| tileOffset | userdata | Vector2(0, 0) | — | — |  | imageMode = 'Tiles' | NO HINT |
| imageRotation | number | 0 | — | — |  |  | NO HINT |
| color | userdata | userdata: 0x7feb5cf0ac18 | — | — |  |  | NO HINT |
| onTop | boolean | false | — | — |  |  | NO HINT |
| lightInfluence | number | 0 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| receiveShadow | nil | — | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| maxDistance | number | 500 | 0 | — |  |  | Render cutoff distance from the camera in world units; 0 disables it. |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| doubleSided | boolean | false | — | — |  |  | NO HINT |
| imageMode | string | 'Tiles' | — | — | Decal, Texture, Tiles, Atlas, XML |  | NO HINT |

## Own methods

- `mount` — source/engine/nodes/render/decal3D.lua:11
- `setAdornee` — source/engine/nodes/render/decal3D.lua:113
- `update` — source/engine/nodes/render/decal3D.lua:83
