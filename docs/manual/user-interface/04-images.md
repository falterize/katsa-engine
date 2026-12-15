# Images

An `ImageRect` shows a picture: a whole image, a repeating pattern, one cell of an atlas, or a sprite from an XML manifest.

**You will learn**

- the five image modes,
- fitting, filtering and tint,
- what a missing image looks like.

## ImageRect

```lua
-- example
local icon = ui:create('ImageRect', {
    image = 'scene://textures/coin.png',
    size = { 0, 64, 0, 64 },
    fitMode = 'Fit',
    imageColor = { 1, 1, 1 },
    imageTransparency = 0,
}, ui.content)
```

`image` is a path (`scene://`, `shared://` or plain). `imageColor` multiplies the picture and `imageTransparency` fades it, apart from the background of the node. `fitMode` says how the picture meets the rectangle: `Fit` keeps the proportions and shows the whole picture, `Crop` keeps the proportions and cuts the edges, `Stretch` (the default) fills the rectangle.

`pixelate = true` samples with the nearest pixel (crisp pixel art); `false` (the default) smooths. A node never changes the filtering of an image that others share.

## Modes

`imageMode` chooses how `image` is read:

| Mode | Settings | Use |
| --- | --- | --- |
| `Decal` | `fitMode` | one picture |
| `Texture` | `textureSize`, `textureOffset` (pixels) | a pattern repeated at a fixed size |
| `Tiles` | `tileSize` (UDim2), `tileOffset` | a pattern whose repeat scales with the node |
| `Atlas` | `atlasGrid` `{ columns, rows }`, `atlasFrame` (from 0) | one cell of a sprite sheet |
| `XML` | `xml` | a sprite sheet described by a manifest, with named clips |

```lua
-- example
local sprite = ui:create('ImageRect', {
    image = 'scene://textures/coin.png',
    imageMode = 'Atlas',
    atlasGrid = { 4, 2 },
    atlasFrame = 5,
    size = { 0, 64, 0, 64 },
    pixelate = true,
}, ui.content)
sprite.atlasFrame = 6     -- the next cell
```

An atlas does not play by itself: scene code or a tween changes `atlasFrame`. [Sprites and atlases](../2d/02-sprites-and-atlases.md) shows how a manifest and a playback do that for you.

## Missing images

An empty `image`, a wrong path or a file that cannot be decoded draws a black and purple **checker**, never an error. You see the mistake in the game, and the reason is in the log. A button with only text keeps its normal look.

!!! tip
    Put images of one scene in the scene's `assets/` and read them as `scene://...`. Only what several scenes use goes to the shared assets.

**Next:** [Buttons and pointer events](05-buttons-and-pointer-events.md).
