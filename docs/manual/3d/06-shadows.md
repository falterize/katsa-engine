# Shadows

Switching shadows on, tuning them and keeping them cheap.

**You will learn**

- which nodes cast and receive shadows,
- the shadow settings,
- why shadows can cost a lot.

## Switch on

```lua
-- example
world.environment.shadows.enabled = true
local sun = world:create('DirectionalLight3D', { rotation = { 65, 45, 0 }, castShadow = true })
local box = world:create('Mesh3D', { shape = 'Box', size = { 2, 2, 2 }, position = { 0, 1, 0 }, castShadow = true })
local floor = world:create('Mesh3D', { shape = 'Box', size = { 30, 1, 30 }, position = { 0, -0.5, 0 }, receiveShadow = true })
```

Three things must agree: shadows are enabled on the `Environment`, the light has `castShadow`, and the mesh has `castShadow` (to throw) or `receiveShadow` (to be darkened). A mesh that is unlit (`lightInfluence = 0`) shows no shadows. The `shadowGroup` of a light and a mesh decide which pairs meet: a first person weapon can keep its own group.

## How they are made

All lights draw into one shadow **atlas**:

- a directional light uses three nested cascades (near `distance / 8`, middle `distance / 3`, far the full `distance`), so close things are sharp and far things are cheaper;
- a point light uses up to six faces, a spot light one;
- maps are cached: nothing is redrawn while the light, the camera-snapped cascades and the casters stand still.

| Setting in `world.environment.shadows` | Meaning |
| --- | --- |
| `resolution` | texels of the atlas; the largest cost in memory |
| `distance`, `fadeDistance` | how far shadows reach and where they fade out |
| `bias`, `normalBias` | fight "acne" (stripes on lit surfaces) and "peter panning" (floating shadows) |
| `strength` | 0 to 1, how dark |
| `filterSamples` | softness of the edge |
| `updateHz`, `maxUpdateFaces` | how often the cache checks changes and how many faces are redrawn per frame |

## Cost

A moving caster invalidates every map it touches, so a game with many moving cars or characters redraws the atlas each frame. Ways to keep it cheap: lower `resolution` (1024 is plenty for a small scene), shorten `distance`, let only the important lights cast, set `castShadow = false` on small props, and use `shadowLevel` on an `LODGroup` so only the near levels cast. `environment:applyQualityProfile('Low')` does several of these at once without removing the feature ([Render quality](15-render-quality.md)).

!!! tip
    If a shadow looks wrong, do not guess. Press F4 and enable the **Shadow view** (green is lit, red is shadowed, blue is not evaluated) and the **Normal view**. Most "shadow bugs" are a missing `castShadow` or a bias that does not fit the scene's scale.

**Next:** [Environment and sky](07-environment-and-sky.md).
