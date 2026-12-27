# Примеры

Небольшие готовые шейдеры для копирования. Каждый — целый файл: сохраните его, укажите на него
узлу и меняйте числа. Каждый пример на этой странице компилируется тестами движка.

**Вы узнаете**

- частые эффекты поверхностей: окраска, свечение краёв, растворение, волны, мультяшный свет,
- частые экранные эффекты: серый экран, виньетка, пикселизация, хроматическое смещение,
- вычисляемое небо и туман нужной формы.

## Поверхности (spatial, Shader3D) { #surfaces-spatial-shader3d }

### Вспышка при попадании

Белая вспышка, которой управляет Lua: при попадании ставьте `flash` в 1 и давайте ей вернуться к 0.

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

### Свечение краёв

Края, повёрнутые от камеры, светятся: силовое поле, выбранный юнит.

```glsl
shader_type spatial;

uniform vec3 rim : source_color = vec3(0.3, 0.8, 1.0);
uniform float power : hint_range(0.5, 8.0) = 3.0;

void fragment() {
    float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
    EMISSION += rim * pow(edge, power);
}
```

### Растворение

Поверхность сгорает по текстуре шума. `discard` отбрасывает пиксели ниже порога.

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

### Развевающийся флаг

Двигает вершины в `vertex()`. Шейдер читает `TIME`, поэтому узел `animated`; он двигает вершины,
поэтому запас сообщает отсечению, насколько далеко.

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

### Мультяшный свет

`light()` заменяет модель освещения: здесь свет тремя жёсткими полосами.

```glsl
shader_type spatial;

uniform float bands = 3.0;

void light() {
    float diffuse = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
    float stepped = floor(diffuse * bands + 0.5) / bands;
    DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * stepped;
}
```

### Цвета по высоте

Varying переносит мировую высоту из `vertex()` во `fragment()`: трава внизу, снег наверху.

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

### Текущая лава

`UV`, сдвигаемые `TIME`, — неосвещённая светящаяся поверхность.

```glsl
shader_type spatial;
render_mode unshaded;

uniform vec2 flow = vec2(0.05, 0.02);

void fragment() {
    vec3 lava = texture(TEXTURE, UV + flow * TIME).rgb;
    ALBEDO = lava * 1.5;
}
```

## Экран и интерфейс (canvas_item, Shader2D) { #screen-and-interface-canvas_item-shader2d }

`Shader2D` обрабатывает своего родителя. Для полноэкранного эффекта поверх 3D-кадра поставьте его
на `World2D` и дайте ему слой, который достаёт до 3D
([Экран, глубина и другие текстуры движка](04-engine-textures.md#in-a-shader2d-what-is-under-the-effect)):

```lua
-- fragment
world.shaderLayers:add('Screen', 10)
ui:create('Shader2D', {
    shaderPath = 'scene://shaders/vignette.glsl',
    shaderLayer = 'Screen',
}, ui)
```

Те же файлы работают на любом узле интерфейса: под `Frame` виньетка затемняет углы этого фрейма.

### Виньетка

Тёмные углы. `UV` идёт от 0 до 1 внутри родителя, поэтому эффект подходит под любой размер.

```glsl
shader_type canvas_item;

uniform float strength : hint_range(0.0, 1.0) = 0.6;

void fragment() {
    float d = distance(UV, vec2(0.5));
    COLOR.rgb *= 1.0 - smoothstep(0.3, 0.8, d) * strength;
}
```

### Пикселизация

Привязывает каждый пиксель к сетке шагом `size` пикселей интерфейса внутри родителя.

```glsl
shader_type canvas_item;

uniform float size = 6.0;

void fragment() {
    vec2 pixel = floor(UV * REGION_SIZE / size) * size + size * 0.5;
    COLOR = texture(TEXTURE, (REGION_ORIGIN + pixel) * SCREEN_PIXEL_SIZE);
}
```

### Хроматическое смещение

Красный и синий читаются на несколько пикселей в стороны: эффект попадания или сбоя.

```glsl
shader_type canvas_item;

uniform float offset = 3.0;

void fragment() {
    vec2 d = vec2(offset, 0.0) * SCREEN_PIXEL_SIZE;
    COLOR.r = texture(TEXTURE, SCREEN_UV + d).r;
    COLOR.b = texture(TEXTURE, SCREEN_UV - d).b;
}
```

### Пульс урона

Красный край, который пульсирует, пока `hurt` больше 0; оставьте шейдер включённым и управляйте
uniform.

```glsl
shader_type canvas_item;

uniform float hurt : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    float edge = smoothstep(0.35, 0.75, distance(UV, vec2(0.5)));
    float pulse = 0.75 + 0.25 * sin(TIME * 8.0);
    COLOR.rgb = mix(COLOR.rgb, vec3(0.8, 0.0, 0.0), edge * hurt * pulse);
}
```

### Матовое стекло

На пустой прозрачной панели: размывает то, что за панелью (`hint_screen_texture`, картинка под
родителем), сохраняет скруглённые углы панели и рисует её собственных детей чёткими поверх
(`COLOR`, картинка родителя).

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

Стекло остаётся внутри углов панели: там у панели нет пикселей, и результат обрезается по её форме.

## Небо и туман (Shader3D в мире)

### Градиентное небо { #gradient-sky }

Вычисляемое небо: градиент по высоте направления взгляда и диск солнца.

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

### Туман в низинах

Туман, который лежит в низинах: плотный ниже `top`, чистый выше, медленно дрейфует.

```glsl
shader_type fog;

uniform float top = 3.0;

void fragment() {
    float low = 1.0 - smoothstep(0.0, top, WORLD_POSITION.y);
    float drift = 0.75 + 0.25 * sin(WORLD_POSITION.x * 0.2 + TIME * 0.3);
    DENSITY *= low * drift * 3.0;
}
```

Шейдер тумана выполняется внутри объёмного тумана: включите его в окружении (`fog.enabled = true`,
`fog.volumetric = true`).

**Дальше:** [Переход с других движков](07-from-other-engines.md).
