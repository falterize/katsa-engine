# Шейдеры

Шейдеры Katsa следуют модели Godot 4: файл шейдера объявляет `shader_type`, необязательные `render_mode`,
`uniform` и входные функции этого типа (`vertex()`, `fragment()`, `light()`). Файлы написаны на GLSL; движок
оборачивает их в шаблонную программу, поэтому несколько строк могут изменить смещение, цвет или освещение
меша, а скиннинг, инстансинг, тени, туман и тональная компрессия продолжают работать.

Файлы шейдеров используют два узла:

| Узел | `shader_type` | Работает над |
| --- | --- | --- |
| `Shader3D` | `spatial` | 3D-мешами, декалями, частицами, лучами и следами в своём поддереве |
| `Shader2D` | `canvas_item` | пикселями интерфейса (и по желанию 3D-рендером) внутри своего прямоугольника |

Типы шейдеров `sky` и `fog` описаны ниже отдельными разделами.

## Первый шейдер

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
world:create('Shader3D', {
    shaderPath = 'scene://shaders/wave.glsl',
    animated = true,
    uniforms = { amplitude = 0.08 },
}, mesh)
```

Пути шейдеров разрешаются как любые пути ассетов (`scene://`, `shared://`, пути проекта). Сцены хранят свои
шейдеры в `assets/shaders/`. Примеры живут в сценах: `shaderLab` (тонировка, волна, пиксельные UV,
привязка вершин как у PlayStation, мультяшный свет, статика CRT, мозаика), `platformer` (размытие скорости),
`stareShooter` (ретро-экран на F6, экранный шейдер `Datamosh` на F7 (выключен, пока не включён; F8 фиксирует
кадр на экране, чтобы рвало только движение), а также отключённый узел `VertexSnap` под World3D, который
можно включить в Workspace). Откройте их как код, чтобы скопировать.

## Структура файла

```glsl
shader_type spatial;                    // required, first statement
render_mode unshaded, cull_disabled;    // optional, comma separated

#include "./common.glsl"               // splice another file, relative or project path

uniform float strength : hint_range(0.0, 2.0) = 1.0;   // declaration, hint, default
varying vec2 affineUV;                  // vertex -> fragment

float helper(float x) { return x * strength; }          // any GLSL functions and structs

void vertex() { ... }
void fragment() { ... }
void light() { ... }
```

Всё вне входных функций — обычный GLSL (`const`, `struct`, функции, `#define`). Строки препроцессора
(`#define`, `#ifdef`) работают. У входных функций нет параметров: встроенные переменные ниже находятся в
области видимости.

### Uniform

`uniform <type> name [: hint[(args)]] [= default];`

* Значения по умолчанию — литералы или конструкторы литералов: `1.0`, `true`, `vec3(0.2, 0.4, 0.6)`. Они применяются, когда узел не задаёт uniform, поэтому шейдер работает без какого-либо Lua.
* Подсказки — метаданные; они никогда не доходят до компилятора GPU. Их использует редактор uniform в инспекторе: `hint_range(min, max[, step])` ограничивает числа, `source_color` помечает цвет (каналы 0..1 с образцом), `hint_enum("A", "B")` предлагает int по имени. `hint_screen_texture`, `hint_depth_texture` и `hint_velocity_texture` описаны в разделе spatial.
* Узел `Shader3D`/`Shader2D` задаёт значения через `uniforms = { name = value }`. Имя, которое файл не объявляет, — ошибка, а не молчаливое отсутствие действия. Значением может быть число, булево, таблица-вектор или управляемое значение (анимированные значения читаются каждый кадр).
* Uniform `sampler2D` принимают путь к текстуре или имя из манифеста (`uniforms = { tex = 'shared://textures/surfaces/stone.png' }`), узел, предлагающий `getTexture()` (`ViewportFrame` отдаёт 3D-рендер, который рисует, так что меш может показывать другой мир) или объект текстуры. `filter_nearest` / `filter_linear` после двоеточия выбирают фильтр сэмплера для путей; `repeat_enable` (по умолчанию) и `repeat_disable` выбирают заворачивание (`repeat_disable` растягивает крайний пиксель). Пока у узла нет текстуры, ничего не отправляется.
* Один файл могут использовать несколько узлов: каждое использование получает свои uniform и вспомогательные функции, поэтому наложенные шейдеры никогда не сталкиваются по именам.
* GLSL ES запрещает инициализаторы uniform; Katsa удаляет `= default` из скомпилированного текста на каждой цели.

