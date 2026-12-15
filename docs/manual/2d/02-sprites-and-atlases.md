# Sprites and atlases

How to draw a character or an object in a 2D world, and how to animate it.

**You will learn**

- a sprite as an `ImageRect` under a `Node2D` or a collider,
- atlas frames,
- a manifest with named clips.

## A sprite

A 2D picture is a UI node used as a *visual child* of a spatial node. The spatial node (`Node2D`, `Body2D`, `Collider2D`) has the position in the world; the picture fills it with `size = { 1, 0, 1, 0 }`.

```lua
-- example
local hero = ui:create('Body2D', { name = 'Hero', position = { 0, 100 }, size = { 32, 48 } })
local collider = ui:create('Collider2D', { size = { 32, 48 } }, hero)
local picture = ui:create('ImageRect', {
    image = 'scene://textures/hero.png',
    size = { 1, 0, 1, 0 },
    pixelate = true,
}, collider)
```

The collider is the physical part; its children are only pictures, and they move and turn with it. A sprite that is **not** physical goes under a `Node2D`. Y is up for the node and the picture follows. Pictures have the usual `zIndex`; use it for what is in front of what (the player over the ground).

## Atlas frames

A sprite sheet is one image of equal cells. Use the `Atlas` mode and choose a cell by `atlasFrame` (counted from 0, left to right, then down):

```lua
-- example
local sprite = ui:create('ImageRect', {
    image = 'scene://textures/hero-sheet.png',
    imageMode = 'Atlas',
    atlasGrid = { 4, 2 },       -- 4 columns, 2 rows
    atlasFrame = 0,
    pixelate = true,
    size = { 0, 32, 0, 48 },
}, ui.content)
sprite.atlasFrame = 1
```

Changing `atlasFrame` in your own code is the simplest animation: advance it by time in `update`. For many clips, use a manifest.

## An animation manifest

An XML file describes the sheet and its named clips. The pixels stay in the PNG.

```xml
<flipbook version="1" image="hero-sheet.png" columns="4" rows="2" pixelate="true" initial="Idle">
    <animation name="Idle" fps="4" loop="true">
        <frame index="0" />
        <frame index="1" />
    </animation>
    <animation name="Run" fps="10" loop="true">
        <frame index="2" />
        <frame index="3" />
        <frame index="4" />
        <frame index="3" />
    </animation>
</flipbook>
```

```lua
-- fragment
local Xml = require('source.engine.animation.clips.formats.flipbookXml')

local sprite = ui:create('ImageRect', {
    imageMode = 'XML',
    xml = 'scene://animations/hero.xml',
    size = { 1, 0, 1, 0 },
}, collider)
local playback = Xml.playback(scene.resources, sprite)
playback:play('Run')

-- every frame, with the delta of the 2D world:
playback:update(dt2D)
```

The manifest sets the image, the grid and the filter by itself. Choose the clip from your code (`Idle` when standing, `Run` when walking): the state logic stays in Lua, the frames and the speeds stay in XML. Indices start at 0; `loop="false"` holds the last frame. The reader rejects unknown tags and attributes, so a typo is an error, not a silent no-op, and it checks frame numbers against the real image.

!!! note
    The sprite sheet of the XML mode can be replaced: set `image` on the node to another PNG with the same layout (a red and a blue variant of one hero) and the clips keep playing.

**Next:** [Tile maps](03-tile-maps.md).
