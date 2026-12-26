# Shaders overview

What a shader is in Katsa, the four kinds, and your first two shaders.

**You will learn**

- which node runs which kind of shader,
- how a shader file becomes part of the engine's program,
- what happens when several shaders meet, and when a shader is broken.

## What a shader is here

A shader is a small GPU program in a text file (`.glsl`). Katsa does not ask you to write the
whole program: the engine already draws meshes with lighting, shadows, skinning, fog and tone
mapping. Your file adds a few functions that run at fixed points of that program, and the
engine splices them in. A five-line shader changes how something looks, and everything else
keeps working.

The language is GLSL with a Godot-style structure: a `shader_type` line, `render_mode`s,
`uniform`s and entry functions such as `fragment()`. If you know Godot shaders, most of it is
familiar; [Coming from other engines](07-from-other-engines.md) lists every difference.

## The four kinds

| `shader_type` | Node that runs it | What it does |
| --- | --- | --- |
| `spatial` | `Shader3D` | Changes 3D surfaces: meshes, models, particles, beams, trails. |
| `sky` | `Shader3D` in the world | Computes the world background instead of the sky image. |
| `fog` | `Shader3D` in the world | Shapes the volumetric fog: density, colour, glow. |
| `canvas_item` | `Shader2D` | Processes the picture in a rectangle of the interface, or the whole screen. |

A `Shader3D` decides by the first line of its file whether it is `spatial`, `sky` or `fog`. A
`Shader2D` only runs `canvas_item` files.

## A first 3D shader

Save this as `scenes/<scene>/shaders/tint.glsl`:

```glsl
shader_type spatial;

uniform vec3 tint : source_color = vec3(1.0, 0.4, 0.2);
uniform float amount : hint_range(0.0, 1.0) = 0.5;

void fragment() {
    ALBEDO = mix(ALBEDO, tint, amount);
}
```

Attach it to a mesh from a script:

```lua
-- fragment
world:create('Shader3D', {
    shaderPath = 'scene://shaders/tint.glsl',
    uniforms = { amount = 0.8 },
}, mesh)
```

`ALBEDO` arrives holding the surface colour the engine computed (texture × `color` × vertex
colour); the shader mixes it toward `tint`. Lighting and shadows are applied afterwards, so the
tinted mesh is still lit. The `uniforms` table overrides the defaults written in the file; a
uniform you do not set keeps its default.

## A first interface shader

```glsl
shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    float grey = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
    COLOR.rgb = mix(COLOR.rgb, vec3(grey), strength);
}
```

```lua
-- fragment
ui:create('Shader2D', {
    shaderPath = 'scene://shaders/grey.glsl',
    position = { 0, 0, 0, 0 },
    size = { 1, 0, 1, 0 },
}, ui.content)
```

A `Shader2D` is an interface node: its position and size give the rectangle it processes. In
`fragment()`, `COLOR` arrives holding the pixel that is already drawn there, and what you leave in
`COLOR` replaces it. Here the whole screen turns grey: the interface, and also the 3D render if
the effect's shader layer reaches it (see [Layers, tags and order](05-layers-and-tags.md)).

## Where a shader acts

- A `Shader3D` acts on its parent and everything below it. Parent it to a mesh for that mesh, to
  a model for all its parts, to the world for every 3D object.
- A tagged `Shader3D` (`#shader-<group>`) acts on the nodes that carry the same tag, wherever they
  are.
- A `sky` or `fog` shader acts on the whole world; the first enabled one is used.
- A `Shader2D` acts on its own rectangle, or, when tagged, on the rectangles of the interface nodes
  that carry its tag.

## When shaders meet

Several `Shader3D` nodes on the same object are combined into one program. They run one after
another, ordered by shader layer priority, then by `zIndex`: the second `fragment()` sees the
`ALBEDO` the first one left. Names in different files never clash, because the engine renames
each file's uniforms and functions.

Several `Shader2D` effects over the same pixels run one after another as the interface is drawn:
each one processes the picture with the effects below it already applied.

Two shaders whose layers do not interact never combine: the higher layer wins on that object.
[Layers, tags and order](05-layers-and-tags.md) explains the matrix.

## Animated shaders

The renderer redraws only what changed. A shader that reads `TIME` changes every frame, so tell
the node: `animated = true` on a `Shader3D`. Leave it off for a static effect, which costs almost
nothing per frame. A `Shader2D`, a `sky` and a `fog` shader are drawn every frame and need no flag.

A vertex shader that moves vertices can push a mesh outside the box the engine uses for culling
and shadows. `boundsMode = 'Padding'` with `shadowBoundsPadding = <units>` tells the engine how
far the vertices can move; the default `'Conservative'` assumes it does not know and keeps the
object drawn.

## When a shader is broken

A shader that does not parse or compile never stops the game. The engine writes the error once to
the error journal (system `Shaders`), with the file and the line, for example:

```
scenes/demo/shaders/tint.glsl:6(14): error: `tnit' undeclared
```

and draws the object, the background or the interface without that shader. A `uniforms` key that
the file does not declare is reported the same way. The journal is in the console, the log file
and the editor's Diagnostics panel.

Save the fixed file and the scene restarts with it ([hot reload](../plugins-and-tools/08-hot-reload.md)).

## The pages of this section

1. **Overview** (this page).
2. [The shader language](02-language.md): file structure, uniforms, hints, render modes,
   varyings, includes.
3. [Built-in variables](03-built-ins.md): every name each kind of shader can read and write.
4. [Screen, depth and other engine textures](04-engine-textures.md): reading what is already drawn.
5. [Layers, tags and order](05-layers-and-tags.md): which shader acts where.
6. [Examples](06-examples.md): small complete shaders to copy.
7. [Coming from other engines](07-from-other-engines.md): Godot, Unity and Shadertoy names.

!!! tip
    Open the `shaderLab` scene of the examples project: tint, wave, pixel UV, vertex snap, toon
    light, CRT and mosaic, each in a few lines.

**Next:** [The shader language](02-language.md).
