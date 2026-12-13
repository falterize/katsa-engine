# UI modifiers

The shared screen, BillboardUI and SurfaceUI renderer supports UICorner, UIStroke
and Ramp. All use normal node lifetime and the owning UI hierarchy.

```lua
local label = ui:create('Label', 
    { position = { 0, 20, 0, 20 }, size = { 0, 200, 0, 80 }, text = 'Gradient', backgroundColor = {
        1,
        1,
        1,
    } },
    ui.content
)
ui:create('UICorner', { radius = { 0.1, 4 } }, label)
local stroke = ui:create(
    'UIStroke',
    { target = 'Border', thickness = { 0.01, 2 }, color = { 1, 1, 1 } },
    label
)
ui:create(
    'Ramp',
    {
        offset = { 0.1, 4, 0, 0 },
        colorStops = {
            { time = 0, color = { 1, 0.2, 0.3 }, transparency = 0 },
            { time = 1, color = { 0.2, 0.8, 1 }, transparency = 0.7 },
        },
    },
    stroke
)
```

Thickness and Radius are Vector2 Scale/Offset against the smaller visual parent
side. Radius clamps to half that side. Border thickness clamps to 64 pixels;
Text to 8, with bounded glyph draws. Ramp Offset is UDim2 against the content
area plus logical pixels. Alpha multiplies source/parent/group opacity and never
rewrites parent transparency. A parent gradient leaves its separate strokes alone;
a gradient under a UIStroke colors only that stroke, using the parent's rectangle.
Background/Text targets on strokes select the same stroke tint. Other modifier
nesting remains invalid. Custom visual material and gradient on the same element
are mutually exclusive; rounded ancestor/scissor clipping remains supported.

## Properties

| Node | Property | Default | Meaning |
| --- | --- | --- | --- |
| UICorner | `radius` | `{0, 12}` | `{scale, offset}`: a share of the shorter side plus pixels, clamped to half of it |
| UIStroke | `target` | `Border` | `Border` strokes the outline, `Text` strokes the letters |
| UIStroke | `color`, `transparency` | black, 0 | Stroke colour; 0 is opaque, 1 invisible |
| UIStroke | `thickness` | `{0, 2}` | `{scale, offset}` against the shorter side; clamped to 64 px (Border) or 8 px (Text) |
| Ramp (gradient) | `colorStops` | — | 2 to 16 stops `{ time, color, transparency }` with increasing times in 0..1 |
| Ramp (gradient) | `target` | `Background` | `Background` or `Text` (the parent's own colour channel) |
| Ramp (gradient) | `offset`, `rotation` | `{0,0,0,0}`, 0 | Shift as a UDim2 over the content area, angle in degrees |
| Ramp (gradient) | `transparency` | 0 | Extra transparency, multiplied with the parent's |

See [Ramp and Tween](../animation/rampTween.md) for the other uses of Ramp.

## Properties

| Node | Property | Default | Meaning |
| --- | --- | --- | --- |
| UICorner | `radius` | `{0, 12}` | `{scale, offset}`: a share of the shorter side plus pixels, clamped to half of it |
| UIStroke | `target` | `Border` | `Border` strokes the outline, `Text` strokes the letters |
| UIStroke | `color`, `transparency` | black, 0 | Stroke colour; 0 is opaque, 1 invisible |
| UIStroke | `thickness` | `{0, 2}` | `{scale, offset}` against the shorter side; clamped to 64 px (Border) or 8 px (Text) |
| Ramp (gradient) | `colorStops` | — | 2 to 16 stops `{ time, color, transparency }` with increasing times in 0..1 |
| Ramp (gradient) | `target` | `Background` | `Background` or `Text` (the parent's own colour channel) |
| Ramp (gradient) | `offset`, `rotation` | `{0,0,0,0}`, 0 | Shift as a UDim2 over the content area, angle in degrees |
| Ramp (gradient) | `transparency` | 0 | Extra transparency, multiplied with the parent's |

See [Ramp and Tween](../animation/rampTween.md) for the other uses of Ramp.

See [UI layout](uiLayout.md) for units and [Workspace](../editor/workspace.md) for inspector editing.

<!-- book:nav -->
---
**Katsa book** · chapter 3, User interface · page 10 of 11

[← Independent worlds and ViewportFrame](viewportFrame.md) · [Contents](../../book/README.md) · [UIStyler plugin →](uiStyler.md)
<!-- /book:nav -->
