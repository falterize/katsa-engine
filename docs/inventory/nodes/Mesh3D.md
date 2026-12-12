# Mesh3D

Base chain: Node3D → Node

## Properties (28)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | NO HINT |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | nil | — | — | — |  |  | Suspend input and material time in this UI branch; modifiers stop applying. BillboardUI retains its last canvas. Visible content remains displayed. |
| replicated | boolean | false | — | — |  |  | NO HINT |
| transparency | number | 0 | — | — |  |  | NO HINT |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | NO HINT |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
| inheritScale | nil | — | — | — |  |  | Include spatial parent scale in this node frame and local translation. False strips parent scale; descendants inherit the resulting frame according to their own setting. Attachment3D defaults false. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| shape | string | 'Box' | — | — | Box, Sphere, Capsule, Plane, Quad |  | Built-in geometry: Box, Sphere, Capsule, Plane or Quad. Ignored when `geometry` is set. |
| maxDistance | number | 0 | 0 | — |  |  | Render cutoff distance from the camera in world units; 0 disables it. |
| geometry | table | {…} | — | — |  |  | NO HINT |
| size | userdata | Vector3(1, 1, 1) | — | — |  |  | NO HINT |
| color | userdata | userdata: 0x7faa3d71f930 | — | — |  |  | NO HINT |
| lightInfluence | number | 1 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| castShadow | boolean | true | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| receiveShadow | boolean | true | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| shadowGroup | string | 'Default' | — | — | Default, Player, SceneCamera | function | Layer group that decides which lights this node casts into and receives from. |
| doubleSided | boolean | false | — | — |  |  | NO HINT |
| alphaCutoff | nil | — | — | — |  |  | NO HINT |
| onTop | nil | — | — | — |  |  | NO HINT |
| zIndex | nil | — | — | — |  |  | NO HINT |
| shadowBoundsPadding | nil | — | — | — |  |  | NO HINT |
| bonePaletteLimit | number | 32 | 1 | 32 |  |  | Requested bones per draw (1..32). Triangles keep all required joints; smaller palettes may add draws. |
| effectiveBonePaletteLimit | number | 0 | — | — |  |  | Largest palette used; may exceed the request to preserve an indivisible triangle. |
| maxBoneInfluences | number | 8 | 1 | 8 |  |  | Strongest weights retained per vertex (1..8), then normalized. Imported data stays intact. |
| skinDrawCount | number | 0 | — | — |  |  | Draw pieces after applying skin limits. |

## Own methods

- `findBlendShapeByName` — source/engine/nodes/render/mesh3D.lua:69
- `getBlendShapeCount` — source/engine/nodes/render/mesh3D.lua:49
- `getBlendShapeName` — source/engine/nodes/render/mesh3D.lua:64
- `getBlendShapeValue` — source/engine/nodes/render/mesh3D.lua:73
- `getBlendShapes` — source/engine/nodes/render/mesh3D.lua:54
- `getCollisionPoints` — source/engine/nodes/render/mesh3D.lua:84
- `initialize` — source/engine/nodes/render/mesh3D.lua:27
- `mount` — source/engine/nodes/render/mesh3D.lua:36
- `setBlendShapeValue` — source/engine/nodes/render/mesh3D.lua:79
