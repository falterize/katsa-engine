# Язык шейдеров

Всё, что может содержать файл шейдера, в том порядке, в котором это обычно встречается.

**Вы узнаете**

- структуру файла и назначение каждой части,
- uniform: типы, значения по умолчанию, подсказки и значения из Lua,
- режимы рендера, varying, вспомогательные функции и включения.

## Структура файла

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

Всё вне входных функций — обычный GLSL. Движок читает только верхний уровень файла: находит
`shader_type`, режимы `render_mode`, uniform и входные функции, а остальное передаёт без изменений.

## shader_type

Первая инструкция, одно из `spatial`, `sky`, `fog`, `canvas_item`. Определяет, какие входные
функции существуют и какие встроенные переменные в них видны ([Встроенные переменные](03-built-ins.md)).

| `shader_type` | Входные функции |
| --- | --- |
| `spatial` | `vertex()`, `fragment()`, `light()` |
| `sky` | `fragment()` |
| `fog` | `fragment()` |
| `canvas_item` | `vertex()`, `fragment()` |

Каждая входная функция необязательна. Каждая может встречаться один раз.

## render_mode

Список переключателей через запятую. Неизвестное имя или имя, которое этот тип шейдера не
принимает, — ошибка.

| Режим | Типы | Действие |
| --- | --- | --- |
| `unshaded` | spatial | Без освещения: поверхность показывает `ALBEDO` (плюс `EMISSION`) как есть. |
| `cull_back` | spatial | Скрывать грани, повёрнутые от камеры. |
| `cull_front` | spatial | Скрывать грани, повёрнутые к камере. |
| `cull_disabled` | spatial | Рисовать обе стороны. |
| `blend_mix` | spatial, canvas_item | Обычная прозрачность по `ALPHA` (по умолчанию для прозрачных поверхностей). |
| `blend_add` | spatial, canvas_item | Прибавлять результат к тому, что позади: свечение, лазеры, искры. |
| `blend_mul` | spatial, canvas_item | Умножать то, что позади: цветное стекло, затемнение. |
| `depth_draw_never` | spatial | Не писать глубину: следующие прозрачные поверхности не скрываются этой. |
| `shadows_disabled` | spatial | Поверхность не отбрасывает тень. |

Без режима `cull_*` меш сохраняет свою собственную настройку.

## Uniform

Uniform — значение, которое шейдер читает, а Lua (или редактор) задаёт.

```glsl
uniform float strength = 1.0;
uniform vec3 tint : source_color = vec3(1.0, 0.5, 0.2);
uniform int mode : hint_enum("Off", "Soft", "Hard") = 1;
uniform bool inverted = false;
uniform sampler2D mask : filter_nearest;
```

**Типы.** `float`, `int`, `uint`, `bool`, `vec2`–`vec4`, `ivec2`–`ivec4`, `bvec2`–`bvec4`
и сэмплер `sampler2D` (парсер принимает и `sampler3D`, `samplerCube` и `sampler2DArray`, которые
получают из Lua текстурный объект соответствующего вида).

**Значения по умолчанию.** `= значение` после объявления. Значение по умолчанию — литерал: число,
`true`/`false` или конструктор из чисел вроде `vec3(0.2, 0.4, 0.6)`; `vec3(1.0)` заполняет все
компоненты. У сэмплеров значения по умолчанию нет. Шейдер со значениями по умолчанию работает без
всякого Lua.

**Значения из Lua.** Таблица `uniforms` узла, ключи — имена из файла:

```lua
-- fragment
local shader = world:create('Shader3D', {
    shaderPath = 'scene://shaders/glow.glsl',
    uniforms = { strength = 2, tint = { 0.2, 0.8, 1 }, mode = 2 },
}, mesh)

shader.uniforms.strength = 0.5      -- later: picked up on the next frame
```

Число для `float`/`int`, `true`/`false` для `bool`, таблица чисел для векторов, а для сэмплеров —
текстура (см. ниже). Ключ, которого нет в файле, — ошибка, она попадает в журнал.

### Подсказки

После двоеточия, через запятую. Подсказки говорят редактору, как показывать значение, или просят
движок заполнять uniform самостоятельно.

