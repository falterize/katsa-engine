# Переход с других движков

Имена, знакомые по Godot, Unity и Shadertoy, и их аналоги в Katsa.

**Вы узнаете**

- что совпадает с Godot, а что отличается,
- как перевести шейдер из Unity или Shadertoy.

## Godot

Структура — как в Godot 4: `shader_type`, `render_mode`, `uniform` с подсказками, `varying`,
`vertex()`/`fragment()`/`light()`, и большинство встроенных имён совпадают. Отличия:

| Godot | Katsa | Примечание |
| --- | --- | --- |
| `shader_type canvas_item` на CanvasItem | `canvas_item` на `Shader2D` | `Shader2D` — постэффект на картинке родителя; он не заменяет то, как рисуется спрайт или контрол. |
| `TEXTURE` в canvas_item (текстура узла) | `TEXTURE` = картинка родителя | Читается по `SCREEN_UV`. |
| `UV` в canvas_item (текстурная координата) | `UV` = 0..1 внутри прямоугольника родителя | То же значение для спрайта на весь прямоугольник. |
| `SCREEN_PIXEL_SIZE`, `SCREEN_UV` | то же | |
| `TEXTURE_PIXEL_SIZE` | `SCREEN_PIXEL_SIZE` | Картинка размером с экран. |
| `VERTEX` во fragment canvas_item | `REGION_ORIGIN + UV * REGION_SIZE` | Позиция пикселя в интерфейсе. |
| `SCREEN_TEXTURE` (Godot 3) | `uniform sampler2D s : hint_screen_texture;` | Как в Godot 4. |
| `DEPTH_TEXTURE` (Godot 3) | `uniform sampler2D d : hint_depth_texture;` + `linear_depth()` | |
| `INV_VIEW_MATRIX`, `INV_PROJECTION_MATRIX` | `inverse(VIEW_MATRIX)`, `inverse(PROJECTION_MATRIX)` | |
| `NORMAL_MAP`, `RIM`, `CLEARCOAT`, `SSS_STRENGTH`, `SPECULAR` | — | Нет; напишите эффект во `fragment()` / `light()`. |
| `instance uniform`, `global uniform` | — | Используйте `Shader3D` на объект или `uniforms` из Lua. |
| `render_mode depth_draw_always`, `depth_prepass_alpha` | — | Только `depth_draw_never`. |
| `hint_normal`, `hint_default_white`, `hint_anisotropy` | — | Задайте текстуру из Lua. |
| встроенные `sky` `SKY_COORDS`, `LIGHT0_*` | `EYEDIR`, uniform | Передайте направление солнца uniform. |
| встроенные `fog` `UVW`, `SIZE` | `WORLD_POSITION`, `DISTANCE` | Туман — один объём вокруг камеры. |
| `shader_type particles` | — | Частицы настраиваются из Lua; их вид задаёт шейдер `spatial`. |

## Unity (ShaderLab / HLSL)

| Unity | Katsa |
| --- | --- |
| `_Time.y` | `TIME` |
| `i.uv` / `TRANSFORM_TEX` | `UV` (масштаб и сдвиг материала уже в ней; `UV_SCALE`, `UV_OFFSET`) |
| `_MainTex` / `tex2D(_MainTex, uv)` | `TEXTURE` / `texture(TEXTURE, UV)` |
| `_Color` | `MODULATE` |
| `_WorldSpaceCameraPos` | `CAMERA_POSITION` (vertex), `VIEW` (fragment, направление) |
| `unity_ObjectToWorld` | `MODEL_MATRIX` |
| `UNITY_MATRIX_V`, `UNITY_MATRIX_P` | `VIEW_MATRIX`, `PROJECTION_MATRIX` |
| `_ScreenParams.xy` | `VIEWPORT_SIZE` |
| `ComputeScreenPos` / экранные uv | `SCREEN_UV` |
| `_CameraDepthTexture` + `LinearEyeDepth` | `hint_depth_texture` + `linear_depth()` |
| `_CameraOpaqueTexture` / GrabPass | `hint_screen_texture` |
| `o.Albedo`, `o.Metallic`, `o.Smoothness`, `o.Emission`, `o.Normal`, `o.Occlusion` | `ALBEDO`, `METALLIC`, `1.0 - ROUGHNESS`, `EMISSION`, `NORMAL`, `AO` |
| `clip(x)` | `if (x < 0.0) discard;` |
| `Blend One One`, `Blend DstColor Zero` | `render_mode blend_add`, `blend_mul` |
| `Cull Off`, `ZWrite Off` | `cull_disabled`, `depth_draw_never` |
| `float4`, `lerp`, `frac`, `saturate(x)` | `vec4`, `mix`, `fract`, `clamp(x, 0.0, 1.0)` |
| `mul(M, v)` | `M * v` |
| Эффект изображения (`OnRenderImage`) | `Shader2D` на `World2D`, на слое, который достаёт до 3D |

## Shadertoy

`mainImage` из Shadertoy становится `fragment()` полноэкранного `Shader2D`:

| Shadertoy | Katsa (canvas_item) |
| --- | --- |
| `iTime` | `TIME` |
| `fragCoord / iResolution.xy` | `SCREEN_UV` (начало слева сверху, у Shadertoy — слева снизу: `vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y)`) |
| `fragCoord` | `SCREEN_UV / SCREEN_PIXEL_SIZE` |
| `iResolution.xy` | `1.0 / SCREEN_PIXEL_SIZE` |
| `iChannel0` | `uniform sampler2D channel0;`, заданный из Lua, или `TEXTURE` для экрана |
| `fragColor = ...` | `COLOR = ...` |
| `iMouse` | `uniform vec2 mouse;`, заданный из Lua |

```glsl
shader_type canvas_item;

// A Shadertoy-style plasma over the node.
void fragment() {
    vec2 p = UV * 6.0;
    float v = sin(p.x + TIME) + sin(p.y + TIME * 1.3) + sin(p.x + p.y + TIME * 0.7);
    COLOR = vec4(0.5 + 0.5 * cos(v + vec3(0.0, 2.0, 4.0)), 1.0);
}
```

## Обычный GLSL

Файл — GLSL 3 с обвязкой движка вокруг. Вы не пишете `#version`, `main()`, объявления `in`/`out`,
`gl_FragColor` или `gl_Position`: вместо них пишите встроенные переменные (`COLOR`, `ALBEDO`,
`POSITION`). Квалификаторы точности, `const`, структуры, циклы и встроенные функции — как обычно.

**Назад к:** [Обзор шейдеров](01-overview.md).
