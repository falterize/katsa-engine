# Materials

How a surface looks: colour, texture maps, metal, roughness and glow.

**You will learn**

- `SurfaceAppearance3D` and its maps,
- layering several appearances,
- the limits of the renderer.

## One appearance

A `Mesh3D` takes its material from `SurfaceAppearance3D` children. Without one it uses its own `color` (and the image of a model). An appearance replaces and extends it:

```lua
-- example
local crate = world:create('Mesh3D', { name = 'Crate', shape = 'Box', size = { 2, 2, 2 } })
world:create('SurfaceAppearance3D', {
    color = { 0.9, 0.8, 0.6 },
    roughness = 0.45,
    metalness = 0.1,
    emissionColor = { 1, 0.4, 0.1 },
    emissionStrength = 0.5,
}, crate)
```

Maps are image paths (`scene://textures/crate-normal.png`); an empty path leaves a map out and the number alone applies:

| Property | Meaning |
| --- | --- |
| `colorMap`, `color` | base colour image; `color` multiplies it |
| `normalMap`, `normalScale` | tangent-space normal map (green up); strength 0 or more |
| `roughnessMap`, `roughness` | the red channel times a factor 0 to 1 |
| `metalnessMap`, `metalness` | the red channel times a factor 0 to 1 |
| `occlusionMap`, `occlusionStrength` | ambient occlusion in the red channel, 0 to 1 |
| `emissionMap`, `emissionColor`, `emissionStrength` | light the surface gives off, added before tone mapping |
| `alphaMode`, `alphaCutoff` | `Inherit`, `Opaque`, `Mask` or `Blend`; the threshold of `Mask` |
| `imageMode`, `fitMode`, `pixelate` | how the image is placed (`Texture`, `Tiles`, `Atlas`, `XML`) and crisp pixels |

The mesh needs UVs and normals. Tangent frames are computed per pixel, so normal maps work on skinned meshes too.

## Several layers

Put more appearances under one mesh and they blend: the weight of each is `1 - transparency`, the active weights are normalised, and `enabled = false` takes one out. Use it for a wall with a dirt layer that fades in, or a character whose wet look grows.

```lua
-- example
local wall = world:create('Mesh3D', { name = 'Wall', shape = 'Box', size = { 4, 3, 0.4 } })
world:create('SurfaceAppearance3D', { name = 'Paint', color = { 0.8, 0.8, 0.9 } }, wall)
local dirt = world:create('SurfaceAppearance3D', { name = 'Dirt', color = { 0.3, 0.25, 0.2 }, transparency = 0.6 }, wall)
dirt.transparency = 0.2    -- more dirt
```

The blend is composed on the GPU once and again only when an input changes, so a stable material costs nothing per frame. An appearance with `transparency = 1` or `enabled = false` loads no images.

## Limits

This is a diffuse-plus-specular renderer, not a complete glTF PBR one: roughness and metalness shape the highlight of direct lights, and there is no image-based lighting, parallax or displacement. Imported glTF maps beyond the base colour are not applied for you: assign them on a `SurfaceAppearance3D`. For something the material cannot do, write a [shader](../shaders/01-overview.md).

!!! tip
    Opacity belongs to the mesh (`transparency`), the look to the appearance. A faded mesh still blends its appearances.

**Next:** [Lights](05-lights.md).
