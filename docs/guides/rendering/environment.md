# Sky, fog and tone mapping

The `Environment` node of a world ([Lighting, shadows and the environment](lighting.md)) also owns the
backdrop and the final look of a 3D world. Reach each part as a table on `world.environment`.

```lua
-- example
local e = world.environment
e.ambient = { 70, 78, 92 }                 -- light that reaches everything, 0..255
e.exposure = 1.1                           -- brightness before tone mapping
e.fog.enabled = true
e.fog.color = { 160, 185, 210 }
e.fog.density = 0.008
e.sky.yaw = 30                             -- turn the sky around world Y, in degrees
```

## Ambient light, tone mapping and exposure

`ambient` is the colour of the light that reaches every surface regardless of any source; it is the
floor below which shadows do not darken a lit scene. `toneMapping` compresses the lit result into
the displayable range and `exposure` scales the image before that, so one number brightens or darkens
a whole scene without touching individual lights. A 2D world has its own Environment with the
`adjustments` of [Post-processing](postProcessing.md).

## Sky

The sky is drawn behind everything, always at infinite distance, so camera movement never moves it
(a camera's `fov` still shapes it, see [Camera3D projection](camera3D.md)). `environment.sky` has:

| Property | Meaning |
| --- | --- |
| `enabled` | Draws the sky; off leaves the clear colour. |
| `texture` | Project-relative image path or a registered image name. |
| `layout` | `'Cross'` (a horizontal-cross cube map, the image must be 4:3) or `'Panorama'`. |
| `yaw` | Rotation around the world Y axis in degrees. |
| `color`, `brightness` | A tint and a multiplier. |
| `pixelate` | Nearest sampling for this sky only; false smooths. |

For a sky that is computed rather than painted, write a `sky` [shader](shaders.md#sky).

## Fog

`environment.fog` is plain distance fog by default:

| Property | Meaning |
| --- | --- |
| `enabled`, `color` | Switch and colour. |
| `mode` | `'Exponential'` (uses `density`) or `'Linear'` (ends at `endDistance`). |
| `density` | Thickness per world unit: 0.02 is a light haze, 0.2 is thick. |
| `offset` | Distance from the camera where the fog starts. |
| `maxOpacity` | The most a pixel can be covered by the fog colour. |

Set `fog.volumetric = true` to replace it by ray-marched fog with light shafts, glowing lights, height
falloff and per-light clearing; its settings and cost are in [Post-processing](postProcessing.md). Fog
is applied after lighting, so it hides distant detail without changing any light.

<!-- book:nav -->
---
**Katsa book** · chapter 4, Rendering · page 4 of 10

[← Lighting, shadows and the environment](lighting.md) · [Contents](../../book/README.md) · [Shaders →](shaders.md)
<!-- /book:nav -->
