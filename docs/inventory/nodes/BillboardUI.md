# BillboardUI

Base chain: Node3D → Node

## Properties (35)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| inheritScale | boolean | false | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| supportStatus | string | 'Ready' | — | — |  |  | NO HINT |
| brightness | number | 1 | — | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| supportSize | table | {1, 1, 1} | — | — |  |  | Local bounding dimensions for non-Mesh3D support (including Attachment3D), default 1 x 1 x 1 world unit before support scale. |
| offset | userdata | Vector3(0, 0, 0) | — | — |  |  | BillboardUI anchor translation on support-local X/Y/Z axes, in world units. Ramp instead uses UDim2: Scale relative to the content area plus pixels. |
| offsetWorldSpace | userdata | Vector3(0, 0, 0) | — | — |  |  | BillboardUI anchor translation on world X/Y/Z axes, in world units. |
| extentsOffset | userdata | Vector3(0, 0, 0) | — | — |  |  | Panel displacement along camera Right/Up/Forward, in half dimensions of the camera-aligned support bounds. Does not move the anchor. |
| extentsOffsetWorldSpace | userdata | Vector3(0, 0, 0) | — | — |  |  | Panel displacement along world X/Y/Z, in half dimensions of world-aligned support bounds. Does not move the anchor. |
| screenPosition | userdata | userdata: 0x7faa3d9b8df0 | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7faa3da8ec70 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0.5, 0.5) | — | — |  |  | NO HINT |
| relativeTo | string | 'XY' | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| canvasSize | userdata | userdata: 0x7faa3d754160 | — | — |  |  | UDim2 relative to resolved Size. Screen base uses logical pixels; World3D base uses world dimensions times canvasPixelsPerUnit. GPU limits may proportionally reduce the canvas. |
| canvasPixelsPerUnit | number | 16 | — | — |  |  | Logical canvas pixels per world unit in World3D mode and Tiles. Screen mode uses logical Size pixels directly. |
| sizeMode | string | 'Screen' | — | — | Screen, World3D |  | NO HINT |
| debugEnabled | boolean | false | — | — |  |  | NO HINT |
| onTop | boolean | true | — | — |  |  | NO HINT |
| maxDistance | number | 500 | — | — |  |  | NO HINT |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| clip | boolean | false | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| doubleSided | nil | — | — | — |  |  | NO HINT |
| pixelate | nil | — | — | — |  |  | NO HINT |

## Own methods

- `extentDimensions` — source/engine/ui/spatial/billboardCanvas.lua:42
- `getWorldMatrix` — source/engine/ui/spatial/billboardPicking.lua:38
- `hit` — source/engine/ui/spatial/billboardPicking.lua:18
- `localPoint` — source/engine/ui/spatial/billboardPicking.lua:7
- `mount` — source/engine/nodes/render/billboardUI.lua:15
- `new` — source/engine/ui/spatial/billboard.lua:13
- `refresh` — source/engine/ui/spatial/billboardCanvas.lua:55
- `resolveCanvas` — source/engine/ui/spatial/billboardCanvas.lua:6
- `resolvedSize` — source/engine/ui/spatial/billboardCanvas.lua:25
- `setAdornee` — source/engine/ui/spatial/billboardPicking.lua:69
- `update` — source/engine/ui/spatial/billboardProjection.lua:8
