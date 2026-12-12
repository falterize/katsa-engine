# ViewportFrame

Base chain: Frame → UINode → Node

## Properties (24)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| position | userdata | userdata: 0x7faa3d6789f8 | — | — |  |  | NO HINT |
| size | userdata | userdata: 0x7faa3d678678 | — | — |  |  | NO HINT |
| anchorPoint | userdata | Vector2(0, 0) | — | — |  |  | NO HINT |
| relativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | NO HINT |
| zIndex | number | 0 | — | — |  |  | NO HINT |
| backgroundColor | table | {0, 0, 0} | — | — |  |  | NO HINT |
| backgroundTransparency | number | 1 | — | — |  |  | NO HINT |
| clip | boolean | true | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| layoutStatus | nil | — | — | — |  |  | NO HINT |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| canvasSize | userdata | userdata: 0x7faa3d677a60 | — | — |  |  | UDim2 relative to resolved Size. Screen base uses logical pixels; World3D base uses world dimensions times canvasPixelsPerUnit. GPU limits may proportionally reduce the canvas. |
| autoUpdate | boolean | true | — | — |  |  | NO HINT |
| contentAspect | string | 'Ignore' | — | — | Ignore, Keep, KeepWidth, KeepHeight, Expand |  | What happens when the shape of the area differs from the base size: Ignore distorts, Keep adds bars, KeepWidth/KeepHeight keep one side and show more of the other, Expand grows both. |
| contentFactor | number | 1 | 0.1 | 16 |  |  | Zooms the content: it sees a size divided by this value. |
| contentScaleMode | string | 'Fractional' | — | — | Fractional, Integer |  | Integer rounds the scale down so every pixel is the same size. |
| pixelate | nil | — | — | — |  |  | NO HINT |

## Own methods

- `drawSelf` — source/engine/ui/nodes/viewportFrame.lua:57
- `getTexture` — source/engine/ui/nodes/viewportFrame.lua:46
- `getWorld` — source/engine/ui/nodes/viewportFrame.lua:36
- `initialize` — source/engine/ui/nodes/viewportFrame.lua:27
- `pointer` — source/engine/ui/nodes/viewportFrame.lua:159
- `updateContents` — source/engine/ui/nodes/viewportFrame.lua:50
