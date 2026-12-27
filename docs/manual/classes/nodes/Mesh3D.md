# Mesh3D

*Node class*

Draws a built-in shape or an imported geometry in a `World3D`. A mesh is only a picture: it does not collide
and it does not fall. To make it solid, put it under a `Body3D` that has a `Collider3D`.

```lua
-- example
local crate = world:create('Mesh3D', {
    shape = 'Box',
    size = { 2, 1, 1 },
    position = { 0, 0.5, 0 },
    color = { 0.8, 0.5, 0.2 },
    castShadow = true,
})
crate.rotation = { 0, 45, 0 }
```

`size` is the size of the geometry; `scale` scales the whole branch. `lightInfluence = 0` draws the mesh with its own
colour, ignoring lights and fog.

`size` means the same for the round shapes as for a `Collider3D`: a `Sphere` is as wide as `size[1]`, and a
`Capsule` is `size[1]` wide and `size[2]` high **in total**, with round ends at any height, so
`{ 0.8, 1.8, 0.8 }` is a 1.8 m person that matches the collider of the same size.

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (30)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Position in the parent space (Y up). For UI nodes see the UDim2 position of the layout. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Rotation in degrees. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Scale along each axis. |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| shape | string | 'Box' | — | — | Box, Sphere, Capsule, Plane, Quad |  | Built-in geometry: Box, Sphere, Capsule, Plane or Quad. Ignored when `geometry` is set. |
| maxDistance | number | 0 | 0 | — |  |  | Render cutoff distance from the camera in world units; 0 disables it. |
| geometry | table | {…} | — | — |  |  | Shape or geometry source of the mesh. |
| size | userdata | Vector3(1, 1, 1) | — | — |  |  | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| color | userdata | {1, 1, 1} | — | — |  |  | Colour of the node. |
| lightInfluence | number | 1 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| castShadow | boolean | true | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| receiveShadow | boolean | true | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| shadowGroup | string | 'Default' | — | — | Default, Player, SceneCamera | function | Layer group that decides which lights this node casts into and receives from. |
| doubleSided | boolean | false | — | — |  |  | Draw both faces of every triangle. |
| alphaCutoff | nil | — | 0 | 1 |  |  | Pixels with alpha below this value are discarded. |
| onTop | nil | — | — | — |  |  | Draw above the rest of the scene. |
| canQuery | nil | — | — | — |  |  | Whether pointer picking (clicks in a ViewportFrame, the editor) can hit the mesh. Off for helpers such as gizmos and grids. |
| zIndex | nil | — | -100000 | 100000 |  |  | Draw order among siblings; larger draws on top. |
| shadowBoundsPadding | nil | — | — | — |  |  | Extra space added around the shadow bounds. |
| maxBoneInfluences | number | 8 | 1 | 8 |  |  | Strongest weights retained per vertex (1..8), then normalized. Imported data stays intact. |
| bonePaletteLimit | number | 32 | 1 | 32 |  |  | Requested bones per draw (1..32). Triangles keep all required joints; smaller palettes may add draws. |
| effectiveBonePaletteLimit | number | 0 | — | — |  |  | Largest palette used; may exceed the request to preserve an indivisible triangle. |
| skinDrawCount | number | 0 | — | — |  |  | Draw pieces after applying skin limits. |
| blend | nil | — | — | — |  |  | Draw with alpha blending, sorted with the transparent objects (the glTF BLEND alpha mode). |

## Own methods

- `findBlendShapeByName` — source/engine/nodes/render/mesh3D.lua:80
- `getBlendShapeCount` — source/engine/nodes/render/mesh3D.lua:59
- `getBlendShapeName` — source/engine/nodes/render/mesh3D.lua:75
- `getBlendShapeValue` — source/engine/nodes/render/mesh3D.lua:85
- `getBlendShapes` — source/engine/nodes/render/mesh3D.lua:64
- `getCollisionPoints` — source/engine/nodes/render/mesh3D.lua:101
- `initialize` — source/engine/nodes/render/mesh3D.lua:37
- `mount` — source/engine/nodes/render/mesh3D.lua:46
- `setBlendShapeValue` — source/engine/nodes/render/mesh3D.lua:92
<!-- generated:end -->