| Подсказка | Для | Значение |
| --- | --- | --- |
| `hint_range(min, max)` / `hint_range(min, max, step)` | `float`, `int` | Редактор предлагает этот диапазон. |
| `source_color` | `vec3`, `vec4` | Цвет: каналы 0..1, редактор показывает образец. |
| `hint_enum("A", "B", ...)` | `int` | Редактор предлагает имена; значение — индекс с 0. |
| `filter_nearest` | `sampler2D` | Читать текстуру без сглаживания (резкие пиксели). |
| `filter_linear` | `sampler2D` | Читать со сглаживанием. |
| `repeat_disable` | `sampler2D` | Координаты вне 0..1 прижимаются к краю. |
| `repeat_enable` | `sampler2D` | Повторять текстуру вне 0..1 (по умолчанию). |
| `hint_screen_texture` | `sampler2D` | Заполняет движок: картинка, нарисованная до сих пор. |
| `hint_depth_texture` | `sampler2D` | Заполняет движок: глубина 3D-кадра. |
| `hint_velocity_texture` | `sampler2D` | Заполняет движок: попиксельное движение 3D-кадра. |
| `hint_history_texture` | `sampler2D` (canvas_item) | Заполняет движок: результат этого эффекта в прошлом кадре. |
| `hint_layer_texture` | `sampler2D` (canvas_item) | Заполняет движок: кадр только некоторых групп слоёв. |
| `hint_layer_depth_texture` | `sampler2D` (canvas_item) | Заполняет движок: глубина этого кадра. |

Uniform с одной из подсказок движка никогда не задаётся из Lua. Текстуры движка описаны на странице
[Экран, глубина и другие текстуры движка](04-engine-textures.md).

### Свои текстуры

Uniform `sampler2D` принимает в `uniforms`:

- путь или имя из манифеста: `'scene://textures/noise.png'`, `'white'`;
- узел, который рисует в текстуру, например `ViewportFrame` (живая картинка);
- объект изображения или холста, созданный в Lua.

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

Текстура читается функцией `texture(sampler, uv)`. `Texel(sampler, uv)` — та же функция под
старым именем. Собственная текстура меша — встроенная переменная `TEXTURE` в шейдерах `spatial`.

## Varying

`varying` записывается в `vertex()` и читается в `fragment()`, интерполируясь по треугольнику.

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

## Константы, вспомогательные функции и структуры

Любой GLSL на верхнем уровне сохраняется: значения `const`, функции, `struct`. Объявляйте функцию
раньше функции, которая её вызывает. Вспомогательные функции не могут обращаться к встроенным
переменным напрямую (они существуют только внутри входных функций): передавайте нужное параметрами.

## Включения

`#include "путь"` на отдельной строке вставляет на её место другой файл.

- `"./x.glsl"` и `"../x.glsl"` — относительно включающего файла;
- всё остальное — путь проекта: `"assets/shaders/noise.glsl"`, `"scene://shaders/x.glsl"`,
  `"shared://shaders/x.glsl"`.

Во включаемых файлах лежат вспомогательные функции, константы и uniform; `shader_type` в них нет.
Ошибки в них сообщаются с их собственным файлом и строкой. Включения могут быть вложенными; файл,
который включает сам себя, — ошибка.

## Диалект GLSL

- Код — GLSL 3: используйте `texture()`; входы и выходы каждой стадии объявляет движок. На
  телефонах `float` может считаться с меньшей точностью: пишите `highp` у значения, которому она
  нужна (позиции далеко от начала координат, `TIME` за долгую сессию). Встроенные переменные,
  которым это нужно, уже `highp`.
- `discard;` в `fragment()` отбрасывает пиксель: дыры, растворение, вырезы.
- Запись в `ALPHA` или `discard` оставляет альфа-тест поверхности включённым.
- Целые и дробные литералы неявно не смешиваются: пишите `1.0`, а не `1`, где ожидается `float`.
  Сообщение компилятора называет строку.
- Имена, начинающиеся с `katsa`, зарезервированы движком.

**Дальше:** [Встроенные переменные](03-built-ins.md).
