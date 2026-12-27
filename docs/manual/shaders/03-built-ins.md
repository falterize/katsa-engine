# Built-in variables

Every name each kind of shader can read and write, by entry function.

**You will learn**

- what each built-in holds when your function starts,
- which ones you may write, and what writing them changes,
- the coordinate conventions and the helper functions.

**Access.** *in*: read only. *inout*: arrives holding the engine's value; what you leave in it is
used. *out*: write only. A built-in exists only in the entry functions listed for it; pass it as
a parameter to a helper function that needs it.

## spatial { #spatial }

### vertex()

Runs once per vertex, after skinning and blend shapes, in the object's local space.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `VERTEX` | `vec3` | inout | Vertex position in local space. |
| `NORMAL` | `vec3` | inout | Vertex normal in local space. |
| `UV` | `vec2` | inout | Texture coordinate. |
| `COLOR` | `vec4` | inout | Vertex colour (white when the mesh has none). |
| `MODEL_MATRIX` | `mat4` | in | Local space to world space. |
| `VIEW_MATRIX` | `mat4` | in | World space to camera space. |
| `PROJECTION_MATRIX` | `mat4` | in | Camera space to clip space. |
| `MODELVIEW_MATRIX` | `mat4` | in | `VIEW_MATRIX * MODEL_MATRIX`. |
| `TIME` | `float` | in | Seconds since the scene started. |
| `VIEWPORT_SIZE` | `vec2` | in | Size of the render target in pixels. |
| `CAMERA_POSITION` | `vec3` | in | Camera position in world space. |
| `POSITION` | `vec4` | out | Clip-space position. Write it only to replace the engine's projection (screen-aligned quads, vertex snapping); otherwise the engine computes it from `VERTEX`. |

For particles, beams and trails the vertices are already in world space: `MODEL_MATRIX` is the
identity, `VERTEX` the world position and `NORMAL` the direction the sprite faces.

### fragment()

Runs once per pixel of the surface, before lighting.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `FRAGCOORD` | `vec4` | in | Window position of the pixel (`xy` in pixels, `z` depth). |
| `SCREEN_UV` | `vec2` | in | 0..1 over the render target; read the [engine textures](04-engine-textures.md) at it. |
| `UV` | `vec2` | in | Texture coordinate, with the material's scale and offset applied. |
| `UV_SCALE` | `vec2` | in | The material's texture scale. |
| `UV_OFFSET` | `vec2` | in | The material's texture offset. |
| `COLOR` | `vec4` | in | Vertex colour. |
| `WORLD_POSITION` | `vec3` | in | Position of the pixel in world space. |
| `VIEW` | `vec3` | in | Unit vector from the surface toward the camera. |
| `FRONT_FACING` | `bool` | in | True on the side facing the camera. |
| `TIME` | `float` | in | Seconds since the scene started. |
| `MODULATE` | `vec4` | in | The object's `color` and transparency. |
| `TEXTURE` | `sampler2D` | in | The surface's own texture. |
| `ALBEDO` | `vec3` | inout | Surface colour: texture × `color` × vertex colour. |
| `ALPHA` | `float` | inout | Opacity. Writing it (or using `discard`) keeps the alpha test on. |
| `NORMAL` | `vec3` | inout | World-space normal, normal map applied. |
| `ROUGHNESS` | `float` | inout | 0 = mirror, 1 = matte. |
| `METALLIC` | `float` | inout | 0 = dielectric, 1 = metal. |
| `EMISSION` | `vec3` | inout | Light the surface gives off, added after lighting. |
| `AO` | `float` | inout | Ambient occlusion, 1 = none. |

### light()

Runs once per pixel for each light that reaches it, and replaces the engine's lighting model.
Add the light's contribution to the two outputs; they start at zero for each light.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `NORMAL` | `vec3` | in | The surface normal `fragment()` left. |
| `VIEW` | `vec3` | in | Unit vector toward the camera. |
| `LIGHT` | `vec3` | in | Unit vector toward the light. |
| `LIGHT_COLOR` | `vec3` | in | Light colour × intensity. |
| `ATTENUATION` | `float` | in | Distance falloff, cone and shadow, 0..1. |
| `ALBEDO` | `vec3` | in | The surface colour `fragment()` left. |
| `ROUGHNESS` | `float` | in | The roughness `fragment()` left. |
| `METALLIC` | `float` | in | The metalness `fragment()` left. |
| `TIME` | `float` | in | Seconds since the scene started. |
| `DIFFUSE_LIGHT` | `vec3` | inout | Diffuse light of this light (multiplied by `ALBEDO` afterwards). |
| `SPECULAR_LIGHT` | `vec3` | inout | Specular light of this light. |

