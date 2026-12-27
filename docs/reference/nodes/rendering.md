# Rendering nodes

Meshes, materials, decals, shaders and 3D-space UI surfaces.


Node index: [BillboardUI](#billboardui), [Decal3D](#decal3d), [Mesh3D](#mesh3d), [Shader3D](#shader3d), [SurfaceAppearance3D](#surfaceappearance3d), [SurfaceUI](#surfaceui)

### BillboardUI

A UI surface placed in 3D space that turns to face the camera.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `adornee` | node | — | — | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| `supportStatus` | string | `Ready` | — | Read-only text telling whether the current hardware can do this. |
| `brightness` | number | `1` | 0… | Nonnegative RGB multiplier. 1 preserves content brightness. Does not change alpha, emit light or generate bloom. |
| `supportSize` | table | `{1, 1, 1}` | — | Local bounding dimensions for non-Mesh3D support (including Attachment3D), default 1 x 1 x 1 world unit before support scale. |
| `offset` | vector3 | `{0, 0, 0}` | — | Anchor translation on the support-local X/Y/Z axes, in world units. |
| `offsetWorldSpace` | vector3 | `{0, 0, 0}` | — | BillboardUI anchor translation on world X/Y/Z axes, in world units. |
| `extentsOffset` | vector3 | `{0, 0, 0}` | — | Panel displacement along camera Right/Up/Forward, in half dimensions of the camera-aligned support bounds. Does not move the anchor. |
| `extentsOffsetWorldSpace` | vector3 | `{0, 0, 0}` | — | Panel displacement along world X/Y/Z, in half dimensions of world-aligned support bounds. Does not move the anchor. |
| `screenPosition` | udim2 | `{0, 0, 0, 0}` | — | Position on the screen. |
| `size` | udim2 | `{0, 240, 0, 120}` | — | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| `anchorPoint` | vector2 | `{0.5, 0.5}` | 0…1 | Point of the node, in 0..1 of its own size, that `position` refers to. |
| `relativeTo` | string | `XY` | `XY`, `XX`, `YY` | Layout space the position and size are measured in. |
| `positionRelativeTo` | string | — | `XY`, `XX`, `YY` | Overrides the layout space of `position`. |
| `sizeRelativeTo` | string | — | `XY`, `XX`, `YY` | Overrides the layout space of `size`. |
| `canvasSize` | udim2 | `{0, 240, 0, 120}` | — | UDim2 relative to resolved Size. Screen base uses logical pixels; World3D base uses world dimensions times canvasPixelsPerUnit. GPU limits may proportionally reduce the canvas. |
| `canvasPixelsPerUnit` | number | `16` | — | Logical canvas pixels per world unit in World3D mode and Tiles. Screen mode uses logical Size pixels directly. |
| `sizeMode` | string | `Screen` | `Screen`, `World3D` | Whether `size` is in world units or screen pixels. |
| `debugEnabled` | boolean | `false` | — | Draw debug information. |
| `onTop` | boolean | `true` | — | Draw above the rest of the scene. |
| `maxDistance` | number | `500` | 0… | Beyond this distance from the camera the node is hidden. 0 means no limit. |
| `interactable` | boolean | `true` | — | Allow mouse/touch input in this branch. False cancels captures without stopping visual material updates or modifier work. |
| `clip` | boolean | `false` | — | Clip descendant UI to this container rectangle. False allows descendants outside its bounds; ancestor clips still apply. |
| `clipMode` | string | — | `Inherit`, `Ignore` | Inherit keeps the clips of the ancestors; Ignore drops them (a popup that may leave its containers) but never leaves a ScrollFrame window. The node can still clip its own descendants with clip. |
| `zIndex` | number | `0` | -100000…100000 | Draw order among siblings; larger draws on top. |
| `doubleSided` | boolean | — | — | Draw both faces of every triangle. |
| `pixelate` | boolean | — | — | Draw with nearest-neighbour sampling instead of smoothing. |

Methods:

- `BillboardUI:extentDimensions()` — Returns the width, height and depth of the support the panel is attached to.
- `BillboardUI:getWorldMatrix()` — Returns the world matrix of the panel, rebuilt only when its inputs changed.
- `BillboardUI:hit(world, camera, x, y)` — Returns the widget under a screen point, or nil when the panel is not hit.
- `BillboardUI:localPoint(x, y)` — Converts a screen point to a point on the panel's canvas, plus the ray distance.
- `BillboardUI:refresh()` — Rebuilds the canvas texture when its resolved size or filter changed.
- `BillboardUI:resolveCanvas(camera)` — Resolves the logical canvas size in pixels, limited by the texture budget.
- `BillboardUI:resolvedSize(camera)` — Returns the panel size in the units of its sizeMode.
- `BillboardUI:setAdornee(reference)` — Attaches the panel to a Node3D (or detaches it with nil).
- `BillboardUI:update(world, camera)` — Validates the panel and projects it to the screen for the given camera.

### Decal3D

A texture projected onto nearby 3D surfaces (or drawn static) from an image, atlas or XML sprite.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `adornee` | node | — | — | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| `supportStatus` | string | `Ready` | — | Read-only text telling whether the current hardware can do this. |
| `brightness` | number | `1` | 0… | Colour multiplier applied after lighting. 1 keeps the colour, 0 is black, values above 1 brighten. |
| `supportSize` | table | `{1, 1, 1}` | — | Local bounding dimensions for non-Mesh3D support (including Attachment3D), default 1 x 1 x 1 world unit before support scale. |
| `spatialPosition` | table | `{0, 0, 0}` | — | Position in world space. |
| `size` | udim2 | `{1, 0, 1, 0}` | — | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| `anchorPoint` | vector2 | `{0.5, 0.5}` | 0…1 | Point of the node, in 0..1 of its own size, that `position` refers to. |
| `relativeTo` | string | `XY` | `XY`, `XX`, `YY` | Layout space the position and size are measured in. |
| `positionRelativeTo` | string | — | `XY`, `XX`, `YY` | Overrides the layout space of `position`. |
| `sizeRelativeTo` | string | — | `XY`, `XX`, `YY` | Overrides the layout space of `size`. |
| `face` | string | `Front` | `Front`, `Back`, `Left`, `Right`, `Top`, `Bottom` | Face of the target surface the decal is projected onto. |
| `surfaceOffset` | number | — | 0.0001… | Distance from the surface. |
| `image` | string | `''` | — | Path of the image. |
| `fitMode` | string | `Stretch` | `Fit`, `Crop`, `Stretch` | How the image is fitted to the node (for example stretch or tile). *Shown when `imageMode` is one of `Decal`, `Atlas`, `XML`.* |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `textureSize` | vector2 | `{8, 8}` | — | Texture repetition size along surface U/V, in world units. Object resize changes repeat count. *Shown when `imageMode` = `Texture`.* |
| `textureOffset` | vector2 | `{0, 0}` | — | Shifts the texture coordinates. *Shown when `imageMode` = `Texture`.* |
| `tileSize` | udim2 | `{0.25, 0, 0.25, 0}` | — | Tiles mode: size of one tile as a UDim2 (a share of the area plus logical pixels). World-space nodes convert their area with canvasPixelsPerUnit. *Shown when `imageMode` = `Tiles`.* |
| `tileOffset` | vector2 | `{0, 0}` | — | Shifts the tiling. *Shown when `imageMode` = `Tiles`.* |
| `canvasPixelsPerUnit` | number | `16` | — | Logical canvas pixels per world unit in World3D mode and Tiles. Screen mode uses logical Size pixels directly. |
| `imageOffset` | table | `{0, 0}` | — | Offset of the image inside the decal. *Shown when `mode` = `Decal`.* |
| `imageRotation` | number | `0` | — | Rotation of the image in degrees. |
| `color` | color | `{1, 1, 1}` | — | Colour of the node. |
| `onTop` | boolean | `false` | — | Draw above the rest of the scene. |
| `lightInfluence` | number | `0` | 0…1 | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| `receiveShadow` | boolean | — | — | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| `maxDistance` | number | `500` | 0… | Render cutoff distance from the camera in world units; 0 disables it. |
| `zIndex` | number | `0` | -100000…100000 | Draw order among siblings; larger draws on top. |
| `doubleSided` | boolean | `false` | — | Draw both faces of every triangle. |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{1, 1}` | — | Columns and rows of the atlas image. *Shown when `imageMode` = `Atlas`.* |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |

Methods:

- `Decal3D:setAdornee(reference)` — Sets the adornee: the node or surface the decal is projected onto instead of its parent; nil clears it.
- `Decal3D:update(world, camera)` — Rebinds the image, the XML manifest or the image mode when their properties changed. Called by the renderer.

### Mesh3D

A drawable 3D mesh: built-in shapes or loaded geometry, colour, lighting and shadow flags, skinning and blend shapes.

Base class and inherited properties: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `shape` | string | `Box` | `Box`, `Sphere`, `Capsule`, `Plane`, `Quad` | Built-in geometry: Box, Sphere, Capsule, Plane or Quad. Ignored when `geometry` is set. |
| `maxDistance` | number | `0` | 0… | Render cutoff distance from the camera in world units; 0 disables it. |
| `geometry` | table | `table` | — | Shape or geometry source of the mesh. |
| `size` | vector3 | `{1, 1, 1}` | — | Size of the node. UI nodes use a UDim2 (scale and pixels). |
| `color` | color | `{1, 1, 1}` | — | Colour of the node. |
| `lightInfluence` | number | `1` | 0…1 | 0: unlit, the node shows its own colour and ignores lights, shadows, fog and tone mapping. 1: fully lit by the scene. Values in between blend the two. |
| `castShadow` | boolean | `true` | — | Writes this node into the shadow maps as alpha tested geometry. |
| `receiveShadow` | boolean | `true` | — | Shadows from other objects darken this node. It only shows when the node is lit (see its light settings). |
| `shadowGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group that decides which lights this node casts into and receives from. *Shown when the node state allows it.* |
| `doubleSided` | boolean | `false` | — | Draw both faces of every triangle. |
| `alphaCutoff` | number | — | 0…1 | Pixels with alpha below this value are discarded. |
| `onTop` | boolean | — | — | Draw above the rest of the scene. |
| `canQuery` | boolean | — | — | Whether pointer picking (clicks in a ViewportFrame, the editor) can hit the mesh. Off for helpers such as gizmos and grids. |
| `zIndex` | number | — | -100000…100000 | Draw order among siblings; larger draws on top. |
| `shadowBoundsPadding` | number | — | — | Extra space added around the shadow bounds. |
| `bonePaletteLimit` | number | `32` | 1…32 | Requested bones per draw (1..32). Triangles keep all required joints; smaller palettes may add draws. |
| `effectiveBonePaletteLimit` | number | `0` | — | Largest palette used; may exceed the request to preserve an indivisible triangle. |
| `maxBoneInfluences` | number | `8` | 1…8 | Strongest weights retained per vertex (1..8), then normalized. Imported data stays intact. |
| `skinDrawCount` | number | `0` | — | Draw pieces after applying skin limits. |
| `blend` | boolean | — | — | Draw with alpha blending, sorted with the transparent objects (the glTF BLEND alpha mode). |
| `surfaceAppearance` | table | — | — | Creation only: the properties of a SurfaceAppearance3D child to create with the mesh. |

Methods:

- `Mesh3D:findBlendShapeByName(name)` — Returns the 1-based index of the shape called `name`, or nil.
- `Mesh3D:getBlendShapeCount()` — Blend shapes (Blender Shape Keys). Names follow Godot's MeshInstance3D; indices are 1-based. A shape is addressed by name or index. Imported models without morph targets report zero.
- `Mesh3D:getBlendShapeName(index)` — Returns the name of a blend shape (morph target) by its index, or nil.
- `Mesh3D:getBlendShapeValue(shape)` — Returns the weight of a blend shape given by name or index, or nil.
- `Mesh3D:getBlendShapes()` — A new table { [1] = 'Smile', [2] = 'Wide' }: index to shape name, in glTF target order.
- `Mesh3D:getCollisionPoints(body, options)` — Returns the points and triangle indices of the mesh for a physics collider, copied so the render geometry is never changed.
- `Mesh3D:setBlendShapeValue(shape, value)` — Sets the weight of a blend shape given by name or index (0 off, 1 full).

### Shader3D

Applies a custom shader to the 3D nodes below it.

Base class and inherited properties: [Folder](core.md#folder) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Off: the shader is not applied. |
| `animated` | boolean | `false` | — | Updates the shader every frame. |
| `boundsMode` | string | `Conservative` | `Conservative`, `Padding` | How the render bounds of the shader are computed. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Layer group of the shader: it acts on the objects (in its scope) whose group, or an ancestor's, interacts with this one, as a camera sees. |
| `shaderLayer` | string | `Default3D` | `Default2D`, `Default3D` | Shader layer: priority and interactions with the other shaders and the engine systems (lighting, shadows, fog) on the same objects. |
| `shaderPath` | string | `''` | — | Path of the shader file. |
| `shadowBoundsPadding` | number | `0` | 0… | Extra space added around the shadow bounds. *Shown when `boundsMode` = `Padding`.* |
| `transparency` | number | `0` | 0…1 | How much of what the shader is given shows through its result (0 = only the shader, 1 = as if it were not there: it does not run). |
| `uniforms` | table | `{}` | — | Values passed to the shader uniforms by name. |
| `zIndex` | number | `0` | -100000…100000 | Order among the shaders on the same node; larger runs later. |

### SurfaceAppearance3D

PBR material for a Mesh3D parent: colour, normal, metalness, roughness, occlusion and emission maps.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `alphaCutoff` | number | `0.5` | 0…1 | Pixels with alpha below this value are discarded. *Shown when `alphaMode` = `Mask`.* |
| `alphaMode` | string | `Inherit` | `Inherit`, `Opaque`, `Mask`, `Blend` | How the material alpha is used. |
| `atlasFrame` | number | `0` | — | Index of the atlas cell shown. *Shown when `imageMode` is one of `Atlas`, `XML`.* |
| `atlasGrid` | vector2 | `{1, 1}` | — | Columns and rows of the atlas image. *Shown when `imageMode` = `Atlas`.* |
| `color` | color | `{1, 1, 1}` | — | Colour of the node. |
| `colorMap` | string | `''` | — | Base colour texture. |
| `emissionColor` | color | `{1, 1, 1}` | — | Colour of the emission. |
| `emissionMap` | string | `''` | — | Emission texture. |
| `emissionStrength` | number | `0` | 0… | Brightness of the emission. |
| `fitMode` | string | `Stretch` | `Fit`, `Crop`, `Stretch` | How the image is fitted to the node (for example stretch or tile). *Shown when `imageMode` is one of `Decal`, `Atlas`, `XML`.* |
| `imageMode` | string | `Decal` | `Decal`, `Texture`, `Tiles`, `Atlas`, `XML` | How the image is interpreted: single image, atlas cell or XML sprite. |
| `layerGroup` | string | `Default` | `Default`, `Player`, `SceneCamera` | Named visibility group chosen from the scene matrix. Legacy internal mask: camera.layers and shadow masks test shared bits. Not a physics collision group. Example: 1, 2 or 3 (both). |
| `metalness` | number | `0` | 0…1 | Metalness, 0 dielectric to 1 metal. |
| `metalnessMap` | string | `''` | — | Metalness texture. |
| `normalMap` | string | `''` | — | Normal map texture. |
| `normalScale` | number | `1` | 0… | Strength of the normal map. |
| `occlusionMap` | string | `''` | — | Ambient occlusion texture. |
| `occlusionStrength` | number | `1` | 0…1 | Strength of the occlusion map. |
| `pixelate` | boolean | `false` | — | Draw with nearest-neighbour sampling instead of smoothing. |
| `roughness` | number | `0.6` | 0…1 | Surface roughness, 0 mirror to 1 matte. |
| `roughnessMap` | string | `''` | — | Roughness texture. |
| `textureOffset` | vector2 | `{0, 0}` | — | Shifts the texture coordinates. *Shown when `imageMode` = `Texture`.* |
| `textureSize` | vector2 | `{32, 32}` | — | Texture repetition size along surface U/V, in world units. Object resize changes repeat count. *Shown when `imageMode` = `Texture`.* |
| `tileOffset` | vector2 | `{0, 0}` | — | Shifts the tiling. *Shown when `imageMode` = `Tiles`.* |
| `tileSize` | udim2 | `{0, 32, 0, 32}` | — | Tiles mode: size of one tile as a UDim2 (a share of the area plus logical pixels). World-space nodes convert their area with canvasPixelsPerUnit. *Shown when `imageMode` = `Tiles`.* |
| `transparency` | number | `0` | 0…1 | Material blend weight is 1-Transparency; active weights are normalized. Mesh opacity remains separate. |
| `xml` | string | `''` | — | Path of the XML manifest that describes the atlas and its animations. *Shown when `imageMode` = `XML`.* |

### SurfaceUI

A UI surface drawn on a 3D surface, with pointer picking through the surface.

Base class and inherited properties: [BillboardUI](rendering.md#billboardui) → [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `face` | string | `Front` | `Front`, `Back`, `Left`, `Right`, `Top`, `Bottom` | Face of the target surface the decal is projected onto. |
| `surfaceOffset` | number | — | 0.0001… | Distance from the surface. |
| `spatialPosition` | table | `{0, 0, 0}` | — | Position in world space. |

Methods:

- `SurfaceUI:hit(world, camera, x, y)` — Returns the UI node under the screen point x, y on this surface, or nil when the point misses the surface.
- `SurfaceUI:localPoint(x, y)` — Converts a screen point to a point on the surface in canvas pixels, or nil when it misses.
- `SurfaceUI:update(world, camera)` — Resolves the canvas for the camera and refreshes the faces the surface draws. Called by the renderer.
