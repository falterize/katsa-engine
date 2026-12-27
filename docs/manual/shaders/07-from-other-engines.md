# Coming from other engines

The names you know from Godot, Unity and Shadertoy, and their Katsa equivalents.

**You will learn**

- what is the same as in Godot and what differs,
- how to translate a Unity or Shadertoy shader.

## Godot

The structure is Godot 4's: `shader_type`, `render_mode`, `uniform` with hints, `varying`,
`vertex()`/`fragment()`/`light()`, and most built-in names are the same. The differences:

| Godot | Katsa | Note |
| --- | --- | --- |
| `shader_type canvas_item` on a CanvasItem | `canvas_item` on a `Shader2D` | A `Shader2D` is a post effect on its parent's picture; it does not replace how a sprite or control is drawn. |
| `TEXTURE` in canvas_item (the node's texture) | `TEXTURE` = the parent's picture | Read it at `SCREEN_UV`. |
| `UV` in canvas_item (the texture coordinate) | `UV` = 0..1 inside the parent's rectangle | Same meaning for a full-rectangle sprite. |
| `SCREEN_PIXEL_SIZE`, `SCREEN_UV` | the same | |
| `TEXTURE_PIXEL_SIZE` | `SCREEN_PIXEL_SIZE` | The picture is screen sized. |
| `VERTEX` in canvas_item fragment | `REGION_ORIGIN + UV * REGION_SIZE` | Pixel position in the interface. |
| `SCREEN_TEXTURE` (Godot 3) | `uniform sampler2D s : hint_screen_texture;` | As in Godot 4. |
| `DEPTH_TEXTURE` (Godot 3) | `uniform sampler2D d : hint_depth_texture;` + `linear_depth()` | |
| `INV_VIEW_MATRIX`, `INV_PROJECTION_MATRIX` | `inverse(VIEW_MATRIX)`, `inverse(PROJECTION_MATRIX)` | |
| `NORMAL_MAP`, `RIM`, `CLEARCOAT`, `SSS_STRENGTH`, `SPECULAR` | — | Not available; write the effect in `fragment()` / `light()`. |
| `instance uniform`, `global uniform` | — | Use a `Shader3D` per object, or `uniforms` from Lua. |
| `render_mode depth_draw_always`, `depth_prepass_alpha` | — | `depth_draw_never` only. |
| `hint_normal`, `hint_default_white`, `hint_anisotropy` | — | Give the texture from Lua. |
| `sky` built-ins `SKY_COORDS`, `LIGHT0_*` | `EYEDIR`, uniforms | Pass the sun direction as a uniform. |
| `fog` built-in `UVW`, `SIZE` | `WORLD_POSITION`, `DISTANCE` | The fog is one volume around the camera. |
| `shader_type particles` | — | Particles are set up from Lua; their look takes a `spatial` shader. |

## Unity (ShaderLab / HLSL)

| Unity | Katsa |
| --- | --- |
| `_Time.y` | `TIME` |
| `i.uv` / `TRANSFORM_TEX` | `UV` (the material scale and offset are already in it; `UV_SCALE`, `UV_OFFSET`) |
| `_MainTex` / `tex2D(_MainTex, uv)` | `TEXTURE` / `texture(TEXTURE, UV)` |
| `_Color` | `MODULATE` |
| `_WorldSpaceCameraPos` | `CAMERA_POSITION` (vertex), `VIEW` (fragment, the direction) |
| `unity_ObjectToWorld` | `MODEL_MATRIX` |
| `UNITY_MATRIX_V`, `UNITY_MATRIX_P` | `VIEW_MATRIX`, `PROJECTION_MATRIX` |
| `_ScreenParams.xy` | `VIEWPORT_SIZE` |
| `ComputeScreenPos` / screen uv | `SCREEN_UV` |
| `_CameraDepthTexture` + `LinearEyeDepth` | `hint_depth_texture` + `linear_depth()` |
| `_CameraOpaqueTexture` / GrabPass | `hint_screen_texture` |
| `o.Albedo`, `o.Metallic`, `o.Smoothness`, `o.Emission`, `o.Normal`, `o.Occlusion` | `ALBEDO`, `METALLIC`, `1.0 - ROUGHNESS`, `EMISSION`, `NORMAL`, `AO` |
| `clip(x)` | `if (x < 0.0) discard;` |
| `Blend One One`, `Blend DstColor Zero` | `render_mode blend_add`, `blend_mul` |
| `Cull Off`, `ZWrite Off` | `cull_disabled`, `depth_draw_never` |
| `float4`, `lerp`, `frac`, `saturate(x)` | `vec4`, `mix`, `fract`, `clamp(x, 0.0, 1.0)` |
| `mul(M, v)` | `M * v` |
| Image effect (`OnRenderImage`) | a `Shader2D` on the `World2D`, on a layer that reaches 3D |

## Shadertoy

A Shadertoy `mainImage` becomes the `fragment()` of a full-screen `Shader2D`:

| Shadertoy | Katsa (canvas_item) |
| --- | --- |
| `iTime` | `TIME` |
| `fragCoord / iResolution.xy` | `SCREEN_UV` (top-left origin: Shadertoy's is bottom-left, use `vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y)`) |
| `fragCoord` | `SCREEN_UV / SCREEN_PIXEL_SIZE` |
| `iResolution.xy` | `1.0 / SCREEN_PIXEL_SIZE` |
| `iChannel0` | `uniform sampler2D channel0;` set from Lua, or `TEXTURE` for the screen |
| `fragColor = ...` | `COLOR = ...` |
| `iMouse` | a `uniform vec2 mouse;` set from Lua |

```glsl
shader_type canvas_item;

// A Shadertoy-style plasma over the node.
void fragment() {
    vec2 p = UV * 6.0;
    float v = sin(p.x + TIME) + sin(p.y + TIME * 1.3) + sin(p.x + p.y + TIME * 0.7);
    COLOR = vec4(0.5 + 0.5 * cos(v + vec3(0.0, 2.0, 4.0)), 1.0);
}
```

## Plain GLSL

The file is GLSL 3 with the engine's frame around it. You do not write `#version`, `main()`,
`in`/`out` declarations, `gl_FragColor` or `gl_Position`: write the built-ins instead (`COLOR`,
`ALBEDO`, `POSITION`). Precision qualifiers, `const`, structs, loops and the built-in functions are
as usual.

**Back to:** [Shaders overview](01-overview.md).