### Включения (include)

`#include "./file.glsl"` (относительно включающего файла) или `#include "scene://shaders/x.glsl"` (путь
проекта). Включения вкладываются, циклы отклоняются, а ошибки компиляции указывают на файл и строку, которые
были написаны, а не на собранный текст.

### Режимы рендера

`spatial`: `unshaded` (без освещения, без цикла света), `cull_disabled`, `cull_front`, `cull_back`,
`blend_mix` (по умолчанию), `blend_add`, `blend_mul`, `depth_draw_never`, `shadows_disabled`. Режимы
смешивания рисуют объект в прозрачном проходе; `depth_draw_never` пропускает запись глубины.

`canvas_item`: `blend_mix`, `blend_add`, `blend_mul` (принимаются; Shader2D всегда смешивает свой результат с
оригиналом через `shaderTransparency`).

## spatial

Spatial-программа — та же самая, что рисует каждый меш. Пользовательский шейдер ничего не заменяет: движок
выполняет карты поверхности, нормалей, освещение, тени, туман и тональную компрессию вокруг вашего кода.

```
vertex()  -> (rasterise) -> fragment() -> per light: light() -> fog / tone mapping
```

### vertex()

Выполняется после скиннинга и до матрицы модели, поэтому `VERTEX` локален для меша, как в Godot.

| Встроенное | Тип | Доступ | Значение |
| --- | --- | --- | --- |
| `VERTEX` | `vec3` | inout | локальная позиция |
| `NORMAL` | `vec3` | inout | локальная нормаль |
| `UV` | `vec2` | inout | текстурная координата (до преобразования UV изображения) |
| `COLOR` | `vec4` | inout | цвет вершины |
| `MODEL_MATRIX` | `mat4` | in | из локальных в мировые |
| `VIEW_MATRIX` | `mat4` | in | из мировых в вид |
| `PROJECTION_MATRIX` | `mat4` | in | из вида в клип |
| `MODELVIEW_MATRIX` | `mat4` | in | `VIEW_MATRIX * MODEL_MATRIX` |
| `TIME` | `float` | in | секунды часов мира |
| `VIEWPORT_SIZE` | `vec2` | in | размер рендера в пикселях |
| `CAMERA_POSITION` | `vec3` | in | мировая позиция камеры |
| `POSITION` | `vec4` | out | позиция в клип-пространстве; запишите её, чтобы заменить проекцию |

Если шейдер никогда не упоминает `POSITION`, движок проецирует (изменённую) вершину как обычно. Если
упоминает, `POSITION` — итоговая позиция клипа, как в Godot.

### fragment()

Выполняется после текстурирования, тонировки, альфа-теста и карт поверхности, до освещения.

| Встроенное | Тип | Доступ | Значение |
| --- | --- | --- | --- |
| `FRAGCOORD` | `vec4` | in | `gl_FragCoord` |
| `SCREEN_UV` | `vec2` | in | позиция фрагмента по вьюпорту (0..1) |
| `UV` | `vec2` | in | текстурная координата после преобразования изображения/декали |
| `UV_SCALE`, `UV_OFFSET` | `vec2` | in | преобразование UV изображения: `UV` фрагмента — это сырая UV вершинной стадии, умноженная на `UV_SCALE` плюс `UV_OFFSET`. Используйте, когда интерполируете UV сами в `vertex()` (иначе плиточный пол теряет тайлинг) |
| `COLOR` | `vec4` | in | интерполированный цвет вершины |
| `WORLD_POSITION` | `vec3` | in | мировая позиция |
| `VIEW` | `vec3` | in | единичный вектор от поверхности к камере |
| `FRONT_FACING` | `bool` | in | false на обратной стороне треугольника |
| `TIME` | `float` | in | часы мира |
| `MODULATE` | `vec4` | in | тонировка и непрозрачность узла |
| `TEXTURE` | `sampler2D` | in | изображение меша |
| `ALBEDO` | `vec3` | inout | базовый цвет (уже умножен на тонировку и цвет) |
| `ALPHA` | `float` | inout | непрозрачность; при значении не выше `alphaCutoff` пиксель отбрасывается |
| `NORMAL` | `vec3` | inout | мировая нормаль (после карты нормалей) |
| `ROUGHNESS` | `float` | inout | от 0.04 до 1 |
| `METALLIC` | `float` | inout | от 0 до 1 |
| `EMISSION` | `vec3` | inout | свет, добавляемый после освещения |
| `AO` | `float` | inout | множитель окружающего затенения |

