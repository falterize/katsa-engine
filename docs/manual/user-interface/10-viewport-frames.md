# Viewport frames

A `ViewportFrame` shows a second 3D world inside the interface: a spinning item in an inventory, a character in a menu, a minimap.

**You will learn**

- how to put a world in a frame,
- its resolution,
- how it differs from the main world.

## A world in a frame

```lua
-- example
local frame = ui:create('ViewportFrame', {
    position = { 0, 20, 0, 20 },
    size = { 0, 240, 0, 240 },
}, ui.content)
local preview = ui:create('World3D', { name = 'Preview' }, frame)
local camera = preview:create('Camera3D', { position = { 0, 1, -4 }, fov = 40 })
preview.currentCamera = camera
local item = preview:create('Mesh3D', { shape = 'Box', size = { 1, 1, 1 }, position = { 0, 0, 0 } })
item.rotation = { 0, 30, 0 }
```

A frame owns at most one `World3D`. That world is separate from the main one: its own camera, lights, `Environment`, particles, physics and `timeScale`. Assets are shared with the scene, so a model is loaded once. Destroying the frame destroys its world.

Only a `Camera3D` that belongs to that same world can be its `currentCamera`. Assigning `nil` pauses 3D drawing but keeps the 2D overlay.

## Updating

A visible, enabled frame advances its world by itself (`autoUpdate = true`). Turn it off and call `preview:advance(dt)` yourself if the preview must stand still or is stepped with the game. A hidden frame does not draw or update.

## Resolution

`size` is the displayed rectangle; `canvasSize` is the size of the picture the world renders, as a UDim2 of the frame: `{ 1, 0, 1, 0 }` is the native size (the default), `{ 2, 0, 2, 0 }` doubles the resolution, `{ 0, 1024, 0, 512 }` asks for a fixed size. A bigger target costs memory and render time. For pixel art keep the picture small and let it scale up:

| Property | Meaning |
| --- | --- |
| `contentAspect` | `Ignore` (default), `Keep`, `KeepWidth`, `KeepHeight` or `Expand`: how the picture fits the frame |
| `contentScaleMode` | `Fractional` or `Integer` (whole-number scale, crisp pixels) |
| `contentFactor` | extra scale |
| `pixelate` | nearest-pixel sampling |

A `canvasSize` of `{ 0, 256, 0, 320 }` with `Keep`, `Integer` and `pixelate` gives a 256 x 320 pixel-art picture in the middle of the frame at a whole-number scale.

## Input

Pointer events work inside the frame: the position is mapped into the world's own interface. A `World2D` inside the preview world is its overlay, and its buttons work.

!!! note
    A frame draws a whole extra 3D scene. A handful is fine; a list with fifty of them is not. For a list of icons render each once to a texture, or use pictures.

**Next:** [Video](11-video.md).
