# Decals and world-space panels

Pictures and interface placed on the faces of 3D objects.

**You will learn**

- the faces of a mesh,
- `Decal3D` for pictures,
- `SurfaceUI` and `BillboardUI` for interface in the world.

## Faces

A decal or a panel sits on one of the six local faces of its parent's bounding box. The outward normal and the image axes:

| `face` | Normal | Image right / up |
| --- | --- | --- |
| `Front` | -Z | +X / +Y |
| `Back` | +Z | -X / +Y |
| `Left` | -X | -Z / +Y |
| `Right` | +X | +Z / +Y |
| `Top` | +Y | +X / +Z |
| `Bottom` | -Y | +X / -Z |

For a `Mesh3D` the faces use the geometry bounds times `size`, then the parent's world pose, so a decal turns and moves with its object. It is a flat rectangle, not a curved projection. `surfaceOffset` (0.03 by default) lifts it off the face to avoid z-fighting.

## Decal3D

```lua
-- fragment
local tile = world:create('Mesh3D', { name = 'Floor', shape = 'Box', size = { 30, 1, 30 } })
world:create('Decal3D', {
    face = 'Top',
    image = 'scene://textures/litter.png',
    imageMode = 'Decal',      -- one image; Texture repeats it, Tiles / Atlas / XML as for every image node
    lightInfluence = 1,       -- 0 (default) is unlit
    transparency = 0,
}, tile)
```

Transparent texels show the parent. `size` is a `UDim2` of the face, `imageRotation` turns the picture, `color` tints it, `zIndex` orders overlaps. A lit decal (`lightInfluence` above 0) takes lights, ambient and shadows; decals never cast shadows of their own.

## SurfaceUI

`SurfaceUI` is a real interface drawn on a face: buttons you can click in 3D.

```lua
-- example
local box = world:create('Mesh3D', { name = 'Terminal', shape = 'Box', size = { 2, 1, 0.2 } })
local panel = world:create('SurfaceUI', {
    name = 'TerminalScreen',
    face = 'Front',
    canvasSize = { 0, 512, 0, 256 },
    interactable = true,
}, box)
local button = panel.ui:labelButton({
    position = { 0.5, 0, 0.5, 0 }, size = { 0.8, 0, 0.4, 0 }, anchorPoint = { 0.5, 0.5 },
    text = 'Activate', textScaled = true,
}, panel)
button.click:connect(function() print('Activated') end)
```

Keep the aspect ratio of `canvasSize` equal to the face's physical size, or the letters stretch. The pointer is cast as a ray onto the panel and mapped to canvas pixels, so press, move, release and hover work, and a panel hidden behind a wall does not answer (`onTop = true` bypasses that). No collider is needed. Panels are unlit.

## BillboardUI

`BillboardUI` is the same idea for a panel that always faces the camera: names above heads, health bars, markers. `sizeMode = 'Screen'` keeps a constant pixel size at any distance, `'World3D'` a physical size. Attach it to a node with `adornee`. More in [World-space UI](../user-interface/09-world-space-ui.md).

**Next:** [Animation](11-animation.md).