Запись `ALPHA` (или вызов `discard`) сохраняет активным альфа-тест для иначе непрозрачных мешей. Запись
`ROUGHNESS`, `METALLIC`, `AO` или `EMISSION` включает физически основанный блик для мешей без внешнего вида
поверхности.

### light()

Когда шейдер определяет `light()`, он выполняется один раз на источник света, заменяя стандартное затенение
Ламберта + GGX. Тень, конус прожектора и спад по расстоянию уже учтены в `ATTENUATION`.

| Встроенное | Тип | Доступ | Значение |
| --- | --- | --- | --- |
| `NORMAL` | `vec3` | in | нормаль поверхности |
| `VIEW` | `vec3` | in | к камере |
| `LIGHT` | `vec3` | in | к источнику света |
| `LIGHT_COLOR` | `vec3` | in | цвет света, умноженный на интенсивность |
| `ATTENUATION` | `float` | in | конус * спад * видимость тени |
| `ALBEDO` | `vec3` | in | итоговый альбедо |
| `ROUGHNESS`, `METALLIC` | `float` | in | итоговые значения материала |
| `TIME` | `float` | in | часы мира |
| `DIFFUSE_LIGHT` | `vec3` | inout | добавьте диффузный свет; позже он умножается на `ALBEDO` |
| `SPECULAR_LIGHT` | `vec3` | inout | добавьте зеркальный свет |

Помощники GGX `materialSpecular(normal, direction, view, f0, roughness)` и `materialSpecularTerms` доступны
внутри `light()`. `unshaded` пропускает `light()`.

### Varying

`varying` передаёт данные из `vertex()` в `fragment()`. Шейдер привязки вершин PlayStation в `shaderLab`
использует два из них для аффинного наложения текстур: `uv * w` и `w` интерполируются перспективно-корректно,
а их частное в `fragment()` — экранно-линейная интерполяция `uv`.

```glsl
shader_type spatial;
uniform float snapScale : hint_range(10.0, 400.0) = 75.0;
varying vec2 affineUV;
varying float affineW;

void vertex() {
    vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
    vec2 snapped = floor(snapScale * clip.xy / clip.w) / snapScale;
    POSITION = vec4(snapped * clip.w, clip.z, clip.w);
    affineUV = UV * clip.w;
    affineW = clip.w;
}

void fragment() {
    ALBEDO = texture(TEXTURE, affineUV / affineW).rgb * MODULATE.rgb * COLOR.rgb;
}
```

### Тени

Проход глубины теней тоже выполняет пользовательский `vertex()`, поэтому смещённая геометрия отбрасывает ту
тень, которую показывает. В этом проходе `VIEW_MATRIX` и `PROJECTION_MATRIX` единичные, а `POSITION`
игнорируется, потому что проекция источника света применяется позже: смещайте через `VERTEX`, а не через
`POSITION`. Источником альфы тени остаётся стандартная альфа текстуры; изменения альфы в `fragment()` не
воспроизводятся. `shadows_disabled` убирает объект из отбрасывания теней.

### Частицы, лучи и следы

Шейдеры частиц используют тот же тип файла. Вершины приходят в мировом пространстве, поэтому `MODEL_MATRIX`
единичная, а `VERTEX` — мировая позиция угла квада. Спрайты освещаются простой моделью частиц после
`fragment()` (применяются `ALBEDO`, `ALPHA`, `EMISSION`); `light()` для них не используется.

### Наложение и границы

