# Screen, depth and other engine textures

Uniforms the engine fills itself: the picture drawn so far, its depth, its motion, and more.

**You will learn**

- how to read what is behind a surface or under an effect,
- how to turn depth into a distance,
- what a `Shader2D` sees of the 3D render.

## Declaring one

An engine texture is a `sampler2D` uniform with a hint. The name is yours; the hint says what the
engine puts in it. Read it at `SCREEN_UV`.

```glsl
uniform sampler2D screen : hint_screen_texture;
uniform sampler2D depth : hint_depth_texture;
```

Never set these from Lua: the engine sends them every frame, and a scene without a shader that asks
for one pays nothing for it.

| Hint | spatial | canvas_item | Holds |
| --- | --- | --- | --- |
| `hint_screen_texture` | yes | yes | The colour drawn so far. |
| `hint_depth_texture` | yes | yes | The depth of the opaque 3D render (0..1; 1 = nothing). |
| `hint_velocity_texture` | yes | yes | Per-pixel motion of the 3D render. |
| `hint_history_texture` | — | yes | This effect's own result from the previous frame. |
| `hint_layer_texture` | — | yes | A render of only the layer groups named in `viewLayers`. |
| `hint_layer_depth_texture` | — | yes | The depth of that render. |

## In a spatial shader

`hint_screen_texture` holds the opaque scene behind the surface: everything drawn before the
transparent pass. A material that reads the screen, depth or velocity texture is drawn in the
transparent pass itself, so it sees what is behind it, not itself.

```glsl
shader_type spatial;
render_mode unshaded;

uniform sampler2D screen : hint_screen_texture;
uniform float strength = 0.02;

// Glass that bends what is behind it.
void fragment() {
    vec2 offset = NORMAL.xy * strength;
    ALBEDO = texture(screen, SCREEN_UV + offset).rgb;
}
```

## Depth and distance

The depth texture stores a non-linear value. `linear_depth(raw)` turns it into the distance along
the camera axis in world units, for perspective and orthographic cameras alike.

```glsl
shader_type spatial;
render_mode unshaded, blend_mix;

uniform sampler2D depth : hint_depth_texture;
uniform vec3 water : source_color = vec3(0.1, 0.4, 0.6);
uniform float fade = 3.0;

// Water that gets denser with the depth of the ground under it.
void fragment() {
    float ground = linear_depth(texture(depth, SCREEN_UV).r);
    float surface = linear_depth(FRAGCOORD.z);
    ALBEDO = water;
    ALPHA = clamp((ground - surface) / fade, 0.2, 0.95);
}
```

## Velocity

`hint_velocity_texture`: `rg` is the current `SCREEN_UV` minus the `SCREEN_UV` the same surface
point had last frame, so `uv - velocity.rg` is where the pixel came from. `b` is 1 where a moving
mesh wrote the value and 0 where only the camera moved. Vertices a shader displaces, blend shapes,
particles and transparent meshes are not covered. Use it for motion blur and smears.

## In a Shader2D: what is under the effect { #in-a-shader2d-what-is-under-the-effect }

A `Shader2D` sees two pictures:

- `TEXTURE` (and the starting `COLOR`) is the parent's own picture: the parent and everything
  drawn inside it, transparent around them. A colour grade or a pixelation reads it.
- `hint_screen_texture` is the picture under the parent: what was drawn before it, and the 3D
  render when the effect's layer reaches it. Frosted glass reads it: an empty, transparent panel
  with a blur on it blurs what is behind the panel, only inside the panel.

```lua
-- fragment
local glass = ui:create('Frame', {
    position = { 0.6, 0, 0.1, 0 },
    size = { 0.35, 0, 0.8, 0 },
    backgroundTransparency = 1,
}, ui.content)
ui:create('UICorner', { radius = { 0, 16 } }, glass)
ui:create('Shader2D', { shaderPath = 'scene://shaders/frost.glsl' }, glass)
```

