# Trail3D

*Node class*

A ribbon that follows a moving attachment.

```lua
-- fragment
world:create('Trail3D', { attachment0 = tip, lifetime = 0.5 })
```

<!-- generated:begin -->
Base chain: Node3D → Node

## Properties (29)

| key | type | default | min | max | options | visible when | hint |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be unique. |
| visible | boolean | true | — | — |  |  | Hide this node and descendants; hidden branches do not receive input or contribute to automatic scroll length. |
| enabled | boolean | true | — | — |  |  | Off: the node is skipped by the per-frame update (update, update3D, update2D). Its children are not disabled by it. |
| replicated | boolean | false | — | — |  |  | Whether the node is sent to clients by `katsa.net` replication. |
| transparency | number | 0 | 0 | 1 |  |  | 0 is opaque, 1 is invisible. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| atlasEnabled | boolean | false | — | — |  | imageMode in Decal/Atlas | Plays the atlas animation. |
| attachment0 | nil | — | — | — |  |  | Single: the node the trail follows (empty = this Trail3D). Dual: top edge. Any Node3D works, an Attachment3D is not required. |
| breakDistance | number | 10 | 0 | — |  |  | A jump longer than this (teleport) clears the trail instead of stretching it. 0 disables. |
| brightness | number | 1 | 0 | — |  |  | Colour multiplier applied after lighting. 1 keeps the colour, 0 is black, values above 1 brighten. |
| castShadow | boolean | false | — | — |  |  | Writes this node into the shadow maps as alpha tested geometry. |
| color | userdata | {1, 1, 1} | — | — |  |  | Colour of the node. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | How the image is fitted to the node (for example stretch or tile). |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | How the image is interpreted: single image, atlas cell or XML sprite. |
| lifetime | number | 1.5 | 0.01 | — |  |  | Seconds a point of the trail lives. |
| lightEmission | number | 0 | 0 | 1 |  |  | 0 blends normally, 1 adds the colour to the scene (glow). Values between mix both. |
| lightInfluence | number | 0 | 0 | 1 |  |  | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| maxDistance | number | 0 | 0 | — |  |  | Render cutoff distance from the camera in world units; 0 disables it. |
| maxLength | number | 0 | 0 | — |  |  | Longest path kept behind the head in world units; 0 is unlimited. |
| maxPoints | number | 256 | 2 | 1024 |  |  | Hard cap on stored points (memory bound). |
| minLength | number | 0.1 | 0 | — |  |  | World units the node must move before a new point is stored. Larger values give angular but cheaper trails. |
| pixelate | boolean | false | — | — |  |  | Draw with nearest-neighbour sampling instead of smoothing. |
| receiveShadow | boolean | false | — | — |  |  | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| texture | string | 'white' | — | — |  |  | Image path, for example scene://textures/trail.png. Empty or missing files render the diagnostic checker. Use pixelate for nearest filtering. |
| textureMode | string | 'Stretch' | — | — | Stretch, Wrap, Static | imageMode in Decal | Stretch: the image covers the whole ribbon. Wrap: it repeats every textureLength units and moves with the ribbon. Static: it repeats in world space and stays put while the ribbon moves. Tiles, Texture, Atlas and XML image modes always use their own mapping. |
| textureSpeed | number | 0 | — | — |  |  | Scroll speed of the image along the ribbon in repeats per second. |
| trailMode | string | 'Single' | — | — | Single, Dual |  | Single: follow one node, always facing the camera. Dual: two nodes mark the top and bottom of the trail (Roblox style). |
| width | number | 0.5 | 0 | — |  | trailMode = 'Single' | Single mode: width of the trail in world units. |
| zOffset | number | 0 | — | — |  |  | World units added to the sorting depth. Positive values draw the ribbon earlier (behind other transparent objects). |

## Own methods

- `clear` — source/engine/nodes/effects/trail3D.lua:117
- `initialize` — source/engine/nodes/effects/trail3D.lua:98
- `mount` — source/engine/nodes/effects/trail3D.lua:112
<!-- generated:end -->