К одному объекту могут применяться несколько узлов Shader3D (какие — решают слои шейдеров); их функции
`vertex()`, `fragment()` и `light()` выполняются по порядку. Для шейдеров, зависящих от времени, задайте
`animated = true`. Вершинный шейдер меняет протяжённость объекта: выберите `boundsMode = 'Padding'` с
`shadowBoundsPadding` в мировых единицах, чтобы сохранить плотное отсечение, или значение по умолчанию
`Conservative`.

### Текстуры сцены

```glsl
uniform sampler2D screen_tex : hint_screen_texture;  // the opaque scene colour
uniform sampler2D depth_tex  : hint_depth_texture;   // the opaque scene depth
void fragment() { ALBEDO = texture(screen_tex, SCREEN_UV).rgb; }
```

`uniform sampler2D motion : hint_velocity_texture;` даёт покадровое движение непрозрачной сцены (читайте через
`SCREEN_UV`): `rg` — текущая uv минус uv той же точки поверхности в прошлом кадре, `b` равно 1 там, где
значение записал движущийся меш. Стеклянный или водяной меш может размазывать то, что за ним, только вдоль
реального движения: `texture(screen_tex, SCREEN_UV - texture(motion, SCREEN_UV).rg * 6.0)`. Проход
выполняется, только когда материал его просит; сам меш (прозрачный) в скорость не входит.

`linear_depth(float raw)` превращает выборку глубины в расстояние вида вдоль оси камеры
(`linear_depth(texture(depth_tex, SCREEN_UV).r)`); работает для перспективных и ортографических камер. Не
объявляйте в своём шейдере функцию с таким именем.

`SCREEN_UV` — позиция фрагмента по вьюпорту (0..1, начало слева сверху). Материал, объявляющий один из этих
сэмплеров, рисуется в прозрачном проходе, после непрозрачной сцены, а движок сам привязывает текстуры (копия
делается при первом использовании в каждом кадре, поэтому сцены без такого шейдера ничего не платят).
Сэмплер никогда не появляется в `uniforms`.

## sky

`shader_type sky;` имеет только `fragment()` и заменяет фон мира. Положите файл на узел `Shader3D` мира:
первый включённый шейдер неба рисуется вместо изображения неба (которое остаётся доступным как `SKY_COLOR`).

| Встроенное | Тип | Доступ | Значение |
| --- | --- | --- | --- |
| `EYEDIR` | `vec3` | in | единичное направление луча взгляда пикселя |
| `SCREEN_UV` | `vec2` | in | позиция по вьюпорту |
| `TIME` | `float` | in | секунды |
| `POSITION` | `vec3` | in | позиция камеры |
| `SKY_COLOR` | `vec3` | in | настроенное изображение неба и тонировка |
| `COLOR` | `vec3` | inout | цвет пикселя |

```glsl
shader_type sky;
uniform vec3 horizon : source_color = vec3(1.0, 0.5, 0.25);
void fragment() {
    COLOR = mix(horizon, SKY_COLOR, smoothstep(0.0, 0.4, clamp(EYEDIR.y, 0.0, 1.0)));
}
```

## fog

`shader_type fog;` имеет только `fragment()` и выполняется для каждой выборки трассировки лучей объёмного
тумана (включите `Environment.fog.volumetric`). Используется первый включённый шейдер тумана на узле
`Shader3D`.

| Встроенное | Тип | Доступ | Значение |
| --- | --- | --- | --- |
| `WORLD_POSITION` | `vec3` | in | позиция выборки |
| `CAMERA_POSITION`, `EYEDIR` | `vec3` | in | начало и направление луча |
| `DISTANCE` | `float` | in | расстояние вдоль луча |
| `TIME` | `float` | in | секунды |
| `DENSITY` | `float` | inout | плотность тумана в выборке (начинается со значения Environment) |
| `ALBEDO` | `vec3` | inout | цвет тумана |
| `EMISSION` | `vec3` | inout | свет, излучаемый туманом |

Конвейеры мешей игнорируют файлы sky и fog; файл sky нельзя использовать как шейдер меша.

## canvas_item

Шейдеры `shader_type canvas_item` работают над областью Shader2D.

