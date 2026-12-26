# Environment and sky

The `Environment` node: sky, fog, exposure and everything about the final picture.

**You will learn**

- the Environment of a world,
- the sky and fog,
- tone mapping and exposure.

## One Environment per world

Every world owns exactly one `Environment` and you reach it as `world.environment`. It holds tables for `ambient`, `sky`, `fog`, `shadows`, `lightSettings`, `particles`, `debug`, `render` and the post-processing effects ([Post-processing](../effects/03-post-processing.md)).

```lua
-- example
local e = world.environment
e.ambient = { 70, 78, 92 }       -- 0 to 255
e.exposure = 1.1                 -- brightness before tone mapping
e.toneMapping = true
e.fog.enabled = true
e.fog.color = { 160, 185, 210 }
e.fog.density = 0.008
e.sky.yaw = 30                   -- turn the sky around world Y, degrees
```

## Sky

The sky is drawn behind everything at infinite distance, so moving the camera never moves it.

| Property | Meaning |
| --- | --- |
| `enabled` | draw the sky (off leaves the clear colour) |
| `texture` | an image path or a registered name |
| `layout` | `Cross` (a horizontal-cross cube map, 4:3) or `Panorama` |
| `yaw` | rotation around world Y in degrees |
| `color`, `brightness` | a tint and a multiplier |
| `pixelate` | nearest sampling for this sky |

A sky you compute instead of paint is a `sky` [shader](../shaders/06-examples.md#gradient-sky).

## Fog

Plain fog is a distance fade applied after lighting:

| Property | Meaning |
| --- | --- |
| `enabled`, `color` | switch and colour |
| `mode` | `Exponential` (uses `density`) or `Linear` (ends at `endDistance`) |
| `density` | per world unit: 0.02 is a light haze, 0.2 is thick |
| `offset` | distance from the camera where it starts |
| `maxOpacity` | the most a pixel can be covered |

Set `fog.volumetric = true` for ray-marched fog with light shafts; its settings and cost are in [Post-processing](../effects/03-post-processing.md).

## Tone mapping and exposure

The scene is lit in a wide range of brightness and then compressed to what a screen can show. `toneMapping` switches the compression and `exposure` scales the image before it: one number brightens or darkens a whole scene without touching a light. A mesh with `lightInfluence = 0` skips it.

## Debug drawing

`environment.debug` holds `bones`, `wireframe`, `gizmos` and the `physics` group (shapes, boxes, contacts, joints). Each world keeps its own, and all of them start off: nothing debug is drawn in a game unless you turn it on (`environment.debug.gizmos.enabled = true` draws lights as yellow wireframes). F4 opens the same switches while the game runs.

**Next:** [Shaders](08-shaders.md).
