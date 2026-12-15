# World-space UI

Widgets do not have to sit on the screen. A `BillboardUI` floats over a 3D object and always faces the camera; a `SurfaceUI` is painted on a face of a mesh. Both use the same widgets, layout, text and pointer signals as the screen.

**You will learn**

- name tags and health bars with `BillboardUI`,
- screens and terminals with `SurfaceUI`,
- how clicks reach them.

## BillboardUI

```lua
-- example
local npc = world:create('Mesh3D', { name = 'Guide', shape = 'Capsule', size = { 0.8, 1.8, 0.8 }, position = { 0, 0.9, 5 } })
local tag = world:create('BillboardUI', {
    name = 'NameTag',
    adornee = npc,
    offset = { 0, 1.4, 0 },
    size = { 0, 160, 0, 40 },
    maxDistance = 30,
}, npc)
local label = tag:create('Label', { text = 'Guide', size = { 1, 0, 1, 0 }, textScaled = true }, tag)
```

`adornee` is the node the tag follows (its parent by default); `offset` moves it in the view direction's screen space, `extentsOffset` and `offsetWorldSpace` in other spaces. `sizeMode` is `'Screen'` (a fixed size in screen units, like a HUD) or `'World3D'` (it shrinks with distance). The panel is hidden beyond `maxDistance` (default 500). `onTop = true` draws it above the geometry; the default respects depth, so a wall hides the tag.

## SurfaceUI

```lua
-- example
local box = world:create('Mesh3D', { name = 'Terminal', shape = 'Box', size = { 2, 1, 0.2 }, position = { 0, 1, 3 } })
local panel = world:create('SurfaceUI', {
    name = 'TerminalScreen',
    face = 'Front',
    canvasSize = { 0, 512, 0, 256 },
}, box)
local button = panel.ui:labelButton({
    text = 'Activate',
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    size = { 0.8, 0, 0.4, 0 },
    textScaled = true,
}, panel)
button.click:connect(function() print('activated') end)
```

`face` is `Front`, `Back`, `Left`, `Right`, `Top` or `Bottom` of the parent's box (`Front` is the side toward **-Z**). `canvasSize` is the picture the panel draws in pixels: keep its proportions equal to the face, or the glyphs stretch. `surfaceOffset` (default 0.03) lifts the panel off the face against z-fighting. By default the panel has no back (`doubleSided = false`) and is occluded by geometry.

## Clicks

A pointer ray is cast into the world, and where it hits a panel it becomes a position on that panel's canvas. The panel then gets `press`, `move`, `release` and `click` like any screen widget. A press that begins on a panel keeps going until the release, even if the pointer leaves it. No collider is needed. Screen UI over the panel takes the click first.

!!! note
    World UI is **unlit**: it does not get darker in a dark room. Use `brightness` and `transparency` on the panel if you need to dim it.

**Next:** [Viewport frames](10-viewport-frames.md).