| Встроенное | Тип | Доступ | Значение |
| --- | --- | --- | --- |
| `COLOR` | `vec4` | inout | начинается как тексель, умноженный на цвет вершины; запишите результат |
| `UV` | `vec2` | in | текстурная координата по всему исходному холсту |
| `REGION_UV` | `vec2` | in | 0..1 внутри прямоугольника узла |
| `REGION_ORIGIN`, `REGION_SIZE` | `vec2` | in | прямоугольник в исходных пикселях |
| `CANVAS_SIZE` | `vec2` | in | размер исходного холста в пикселях |
| `SCREEN_PIXEL` | `vec2` | in | позиция физического пикселя |
| `VERTEX_COLOR` | `vec4` | in | цвет отрисовки |
| `FRAGCOORD` | `vec4` | in | `gl_FragCoord` |
| `TIME` | `float` | in | часы UI |
| `TEXTURE` | `sampler2D` | in | обрабатываемый снимок |

`uniform sampler2D name : hint_screen_texture;` даёт тот же снимок, что и `TEXTURE`, под вашим именем
(выбирайте через `UV`). `hint_depth_texture` даёт непрозрачную глубину 3D-рендера под интерфейсом (читайте
через `linear_depth(texture(d, UV).r)`); нужен слой Shader2D, взаимодействующий с `Default3D`, иначе глубина
читается как далёкая (1.0).

### Видеть только некоторые 3D-слои (`viewLayers`)

`hint_screen_texture` показывает весь 3D-рендер. Чтобы увидеть лишь часть, задайте Shader2D список
`viewLayers` (строка через запятую или таблица из кода) имён групп слоёв и прочитайте результат двумя другими
подсказками:

```lua
world.layerGroups:add('Enemies')
for _, enemy in ipairs(enemies) do
    enemy.layerGroup = 'Enemies' -- every Node3D carries a layerGroup
end
ui:create('Shader2D', {
    shaderPath = 'scene://shaders/outline.glsl',
    viewLayers = 'Enemies',
})
```

```glsl
uniform sampler2D layer : hint_layer_texture;       // colour of only those groups, alpha 0 elsewhere
uniform sampler2D layer_depth : hint_layer_depth_texture; // their opaque depth
```

Это рецепт Godot с камерой с `cull_mask` в SubViewport: движок рендерит 3D-сцену второй раз с основной
камерой, суженной до этих групп. Проход идёт с половиной основного `renderDensity` (не менее 0.5), не рисует
небо, гизмо, постэффекты, интерфейс, прозрачные объекты и частицы (они остаются в основном проходе) и читает
основной атлас теней. Шейдеры с одинаковыми группами делят один проход; проход делается раз в кадр и только
когда шейдер объявляет одну из двух подсказок и называет группы. Он всё же оплачивает вторую отправку сцены,
так что следите за числом различных наборов групп. Как и другие подсказки сцены, ему нужен слой Shader2D,
взаимодействующий с `Default3D`; иначе обе текстуры пусты (прозрачные, далёкие). Сцена stareShooter это
показывает: F9 обводит персонажа (`assets/shaders/outline.glsl` сцены `stareShooter`).

Ещё две опциональные подсказки делают возможными временные эффекты (ни одна ничего не стоит, пока шейдер её не
объявит):

- `uniform sampler2D previous : hint_history_texture;` — собственный результат этого шейдера из предыдущего кадра (первый кадр видит необработанную картинку). Выбирайте через `UV`; обратная связь даёт следы, сглаживание или datamosh.
- `uniform sampler2D motion : hint_velocity_texture;` — покадровое движение 3D-рендера: `rg` — текущая uv минус uv, которую та же точка поверхности имела в прошлом кадре, так что `texture(history, UV - motion.rg)` берёт то место, откуда пришёл пиксель; `b` равно 1 там, где значение записал движущийся меш (0 при движении только камеры). Как и глубине, ему нужен слой, взаимодействующий с `Default3D`; иначе значение нулевое. Скинированные меши используют свою предыдущую палитру костей. Не охвачено: вершины, смещаемые пользовательским шейдером, blend shapes, частицы и прозрачные меши.

`Datamosh` из `stareShooter` (F7) использует обе.

`vertex()` получает `VERTEX` (экранные пиксели), `UV`, `COLOR`, `CANVAS_VERTEX`, `TIME`. `shaderTransparency`
смешивает результат с нетронутым пикселем после `fragment()`.

