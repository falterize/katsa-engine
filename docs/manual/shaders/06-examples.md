# Examples

Small complete shaders to copy. Each one is a whole file: save it, point a node at it, and change
the numbers. Every example on this page is compiled by the engine's tests.

**You will learn**

- the common surface effects: tint, rim glow, dissolve, waves, toon light,
- the common screen effects: grey, vignette, pixelate, chromatic split,
- a computed sky and a shaped fog.

## Surfaces (spatial, Shader3D) { #surfaces-spatial-shader3d }

### Flash on hit

A white flash you drive from Lua: set `flash` to 1 on a hit and let it fall back to 0.

```glsl
shader_type spatial;

uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    ALBEDO = mix(ALBEDO, vec3(1.0), flash);
    EMISSION += vec3(flash * 0.5);
}
```

```lua
-- fragment
local hit = world:create('Shader3D', { shaderPath = 'scene://shaders/flash.glsl' }, enemy)
-- on a hit:
hit.uniforms.flash = 1
-- every frame:
hit.uniforms.flash = math.max(0, hit.uniforms.flash - dt * 4)
```

### Rim glow

Edges that face away from the camera glow: a force field, a selected unit.

```glsl
shader_type spatial;

uniform vec3 rim : source_color = vec3(0.3, 0.8, 1.0);
uniform float power : hint_range(0.5, 8.0) = 3.0;

void fragment() {
    float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    EMISSION += rim * pow(edge, power);
}
```

### Dissolve

The surface burns away along a noise texture. `discard` drops the pixels below the threshold.

```glsl
shader_type spatial;

uniform sampler2D noise : filter_linear;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 burn : source_color = vec3(1.0, 0.45, 0.1);

void fragment() {
    float n = texture(noise, UV).r;
    if (n < amount) {
        discard;
    }
    float border = 1.0 - smoothstep(0.0, 0.06, n - amount);
    EMISSION += burn * border * 3.0;
}
```

```lua
-- fragment
local dissolve = world:create('Shader3D', {
    shaderPath = 'scene://shaders/dissolve.glsl',
    animated = true,
    uniforms = { noise = 'scene://textures/noise.png' },
}, crate)
dissolve.uniforms.amount = 0.5
```

### Waving flag

Moves vertices in `vertex()`. Because the shader reads `TIME`, the node is `animated`; because it
moves vertices, the padding tells the culling how far.

```glsl
shader_type spatial;
render_mode cull_disabled;

uniform float amplitude = 0.15;
uniform float speed = 3.0;

void vertex() {
    float wave = sin(VERTEX.x * 4.0 + TIME * speed);
    VERTEX.z += wave * amplitude * UV.x;
}
```

```lua
-- fragment
world:create('Shader3D', {
    shaderPath = 'scene://shaders/flag.glsl',
    animated = true,
    boundsMode = 'Padding',
    shadowBoundsPadding = 0.2,
}, flag)
```

### Toon light

`light()` replaces the lighting model: here, light in three hard bands.

```glsl
shader_type spatial;

uniform float bands = 3.0;

void light() {
    float diffuse = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
    float stepped = floor(diffuse * bands + 0.5) / bands;
    DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * stepped;
}
```

### Height colours

A varying carries the world height from `vertex()` to `fragment()`: grass low, snow high.

```glsl
shader_type spatial;

uniform float snowLine = 12.0;
varying float height;

void vertex() {
    height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
    float snow = smoothstep(snowLine - 1.0, snowLine + 1.0, height);
    ALBEDO = mix(ALBEDO, vec3(0.95), snow);
    ROUGHNESS = mix(ROUGHNESS, 0.3, snow);
}
```

### Scrolling lava

`UV` moved by `TIME`, an unlit glowing surface.

```glsl
shader_type spatial;
render_mode unshaded;

uniform vec2 flow = vec2(0.05, 0.02);

void fragment() {
    vec3 lava = texture(TEXTURE, UV + flow * TIME).rgb;
    ALBEDO = lava * 1.5;
}
```

## Screen and interface (canvas_item, Shader2D) { #screen-and-interface-canvas_item-shader2d }

