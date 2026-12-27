# TileMap

*Node class*

A grid of tiles drawn from an atlas, with terrain filling and collider generation.

<!-- generated:begin -->
Base chain: Frame → UINode → Node

## Properties (25)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| anchorPoint | userdata | Vector2(0, 0) | 0 | 1 |  |  | Point of the node, in 0..1 of its own size, that `position` refers to. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Layout space the position and size are measured in. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Overrides the layout space of `size`. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Draw order among siblings; larger draws on top. |
| layoutStatus | nil | — | — | — |  |  | Read-only layout diagnostics. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| interactable | boolean | true | — | — |  |  | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| backgroundColor | table | {0, 0, 0} | 0 | 1 |  |  | Background colour. |
| backgroundTransparency | number | 1 | 0 | 1 |  |  | Background transparency, 0 opaque to 1 invisible. |
| clip | nil | — | — | — |  |  | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| capture | nil | — | — | — |  |  | Take pointer input over this rectangle even without click handlers, so nothing under it receives it. |
| tileSet | string | '' | — | — |  |  | Lua file that returns the tileset: image, tile grid, solid tiles and terrains. |
| mapFile | string | '' | — | — |  |  | Lua file with saved cells (TileMap:toData). Loaded when it changes. |
| cellSize | table | {16, 16} | — | — |  |  | Size of one cell on screen, in UI pixels. |
| pixelate | boolean | true | — | — |  |  | Sharp pixels instead of smoothing; right for pixel art. |
| imageColor | nil | — | 0 | 1 |  |  | Tint multiplied with the image. |
| imageTransparency | nil | — | 0 | 1 |  |  | Transparency of the image. |

## Own methods

- `buildColliders` — source/engine/ui/nodes/tileMap.lua:221
- `cellAt` — source/engine/ui/nodes/tileMap.lua:178
- `cellOrigin` — source/engine/ui/nodes/tileMap.lua:184
- `clear` — source/engine/ui/nodes/tileMap.lua:79
- `drawSelf` — source/engine/ui/nodes/tileMap.lua:311
- `eraseCell` — source/engine/ui/nodes/tileMap.lua:125
- `fill` — source/engine/ui/nodes/tileMap.lua:147
- `fillTerrain` — source/engine/ui/nodes/tileMap.lua:162
- `getCell` — source/engine/ui/nodes/tileMap.lua:130
- `getLayer` — source/engine/ui/nodes/tileMap.lua:53
- `getTileSet` — source/engine/ui/nodes/tileMap.lua:91
- `initialize` — source/engine/ui/nodes/tileMap.lua:40
- `isSolid` — source/engine/ui/nodes/tileMap.lua:189
- `layerNames` — source/engine/ui/nodes/tileMap.lua:65
- `loadData` — source/engine/ui/nodes/tileMap.lua:271
- `pointer` — source/engine/ui/nodes/tileMap.lua:303
- `setCell` — source/engine/ui/nodes/tileMap.lua:120
- `setLayerVisible` — source/engine/ui/nodes/tileMap.lua:74
- `setTerrain` — source/engine/ui/nodes/tileMap.lua:156
- `solidRects` — source/engine/ui/nodes/tileMap.lua:213
- `tileProperty` — source/engine/ui/nodes/tileMap.lua:204
- `toData` — source/engine/ui/nodes/tileMap.lua:250
<!-- generated:end -->
