# Экран, глубина и другие текстуры движка

Uniform, которые заполняет сам движок: картинка, нарисованная до сих пор, её глубина, её движение
и не только.

**Вы узнаете**

- как прочитать то, что за поверхностью или под эффектом,
- как превратить глубину в расстояние,
- что `Shader2D` видит из 3D-кадра.

## Объявление

Текстура движка — uniform `sampler2D` с подсказкой. Имя ваше; подсказка говорит, что движок в него
кладёт. Читайте её по `SCREEN_UV`.

```glsl
uniform sampler2D screen : hint_screen_texture;
uniform sampler2D depth : hint_depth_texture;
```

Никогда не задавайте их из Lua: движок отправляет их каждый кадр, а сцена без шейдера, который их
просит, за них ничего не платит.

| Подсказка | spatial | canvas_item | Содержит |
| --- | --- | --- | --- |
| `hint_screen_texture` | да | да | Цвет, нарисованный до сих пор. |
| `hint_depth_texture` | да | да | Глубина непрозрачного 3D-кадра (0..1; 1 — ничего). |
| `hint_velocity_texture` | да | да | Попиксельное движение 3D-кадра. |
| `hint_history_texture` | — | да | Собственный результат этого эффекта в прошлом кадре. |
| `hint_layer_texture` | — | да | Кадр только тех групп слоёв, что названы в `viewLayers`. |
| `hint_layer_depth_texture` | — | да | Глубина этого кадра. |

## В шейдере spatial

`hint_screen_texture` содержит непрозрачную сцену за поверхностью: всё, что нарисовано до
прозрачного прохода. Материал, который читает текстуру экрана, глубины или скорости, сам рисуется в
прозрачном проходе, поэтому видит то, что за ним, а не себя.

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

## Глубина и расстояние

Текстура глубины хранит нелинейное значение. `linear_depth(raw)` превращает его в расстояние вдоль
оси камеры в мировых единицах — одинаково для перспективной и ортографической камер.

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

## Скорость

`hint_velocity_texture`: `rg` — текущая `SCREEN_UV` минус `SCREEN_UV`, которая была у той же точки
поверхности в прошлом кадре, поэтому `uv - velocity.rg` — то место, откуда пришёл пиксель. `b`
равно 1, где значение записал движущийся меш, и 0, где двигалась только камера. Вершины, которые
сдвигает шейдер, blend shapes, частицы и прозрачные меши не учитываются. Используйте для размытия в
движении и шлейфов.

## В Shader2D: что под эффектом { #in-a-shader2d-what-is-under-the-effect }

`Shader2D` видит две картинки:

- `TEXTURE` (и начальный `COLOR`) — собственная картинка родителя: родитель и всё, что нарисовано
  внутри него, прозрачная вокруг них. Её читают цветокоррекция и пикселизация.
- `hint_screen_texture` — картинка под родителем: то, что нарисовано до него, и 3D-кадр, если слой
  эффекта до него достаёт. Её читает матовое стекло: пустая прозрачная панель с размытием размывает
  то, что за панелью, только внутри панели.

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

Что входит в эти картинки, зависит от **слоя шейдера** эффекта
([Слои, теги и порядок](05-layers-and-tags.md)). Если слой достаёт до 3D-кадра (взаимодействует с
`Default3D` или со слоем включённого `Shader3D`), 3D-кадр входит в картинку под родителем, а для
эффекта на `World2D` — и в его собственную картинку: цветокоррекция всего экрана, фильтр CRT,
тряска экрана. Иначе эффект видит только интерфейс, и его результат никогда не покрывает больше,
чем покрывал там интерфейс, поэтому 3D-кадр вокруг и позади интерфейса остаётся как есть.

Новый `Shader2D` находится на `Default2D`, который в начале не взаимодействует с `Default3D`,
поэтому работает с интерфейсом. Чтобы обработать весь экран, поставьте эффект на `World2D` и на
слой, который достаёт до 3D:

```lua
-- fragment
world.shaderLayers:add('Screen', 10)       -- new layers interact with every layer
ui:create('Shader2D', {
    shaderPath = 'scene://shaders/crt.glsl',
    shaderLayer = 'Screen',
}, ui)
```

или разрешите взаимодействие слоёв по умолчанию: `world.shaderLayers:setInteracts('Default2D', 'Default3D', true)`.

Эффект на `World2D` обрабатывает и интерфейс: интерфейс — это собственная картинка `World2D`, а
слой решает только, входит ли в неё 3D-рендер, а не какие пиксели родителя учитываются. Чтобы
обработать только 3D (пикселизация, размытие в движении) и оставить HUD чётким, поставьте эффект
на пустой полноэкранный фрейм под всеми виджетами и читайте картинку под ним:

```lua
-- fragment
local layer = ui:create('Frame', {
    size = { 1, 0, 1, 0 },
    backgroundTransparency = 1,
    interactable = false,
    zIndex = -10,                          -- под всеми виджетами
}, ui.content)
ui:create('Shader2D', { shaderPath = 'scene://shaders/retro.glsl', shaderLayer = 'Screen' }, layer)
-- retro.glsl читает `uniform sampler2D screen : hint_screen_texture;` — это 3D-рендер.
```

`hint_depth_texture` и `hint_velocity_texture` в `Shader2D` следуют тому же правилу: если слой не
достаёт до 3D, они читаются как «бесконечно далеко» и «нет движения». Картинка под родителем
строится только для шейдеров, которые объявляют `hint_screen_texture`.

## История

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

Первый кадр видит необработанную картинку. Читайте её по `SCREEN_UV`, как экран.

## Кадры слоёв

`Shader2D` с `viewLayers = 'Enemies, Pickups'` получает в `hint_layer_texture` кадр только этих
групп слоёв (альфа 1 там, где нарисован один из их объектов), а их глубину — в
`hint_layer_depth_texture`. Так рисуют контуры или силуэты сквозь стены только для некоторых
объектов. Проход использует основную камеру в половинном разрешении, не рисует небо, прозрачные
объекты и постэффекты, а два эффекта с одинаковыми группами делят один проход.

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

**Дальше:** [Слои, теги и порядок](05-layers-and-tags.md).