Particles, beams and trails do not run `light()`.

## sky

### fragment()

Runs for every pixel the sky covers.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `EYEDIR` | `vec3` | in | Unit direction from the camera through the pixel, in world space. |
| `SCREEN_UV` | `vec2` | in | 0..1 over the render target. |
| `TIME` | `float` | in | Seconds since the scene started. |
| `POSITION` | `vec3` | in | Camera position in world space. |
| `SKY_COLOR` | `vec3` | in | What the world's own sky (image and settings) would show here. |
| `COLOR` | `vec3` | inout | The background colour; starts as `SKY_COLOR`. |

## fog

### fragment()

Runs for each sample along the view ray of the volumetric fog.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `WORLD_POSITION` | `vec3` | in | Position of the sample in world space. |
| `CAMERA_POSITION` | `vec3` | in | Camera position in world space. |
| `EYEDIR` | `vec3` | in | Unit direction of the view ray. |
| `DISTANCE` | `float` | in | Distance of the sample from the camera. |
| `TIME` | `float` | in | Seconds since the scene started. |
| `ALBEDO` | `vec3` | inout | Fog colour at the sample; starts as the world's fog colour. |
| `DENSITY` | `float` | inout | Fog density at the sample; starts as the world's density with its height falloff. 0 = clear. |
| `EMISSION` | `vec3` | inout | Light the fog gives off at the sample. |

## canvas_item { #canvas_item }

`Shader2D` effects. The parent's rectangle is the area processed; the parent's own picture is
`TEXTURE`, and the picture under the parent is `hint_screen_texture`.

### vertex()

Runs for the four corners of the parent's rectangle.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `VERTEX` | `vec2` | inout | Corner position in interface pixels. |
| `SCREEN_UV` | `vec2` | inout | The coordinate `fragment()` receives as `SCREEN_UV` at this corner. |
| `COLOR` | `vec4` | inout | Corner colour, `VERTEX_COLOR` in `fragment()`. |
| `TIME` | `float` | in | Seconds the interface has run. |

### fragment()

Runs once per pixel of the parent's rectangle.

| Name | Type | Access | Holds |
| --- | --- | --- | --- |
| `FRAGCOORD` | `vec4` | in | Window position of the pixel in pixels. |
| `UV` | `vec2` | in | 0..1 inside the parent's rectangle, (0, 0) at its top-left corner. |
| `SCREEN_UV` | `vec2` | in | 0..1 over the screen, (0, 0) at the top-left; read `TEXTURE` and the engine textures at it. |
| `SCREEN_PIXEL_SIZE` | `vec2` | in | One interface pixel in `SCREEN_UV` units (1 / screen size). |
| `REGION_ORIGIN` | `vec2` | in | Top-left corner of the parent's rectangle in interface pixels. |
| `REGION_SIZE` | `vec2` | in | Size of the parent's rectangle in interface pixels. |
| `VERTEX_COLOR` | `vec4` | in | Colour from `vertex()` (white). |
| `TIME` | `float` | in | Seconds the interface has run. |
| `TEXTURE` | `sampler2D` | in | The parent's own picture: the parent and its descendants, with the effects on them applied, transparent around them. Under the `World2D` it is the interface over the 3D render when the effect's layer reaches it. |
| `COLOR` | `vec4` | inout | Starts as `texture(TEXTURE, SCREEN_UV)`; the result. |

How the coordinates relate:

```
SCREEN_UV = (REGION_ORIGIN + UV * REGION_SIZE) * SCREEN_PIXEL_SIZE
pixel in the parent = UV * REGION_SIZE
```

So `texture(TEXTURE, SCREEN_UV + vec2(2.0, 0.0) * SCREEN_PIXEL_SIZE)` reads two pixels to the
right, and `UV` places things inside the parent whatever its size.

Colours are premultiplied by their alpha, as the interface draws them: a half transparent red is
`vec4(0.5, 0.0, 0.0, 0.5)`. The result never covers more than the parent's picture, plus the
picture under it when the shader reads `hint_screen_texture`: an opaque colour stays inside the
parent's corners.

`transparency` on the node blends the result with the untouched picture (0 = full effect).

## Helper functions

| Function | Types | Returns |
| --- | --- | --- |
| `linear_depth(raw)` | spatial `fragment()`, canvas_item `fragment()` | The distance along the camera axis, in world units, for a value read from a `hint_depth_texture` sampler. Works for perspective and orthographic cameras. |

All GLSL functions are available: `mix`, `smoothstep`, `clamp`, `fract`, `dot`, `normalize`,
`reflect`, `texture`, `textureSize`, `dFdx`, `fwidth` and the rest.

**Next:** [Screen, depth and other engine textures](04-engine-textures.md).