A `Shader2D` processes its parent. For a full-screen effect over the 3D render, put it on the
`World2D` and give it a layer that reaches 3D
([Screen, depth and other engine textures](04-engine-textures.md#in-a-shader2d-what-is-under-the-effect)):

```lua
-- fragment
world.shaderLayers:add('Screen', 10)
ui:create('Shader2D', {
    shaderPath = 'scene://shaders/vignette.glsl',
    shaderLayer = 'Screen',
}, ui)
```

The same files work on any interface node: under a `Frame` the vignette darkens the corners of
that frame.

### Vignette

Darker corners. `UV` is 0..1 inside the parent, so the effect fits any size.

```glsl
shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.6;

void fragment() {
    float d = distance(UV, vec2(0.5));
    COLOR.rgb *= 1.0 - smoothstep(0.3, 0.8, d) * strength;
}
```

### Pixelate

Snaps every pixel to a grid of `size` interface pixels inside the parent.

```glsl
shader_type canvas_item;

uniform float size = 6.0;

void fragment() {
    vec2 pixel = floor(UV * REGION_SIZE / size) * size + size * 0.5;
    COLOR = texture(TEXTURE, (REGION_ORIGIN + pixel) * SCREEN_PIXEL_SIZE);
}
```

### Chromatic split

Red and blue read a few pixels apart: a hit or glitch effect.

```glsl
shader_type canvas_item;

uniform float offset = 3.0;

void fragment() {
    vec2 d = vec2(offset, 0.0) * SCREEN_PIXEL_SIZE;
    COLOR.r = texture(TEXTURE, SCREEN_UV + d).r;
    COLOR.b = texture(TEXTURE, SCREEN_UV - d).b;
}
```

### Damage pulse

A red edge that pulses while `hurt` is above 0; leave the shader on and drive the uniform.

```glsl
shader_type canvas_item;

uniform float hurt : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    float edge = smoothstep(0.35, 0.75, distance(UV, vec2(0.5)));
    float pulse = 0.75 + 0.25 * sin(TIME * 8.0);
    COLOR.rgb = mix(COLOR.rgb, vec3(0.8, 0.0, 0.0), edge * hurt * pulse);
}
```

### Frosted glass

On an empty, transparent panel: blurs what is behind the panel (`hint_screen_texture`, the
picture under the parent), keeps the panel's rounded corners, and draws the panel's own children
sharp on top (`COLOR`, the parent's picture).

```glsl
shader_type canvas_item;

uniform sampler2D behind : hint_screen_texture;
uniform float radius = 2.0;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 0.15);

void fragment() {
    vec4 sum = vec4(0.0);
    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            sum += texture(behind, SCREEN_UV + vec2(float(x), float(y)) * radius * SCREEN_PIXEL_SIZE);
        }
    }
    vec4 glass = mix(sum / 25.0, vec4(tint.rgb, 1.0), tint.a);
    COLOR = COLOR + glass * (1.0 - COLOR.a);   // the panel's children over the frosted glass
}
```

```lua
-- fragment
local panel = ui:create('Frame', {
    position = { 0.6, 0, 0.1, 0 },
    size = { 0.35, 0, 0.8, 0 },
    backgroundTransparency = 1,
}, ui.content)
ui:create('UICorner', { radius = { 0, 16 } }, panel)
ui:create('Shader2D', { shaderPath = 'scene://shaders/frost.glsl' }, panel)
```

The glass stays inside the panel's corners: there the panel has no pixels and the result is cut
to the panel's shape.

## Sky and fog (Shader3D in the world)

### Gradient sky { #gradient-sky }

A computed sky: a gradient by the height of the view direction, with a sun disc.

```glsl
shader_type sky;

uniform vec3 top : source_color = vec3(0.1, 0.3, 0.7);
uniform vec3 horizon : source_color = vec3(0.8, 0.85, 0.9);
uniform vec3 sunDirection = vec3(0.3, 0.6, 0.7);

void fragment() {
    float h = clamp(EYEDIR.y, 0.0, 1.0);
    COLOR = mix(horizon, top, pow(h, 0.6));
    float sun = smoothstep(0.995, 0.998, dot(EYEDIR, normalize(sunDirection)));
    COLOR += vec3(1.0, 0.9, 0.7) * sun;
}
```

```lua
-- fragment
world:create('Shader3D', { shaderPath = 'scene://shaders/sky.glsl' })
```

### Ground mist

Fog that lies in valleys: dense under `top`, clear above, slowly drifting.

```glsl
shader_type fog;

uniform float top = 3.0;

void fragment() {
    float low = 1.0 - smoothstep(0.0, top, WORLD_POSITION.y);
    float drift = 0.75 + 0.25 * sin(WORLD_POSITION.x * 0.2 + TIME * 0.3);
    DENSITY *= low * drift * 3.0;
}
```

A fog shader runs inside the volumetric fog: turn it on in the environment (`fog.enabled = true`, `fog.volumetric = true`).

**Next:** [Coming from other engines](07-from-other-engines.md).