```glsl
shader_type canvas_item;
uniform float pixelSize : hint_range(1.0, 64.0) = 8.0;

void fragment() {
    float block = max(1.0, pixelSize);
    vec2 localPixel = UV * CANVAS_SIZE - REGION_ORIGIN;
    vec2 center = (floor(localPixel / block) + 0.5) * block;
    center = clamp(center, vec2(0.5), max(vec2(0.5), REGION_SIZE - vec2(0.5)));
    COLOR = texture(TEXTURE, (REGION_ORIGIN + center) / CANVAS_SIZE) * VERTEX_COLOR;
}
```

## Слои шейдеров

```lua
world.shaderLayers:add('Static', 10)
world.shaderLayers:add('Pixel', 20)
world.shaderLayers:setInteracts('Pixel', 'Default3D', false)
```

Слои шейдеров работают как группы слоёв: одна симметричная матрица взаимодействий. Каждый мир начинается с
`Default2D` (узлы Shader2D) и `Default3D` (узлы Shader3D и 3D-рендер); сначала они не взаимодействуют. Новые
слои взаимодействуют с каждым существующим. Приоритет (слои Default 0, пользовательские положительные)
упорядочивает эффекты. Два включённых эффекта, чьи слои не взаимодействуют, не могут сочетаться на одном
объекте или области: побеждает эффект с большим приоритетом, а меньший подавляется, пока не будет отключён.
Кнопка Shaders в Workspace открывает редактор матрицы (добавление, переименование, удаление, приоритет,
таблица или список). `Shader2D` также видит 3D-рендер под собой (фон, `hint_screen_texture`,
`hint_depth_texture`), когда его слой взаимодействует с `Default3D` или со слоем включённого `Shader3D`; он
всегда получает весь 3D-рендер, а не только те части, на которые влияет конкретный слой. Видимость
камеры/объектов и группы столкновений физики остаются отдельными системами.

## Shader2D

```lua
local tv = ui:create('Shader2D', {
    position = { 0, 300, 0, 100 },
    size = { 0, 400, 0, 250 },
    zIndex = 10,
    shaderLayer = 'Static',
    shaderPath = 'scene://shaders/tvStatic.glsl',
    backgroundTransparency = 1,
    shaderTransparency = 0.25,
    uniforms = { noiseStrength = 0.2 },
}, ui.content)
local preview = ui:create('ViewportFrame', { size = { 1, 0, 1, 0 } }, tv)
```

Фон Frame и его потомки рисуются как обычно, затем его эффект обрабатывает только его прямоугольник по
снимку нижележащего содержимого. Более поздний/верхний экранный UI остаётся незатронутым. ZIndex задаёт порядок
экранной композиции; приоритет и порядок слоя шейдера разрешают равенство между соседями Shader2D при
одинаковом ZIndex. Существующие иерархия/непрозрачность/отсечение CanvasGroup сохраняются, а не сплющиваются
глобально. Эффекты, которые должны упорядочиваться только слоями шейдеров, помещайте на тот же ZIndex и
родитель UI. Потомки включаются независимо от их локального порядка среди детей.

### Область действия: по умолчанию 2D, 3D по запросу

Shader2D обрабатывает только пиксели интерфейса, если его слой не взаимодействует с `Default3D`. Тогда 3D-рендер
под ним (мир за UI или фон UI владельца ViewportFrame) входит в снимок, который читает эффект, а обработанный
результат заменяет область, включая 3D-пиксели. Полноэкранным фильтрам над игровым видом (ретро-экран Stare
Shooter, размытие скорости платформера) давайте собственный слой, например `Screen`, который по умолчанию
взаимодействует с Default3D, либо включите флажок `Default2D`/`Default3D`, чтобы каждый эффект Default2D
обрабатывал 3D. Старого свойства узла `affects3D` больше нет.

BackgroundTransparency управляет только фоном. ShaderTransparency=0 применяет эффект полностью; 1 его
обходит. Промежуточные значения смешивают исходный и обработанный премультиплицированный RGBA. Enabled=false
обходит эффект и сохраняет семантику видимости Frame. Рендеринг ViewportFrame обрабатывается как содержимое
изображения вместе с его внутренним UI. Переиспользуются два холста уровня владельца. Синхронное чтение
фреймбуфера не используется. Вложенное скруглённое отсечение остаётся на трафарете; подавление использует
прямоугольное исключение.

