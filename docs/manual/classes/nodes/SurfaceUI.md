# SurfaceUI

*Node class*

Places a UI canvas on a surface in the 3D world, like a screen on a wall, and passes pointer hits through to it.

<!-- generated:begin -->
Base chain: BillboardUI → Node3D → Node

## Properties (33)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | {0.5, 0, 0.5, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| inheritScale | boolean | false | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| adornee | nil | — | — | — |  |  | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| supportStatus | string | 'Ready' | — | — |  |  | Read-only text telling whether the current hardware can do this. |
| brightness | number | 1 | 0 | — |  |  | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| supportSize | table | {1, 1, 1} | — | — |  |  | Local bounding dimensions for non-Mesh3D support (including Attachment3D), default 1 x 1 x 1 world unit before support scale. |
| size | userdata | {1, 0, 1, 0} | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| anchorPoint | userdata | Vector2(0.5, 0.5) | 0 | 1 |  |  | Point of the node, in 0..1 of its own size, that `position` refers to. |
| relativeTo | string | 'XY' | — | — | XY, XX, YY |  | Layout space the position and size are measured in. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `size`. |
| canvasSize | userdata | {0, 512, 0, 256} | — | — |  |  | UDim2 relative to resolved Size. Screen base uses logical pixels; World3D base uses world dimensions times canvasPixelsPerUnit. GPU limits may proportionally reduce the canvas. |
| canvasPixelsPerUnit | number | 16 | — | — |  |  | Logical canvas pixels per world unit in World3D mode and Tiles. Screen mode uses logical Size pixels directly. |
| sizeMode | string | 'World3D' | — | — | Screen, World3D |  | Whether `size` is in world units or screen pixels. |
| debugEnabled | boolean | false | — | — |  |  | Draw debug information. |
| onTop | boolean | false | — | — |  |  | Draw above the rest of the scene. |
| maxDistance | number | 500 | 0 | — |  |  | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| clip | boolean | true | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Draw order among siblings; larger draws on top. |
| doubleSided | nil | — | — | — |  |  | Draw both faces of every triangle. |
| pixelate | nil | — | — | — |  |  | Draw with nearest-neighbour sampling instead of smoothing. |
| face | string | 'Front' | — | — | Front, Back, Left, Right, Top, Bottom |  | Face of the target surface the decal is projected onto. |
| surfaceOffset | nil | — | 0.0001 | — |  |  | Distance from the surface. |
| spatialPosition | table | {0, 0, 0} | — | — |  |  | Position in world space. |

## Own methods

- `hit` — source/engine/nodes/render/surfaceUI.lua:49
- `localPoint` — source/engine/nodes/render/surfaceUI.lua:43
- `mount` — source/engine/nodes/render/surfaceUI.lua:11
- `update` — source/engine/nodes/render/surfaceUI.lua:37
<!-- generated:end -->
