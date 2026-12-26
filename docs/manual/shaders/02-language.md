# The shader language

Everything a shader file may contain, in the order it usually appears.

**You will learn**

- the structure of a file and what each part does,
- uniforms: types, defaults, hints and values from Lua,
- render modes, varyings, helper functions and includes.

## Structure of a file

```glsl
shader_type spatial;                 // 1. the kind of shader (required, first)
render_mode unshaded, cull_disabled; // 2. switches for the engine program (optional)

#include "./noise.glsl"              // 3. shared code from another file (optional)

uniform float speed : hint_range(0.0, 4.0) = 1.0; // 4. values set from Lua or the editor
varying vec3 localPosition;          // 5. values passed from vertex() to fragment()
const float PI = 3.14159265;         // 6. constants, helper functions, structs

float wave(float x) {                // helper function
    return sin(x * PI);
}

void vertex() {                      // 7. entry functions
    localPosition = VERTEX;
}

void fragment() {
    ALBEDO *= 0.5 + 0.5 * wave(localPosition.y + TIME * speed);
}
```

Everything outside the entry functions is ordinary GLSL. The engine reads only the top level of
the file: it finds the `shader_type`, the `render_mode`s, the uniforms and the entry functions, and
passes the rest through unchanged.

## shader_type

The first statement, one of `spatial`, `sky`, `fog`, `canvas_item`. It decides which entry
functions exist and which built-in variables they see ([Built-in variables](03-built-ins.md)).

| `shader_type` | Entry functions |
| --- | --- |
| `spatial` | `vertex()`, `fragment()`, `light()` |
| `sky` | `fragment()` |
| `fog` | `fragment()` |
| `canvas_item` | `vertex()`, `fragment()` |

Every entry function is optional. Each one may appear once.

## render_mode

A comma separated list of switches. An unknown name, or one the shader type does not accept, is
an error.

| Mode | Types | Effect |
| --- | --- | --- |
| `unshaded` | spatial | No lighting: the surface shows `ALBEDO` (plus `EMISSION`) as is. |
| `cull_back` | spatial | Hide faces turned away from the camera. |
| `cull_front` | spatial | Hide faces turned toward the camera. |
| `cull_disabled` | spatial | Draw both sides. |
| `blend_mix` | spatial, canvas_item | Ordinary transparency by `ALPHA` (the default for transparent surfaces). |
| `blend_add` | spatial, canvas_item | Add the result to what is behind: glows, lasers, sparks. |
| `blend_mul` | spatial, canvas_item | Multiply what is behind: tinted glass, darkening. |
| `depth_draw_never` | spatial | Do not write depth: later transparent surfaces are not hidden by this one. |
| `shadows_disabled` | spatial | The surface casts no shadow. |

Without a `cull_*` mode the mesh keeps its own setting.

## Uniforms

A uniform is a value the shader reads and Lua (or the editor) sets.

```glsl
uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(1.0, 0.5, 0.2);
uniform int mode : hint_enum("Off", "Soft", "Hard") = 1;
uniform bool inverted = false;
uniform sampler2D mask : filter_nearest;
```

**Types.** `float`, `int`, `uint`, `bool`, `vec2`–`vec4`, `ivec2`–`ivec4`, `bvec2`–`bvec4`
and the sampler `sampler2D` (the parser also accepts `sampler3D`, `samplerCube` and
`sampler2DArray`, which take a texture object of that kind from Lua).

**Defaults.** `= value` after the declaration. A default is a literal: a number, `true`/`false`
or a constructor of numbers such as `vec3(0.2, 0.4, 0.6)`; `vec3(1.0)` fills every component.
Samplers have no default. A shader with defaults works without any Lua.

**Setting values from Lua.** The node's `uniforms` table, keyed by the name in the file:

```lua
-- fragment
local shader = world:create('Shader3D', {
    shaderPath = 'scene://shaders/glow.glsl',
    uniforms = { strength = 2, tint = { 0.2, 0.8, 1 }, mode = 2 },
}, mesh)

shader.uniforms.strength = 0.5      -- later: picked up on the next frame
```

A number for `float`/`int`, `true`/`false` for `bool`, a table of numbers for vectors,
and for samplers a texture (see below). A key the file does not declare is an error, reported in
the journal.

### Hints

After a colon, separated by commas. Hints tell the editor how to show the value, or ask the engine
to feed the uniform itself.

