# Shaders

Writing your own GPU programs in a Godot-style language.

**You will learn**

- the shape of a shader file,
- `Shader3D` and its scope,
- uniforms, tags and the other shader types.

## A first shader

A shader file declares a `shader_type`, optional `render_mode`s, `uniform`s and entry functions. It is GLSL; the engine wraps it in its own program, so a few lines change the look while skinning, instancing, shadows, fog and tone mapping keep working.

```glsl
shader_type spatial;

uniform float amplitude : hint_range(0.0, 1.0) = 0.1;
uniform vec3 glow : source_color = vec3(1.0, 0.35, 0.08);

void vertex() {
    VERTEX.y += sin(TIME * 2.0 + VERTEX.x * 4.0) * amplitude;
}

void fragment() {
    ALBEDO = mix(ALBEDO, glow, 0.25 + 0.2 * sin(TIME * 2.0));
}
```

```lua
-- fragment
world:create('Shader3D', {
    shaderPath = 'scene://shaders/wave.glsl',
    animated = true,
    uniforms = { amplitude = 0.08 },
}, mesh)
```

A `Shader3D` is a Folder with a material modifier. Parent it to a mesh (it affects that subtree) or to the world (every 3D object). It exists only in 3D: for the interface use `Shader2D`. `animated = true` redraws every frame, as `TIME` changes; leave it off for a static effect. A static shader costs almost nothing per frame, an animated one makes the renderer refresh every mesh every frame, so use it only when the effect needs `TIME`.

## Entry functions

```
vertex()  ->  rasterise  ->  fragment()  ->  per light: light()  ->  fog / tone mapping
```

| Function | Runs | Main built-ins |
| --- | --- | --- |
| `vertex()` | per vertex, after skinning | `VERTEX`, `NORMAL`, `UV`, `COLOR`, `MODEL_MATRIX`, `VIEW_MATRIX`, `TIME`, `POSITION` (clip position) |
| `fragment()` | per pixel, before lighting | `ALBEDO`, `ALPHA`, `NORMAL`, `ROUGHNESS`, `METALLIC`, `EMISSION`, `AO`, `UV`, `SCREEN_UV`, `WORLD_POSITION`, `VIEW`, `TIME`, `TEXTURE` |
| `light()` | per light, replacing the default shading | `NORMAL`, `VIEW`, `LIGHT`, `ATTENUATION` and the output |

Writing `ALPHA` or calling `discard` keeps the alpha test on. The complete list of built-ins, the render modes and the notes about screen, depth and velocity textures are in `docs/manual/3d/08-shaders.md` until the class reference replaces it.

## Uniforms

```glsl
uniform float strength : hint_range(0.0, 2.0) = 1.0;
```

Defaults are literals, so a shader works without Lua. Hints are for the inspector: `hint_range`, `source_color`, `hint_enum`. `hint_screen_texture`, `hint_depth_texture` and `hint_velocity_texture` read the picture drawn so far. Set values from Lua with `uniforms = { name = value }` (the node reads them again when the table changes).

## Tags and layers

Tag a `Shader3D` with `#shader-<group>` and it works only on nodes with the same tag and their children, wherever they are. `#noshader-<group>` on a node switches that group off for its subtree. `shaderLayer` and `Environment.systemLayers` decide which parts of the pipeline (lighting, shadows, fog, tone mapping) a shader may replace.

## Other shader types

| `shader_type` | Node | Use |
| --- | --- | --- |
| `spatial` | `Shader3D` | meshes, decals, particles, beams, trails |
| `canvas_item` | `Shader2D` | interface pixels and a full-screen pass |
| `sky` | `Shader3D` in the world | a computed sky instead of the image |
| `fog` | `Shader3D` in the world | custom volumetric fog |

Errors in a shader never crash the game: the node reports the message and the object is drawn without it.

!!! tip
    Open the `shaderLab` scene of the examples: tint, wave, pixel UV, vertex snap, toon light, CRT and mosaic, each in a few lines.

**Next:** [LOD and instancing](09-lod-and-instancing.md).