## Область действия Shader3D

Shader3D принадлежит только пространству World3D: создание под узлом UI или World2D отклоняется («use
Shader2D in interface hierarchies»), и у него должен быть предок World3D. Shader3D — это организационная
Folder плюс модификатор материала. `world:create` без явного родителя помещает его прямо под World3D. Как
прямой потомок World3D он влияет на 3D-объекты рендера этого мира. Внутри Folder/Mesh он влияет на поддерево
этого родителя, включая собственных потомков. Он никогда не достигает World2D, содержимого Billboard/SurfaceUI
или независимого мира вьюпорта. Область следует живой иерархии родителей. Меши, декали и геометрия частиц
используют один и тот же резолвер.

```lua
local group = world:create('Folder', { name = 'EffectGroup' })
world:create('Shader3D', {
    shaderPath = 'scene://shaders/wave3D.glsl',
    shaderLayer = 'Static',
    animated = true,
    uniforms = { waveAmplitude = 0.1, glowColor = { 0.1, 0.7, 1 } },
}, group)
world:create('Mesh3D', { texture = 'bricks' }, group)
```

`Environment.systemLayers` сопоставляет освещение, тени, туман и toneMapping с именованными слоями (изначально
Default). Активные более высокие слои Shader3D могут подавлять их выборку/вычисление на затронутых мешах. Это
не меняет порядок генерации карт теней, проходов глубины или зависимостей непрозрачного/прозрачного. Карты
по-прежнему могут обслуживать другие объекты. Кэшированные стеки освобождаются вместе с областью ресурсов мира.

## Теги шейдеров

Пометьте `Shader3D` или `Shader2D` тегом `#shader-<group>`, и он действует только на узлы с тем же тегом **и
на их потомков**, где бы они ни были в дереве. `#noshader-<group>` на узле выключает группу для этого узла и
его поддерева.

```lua
local glow = scene.world:create('Shader3D', { shaderPath = 'shared://shaders/glow.glsl' })
glow:addTag('#shader-glow')
model:addTag('#shader-glow')                  -- the whole model glows
eyes:addTag('#noshader-glow')                 -- ... except the eyes and what is inside them
model:setAttribute('shaderDepth.glow', 2)     -- only two levels below the model
model:removeTag('#shader-glow')               -- unbinds it again
```

**Уровни.** Охват считается в уровнях дерева, помеченный узел — уровень 0. Как далеко достигает тег включения —
атрибут узла `shaderDepth.<group>`, иначе всё поддерево. Как далеко достигает исключение — атрибут узла
`noShaderDepth.<group>`, иначе всё поддерево. `-1` (или отсутствие значения) всегда означает «без ограничения».

**Какой тег решает.** Для объекта решает ближайший предок (сам объект считается), чей тег до него *достаёт*. На
одном узле исключение сильнее включения.

| Теги на узле `R` | Уровень 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| `#shader-fx` | да | да | да | да | да |
| `#shader-fx`, `shaderDepth.fx = 1` | да | да | нет | нет | нет |
| `#shader-fx` + `#noshader-fx` (без глубин) | нет | нет | нет | нет | нет |
| `#shader-fx` глубина 3 + `#noshader-fx` глубина 1 | нет | нет | да | да | нет |

Тег `#shader-` ниже исключения снова включает группу для собственного поддерева.

- Шейдеры одной группы накладываются по приоритету своих слоёв; слои шейдеров и матрица взаимодействий применяются как обычно, в 2D и 3D.
- Шейдер без тега `#shader-` сохраняет область поддерева.
- Шейдер привязывает только узлы своего рода мира; группы 2D и 3D никогда не смешиваются.
- Шейдеры Environment, неба и тумана тегами не привязываются.
- 2D: постэффект фильтрует прямоугольник самого внешнего достигнутого `UINode`, поэтому его потомки находятся внутри и глубина не может их разделить; `#noshader-` вырезает прямоугольник исключённого узла.
- Инспектор редактирует теги в обычной строке `tags` (тег с `#` должен выглядеть как `#shader-<group>` или `#noshader-<group>`), атрибуты глубины — в разделе Attributes.
- Атрибут глубины без соответствующего тега ничего не делает.