| Hint | On | Meaning |
| --- | --- | --- |
| `hint_range(min, max)` / `hint_range(min, max, step)` | `float`, `int` | The editor offers that range. |
| `source_color` | `vec3`, `vec4` | A colour: channels 0..1, the editor shows a swatch. |
| `hint_enum("A", "B", ...)` | `int` | The editor offers the names; the value is the index from 0. |
| `filter_nearest` | `sampler2D` | Sample the texture without smoothing (sharp pixels). |
| `filter_linear` | `sampler2D` | Sample with smoothing. |
| `repeat_disable` | `sampler2D` | Clamp coordinates outside 0..1 to the edge. |
| `repeat_enable` | `sampler2D` | Repeat the texture outside 0..1 (the default). |
| `hint_screen_texture` | `sampler2D` | Filled by the engine: the picture drawn so far. |
| `hint_depth_texture` | `sampler2D` | Filled by the engine: the depth of the 3D render. |
| `hint_velocity_texture` | `sampler2D` | Filled by the engine: per-pixel motion of the 3D render. |
| `hint_history_texture` | `sampler2D` (canvas_item) | Filled by the engine: this effect's result last frame. |
| `hint_layer_texture` | `sampler2D` (canvas_item) | Filled by the engine: a render of some layer groups only. |
| `hint_layer_depth_texture` | `sampler2D` (canvas_item) | Filled by the engine: the depth of that render. |

A uniform with one of the engine hints is never set from Lua. The engine textures are described in
[Screen, depth and other engine textures](04-engine-textures.md).

### Textures of your own

A `sampler2D` uniform takes, in `uniforms`:

- a path or a manifest name: `'scene://textures/noise.png'`, `'white'`;
- a node that renders into a texture, such as a `ViewportFrame` (the live picture);
- an image or a canvas object made in Lua.

```glsl
shader_type spatial;

uniform sampler2D noise : filter_linear, repeat_enable;
uniform float scale = 0.25;

void fragment() {
    float n = texture(noise, WORLD_POSITION.xz * scale).r;
    ALBEDO *= 0.6 + 0.4 * n;
}
```

```lua
-- fragment
world:create('Shader3D', {
    shaderPath = 'scene://shaders/noisy.glsl',
    uniforms = { noise = 'scene://textures/noise.png' },
}, ground)
```

Read a texture with `texture(sampler, uv)`. `Texel(sampler, uv)` is the same function under its
older name. The texture of the mesh itself is the built-in `TEXTURE` in `spatial` shaders.

## Varyings

A `varying` is written in `vertex()` and read in `fragment()`, interpolated across the triangle.

```glsl
shader_type spatial;

varying float height;

void vertex() {
    height = VERTEX.y;
}

void fragment() {
    ALBEDO = mix(vec3(0.2, 0.5, 0.2), vec3(0.9), clamp(height, 0.0, 1.0));
}
```

## Constants, helper functions and structs

Any GLSL at the top level is kept: `const` values, functions, `struct`s. Declare a function before
the function that calls it. Helpers may not use the built-in variables directly (those exist only
inside the entry functions): pass what they need as parameters.

## Includes

`#include "path"` on its own line pastes another file in its place.

- `"./x.glsl"` and `"../x.glsl"` are relative to the including file;
- anything else is a project path: `"assets/shaders/noise.glsl"`, `"scene://shaders/x.glsl"`,
  `"shared://shaders/x.glsl"`.

Included files hold helpers, constants and uniforms; they have no `shader_type`. Errors in them are
reported at their own file and line. Includes may nest; a file that includes itself is an error.

## The GLSL dialect

- The code is GLSL 3: use `texture()`; the engine declares the inputs and outputs of each stage.
  Phones may compute `float` at lower precision: write `highp` on a value that needs it
  (positions far from the origin, `TIME` over long sessions). The built-ins that need it are
  already `highp`.
- `discard;` in `fragment()` drops the pixel: holes, dissolves, cut-outs.
- Writing `ALPHA` or using `discard` keeps the alpha test of the surface on.
- Integer and float literals do not mix implicitly: write `1.0`, not `1`, where a `float` is
  expected. The compiler message names the line.
- Names that start with `katsa` are reserved for the engine.

**Next:** [Built-in variables](03-built-ins.md).