What is in the pictures depends on the effect's **shader layer**
([Layers, tags and order](05-layers-and-tags.md)). If the layer reaches the 3D render (it
interacts with `Default3D`, or with the layer of an enabled `Shader3D`), the 3D render is part of
the picture under the parent, and, for an effect on the `World2D`, of its own picture: a
full-screen colour grade, a CRT filter, a screen shake. Otherwise the effect sees the interface
only, and its result never covers more than the interface did there, so the 3D render around and
behind the interface stays as it is.

A new `Shader2D` is on `Default2D`, which does not interact with `Default3D` at start, so it works
on the interface. To process the whole screen, put the effect on the `World2D` and on a layer that
reaches 3D:

```lua
-- fragment
world.shaderLayers:add('Screen', 10)       -- new layers interact with every layer
ui:create('Shader2D', {
    shaderPath = 'scene://shaders/crt.glsl',
    shaderLayer = 'Screen',
}, ui)
```

or let the default layers interact: `world.shaderLayers:setInteracts('Default2D', 'Default3D', true)`.

An effect on the `World2D` processes the interface too: the interface is the `World2D`'s own
picture, and a layer only decides whether the 3D render joins it, not which pixels of the parent
count. For a pass over the 3D view alone (pixelation, motion blur) that leaves the HUD sharp, give
the effect an empty full-screen frame under every widget and read the picture under it:

```lua
-- fragment
local layer = ui:create('Frame', {
    size = { 1, 0, 1, 0 },
    backgroundTransparency = 1,
    interactable = false,
    zIndex = -10,                          -- below every widget
}, ui.content)
ui:create('Shader2D', { shaderPath = 'scene://shaders/retro.glsl', shaderLayer = 'Screen' }, layer)
-- retro.glsl samples `uniform sampler2D screen : hint_screen_texture;`, which is the 3D render.
```

`hint_depth_texture` and `hint_velocity_texture` in a `Shader2D` follow the same rule: when the
layer does not reach 3D they read as "infinitely far" and "no motion". The picture under the
parent is made only for shaders that declare `hint_screen_texture`.

## History

```glsl
shader_type canvas_item;

uniform sampler2D previous : hint_history_texture;
uniform float keep : hint_range(0.0, 0.99) = 0.85;

// Trails: blend this frame with what the effect produced last frame.
void fragment() {
    vec4 last = texture(previous, SCREEN_UV);
    COLOR = max(COLOR, last * keep);
}
```

The first frame sees the unprocessed picture. Read it at `SCREEN_UV`, like the screen.

## Layer renders

A `Shader2D` with `viewLayers = 'Enemies, Pickups'` gets in `hint_layer_texture` a render of only
those layer groups (alpha 1 where one of their objects was drawn), and their depth in
`hint_layer_depth_texture`. It is how you draw outlines or x-ray silhouettes of some objects only.
The pass uses the main camera at half resolution, draws no sky, transparent objects or post effects,
and two effects with the same groups share one pass.

```glsl
shader_type canvas_item;

uniform sampler2D enemies : hint_layer_texture;
uniform vec3 outline : source_color = vec3(1.0, 0.2, 0.1);

// An outline around every object of the named layer groups.
void fragment() {
    vec2 d = 2.0 * SCREEN_PIXEL_SIZE;
    float here = texture(enemies, SCREEN_UV).a;
    float around = max(
        max(texture(enemies, SCREEN_UV + vec2(d.x, 0.0)).a, texture(enemies, SCREEN_UV - vec2(d.x, 0.0)).a),
        max(texture(enemies, SCREEN_UV + vec2(0.0, d.y)).a, texture(enemies, SCREEN_UV - vec2(0.0, d.y)).a)
    );
    COLOR.rgb = mix(COLOR.rgb, outline, clamp(around - here, 0.0, 1.0));
}
```

**Next:** [Layers, tags and order](05-layers-and-tags.md).