## Ошибки

<details><summary>Сообщения об ошибках и как о них сообщается</summary><br>

Шейдер, который не разбирается или не компилируется, вызывает ошибку, называющую файл и строку, которые вы
написали:

```
scene://shaders/wave.glsl:7: 'ALBEDOO' : undeclared identifier
```

Неизвестный `shader_type`, неподдерживаемый `render_mode`, входные функции, которых нет у этого типа, и
uniform, заданные узлом, но не объявленные файлом, — тоже ошибки.

</details>

## Как движок строит программы

<details><summary>Построение программ, кэширование и система включений</summary><br>

Этот раздел — для работы над движком; авторы шейдеров могут на этом остановиться.

```
source/engine/graphics/shaders/
    composer/      tokens.lua parser.lua builtins.lua source.lua init.lua
    programs.lua   compile(template, options) -> native shader + program metadata
assets/shaders/engine/
    world.glsl     spatial template (vertex, fragment, light)
    shadow.glsl depthPrepass.glsl wireframe.glsl sky.glsl surfaceBlend.glsl ...
    canvas/item.glsl      canvas_item template
    chunks/        mesh (skin, instancing), pbr, surface (maps), lighting (light loop),
                   shadowSampling, fog, depth (post depth helpers)
    post/          full-screen passes (glow, ssao, dof, fxaa, volumetric fog, finish ...)
    particles/     sprite.glsl (particle, beam, trail template), sprite2d.glsl
```

* **Шаблоны** — GLSL диалекта (`vec4 position(...)`, `vec4 effect(...)`, `attribute`, `varying`, `extern`, `#ifdef STAGE_VERTEX` / `STAGE_PIXEL`), переводимый для GLSL 330 core и GLSL ES 300 модулем `source/katsa/graphics/shader/shaderTranslator.lua`.
* **Директивы композитора** в шаблонах: `#include "path"`, `#specialize <type> <name>` (`uniform` в общей программе, `const`, когда в `options.constants` есть значение: так варианты отбрасывают неиспользуемые ветки и uniform) и `#user_code` (uniform, помощники и обёрнутые точки входа пользовательских шейдеров).
* **Флаги** — это `#define` из `options.defines` (`KATSA_SOLID`, `KATSA_EARLY_DEPTH`, `KATSA_LIGHT_MASK`, `KATSA_NO_DIRECTIONAL`, `KATSA_SHADOW_STANDARD`, `KATSA_SHADOW_SAMPLES`) плюс флаги, которые композитор выводит из пользовательских шейдеров (`KATSA_USER_VERTEX/FRAGMENT/LIGHT`, `KATSA_USER_POSITION`, `KATSA_USER_ALPHA`, `KATSA_USER_PBR`, `KATSA_USER_UNSHADED`). Шаблоны используют их через `#ifdef`.
* **Входные функции** становятся настоящими функциями GLSL, параметры которых — встроенные переменные (`builtins.lua` — контракт; держите это руководство в соответствии с ним). Шаблон объявляет локальные переменные с этими именами и вызывает макрос-обёртку, например `KATSA_USER_FRAGMENT;`.
* **Пользовательские идентификаторы** получают префикс `s<index>_` на экземпляр шейдера. Метаданные uniform (значения по умолчанию, подсказки) остаются в Lua; `program.uniforms[compiled] = { shader, name }` отображает скомпилированные имена обратно в uniform узлов.
* **Варианты**: `pipeline/shaderVariants.lua` выбирает константы и флаги на отрисовку; `materials/material.lua` строит основную и теневую программы стека пользовательских шейдеров.
* Добавление встроенного: правьте `builtins.lua`, объявите локальную переменную в каждом шаблоне, выполняющем эту точку входа, задокументируйте выше и добавьте случай в `validation/tests/versions/v108_8/shaderPrograms.lua`.
* `validation/tests/katsa/shaderCompile.lua` компилирует каждый шейдер движка в нескольких вариантах и каждый пользовательский шейдер, найденный в `game` и фикстурах тестов, с каждым шаблоном его типа, на десктопе и ES.

</details>
