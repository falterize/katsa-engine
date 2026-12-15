# Спрайты и атласы

Как нарисовать персонажа или предмет в 2D-мире и как его анимировать.

**Вы узнаете**

- про спрайт как `ImageRect` под `Node2D` или коллайдером,
- про кадры атласа,
- про манифест с именованными клипами.

## Спрайт

2D-картинка — узел интерфейса, используемый как *визуальный ребёнок* пространственного узла. Положение в мире есть у пространственного узла (`Node2D`, `Body2D`, `Collider2D`); картинка заполняет его через `size = { 1, 0, 1, 0 }`.

```lua
-- example
local hero = ui:create('Body2D', { name = 'Hero', position = { 0, 100 }, size = { 32, 48 } })
local collider = ui:create('Collider2D', { size = { 32, 48 } }, hero)
local picture = ui:create('ImageRect', {
    image = 'scene://textures/hero.png',
    size = { 1, 0, 1, 0 },
    pixelate = true,
}, collider)
```

Коллайдер — физическая часть; его дети — только картинки, и они двигаются и поворачиваются вместе с ним. Спрайт, который **не** физический, кладут под `Node2D`. Ось Y у узла направлена вверх, и картинка следует за ней. У картинок обычный `zIndex`; используйте его для порядка «что перед чем» (игрок поверх земли).

## Кадры атласа

Лист спрайтов — одно изображение из равных ячеек. Используйте режим `Atlas` и выбирайте ячейку через `atlasFrame` (счёт с 0, слева направо, затем вниз):

```lua
-- example
local sprite = ui:create('ImageRect', {
    image = 'scene://textures/hero-sheet.png',
    imageMode = 'Atlas',
    atlasGrid = { 4, 2 },       -- 4 столбца, 2 строки
    atlasFrame = 0,
    pixelate = true,
    size = { 0, 32, 0, 48 },
}, ui.content)
sprite.atlasFrame = 1
```

Смена `atlasFrame` в вашем коде — простейшая анимация: двигайте её по времени в `update`. Для многих клипов используйте манифест.

## Манифест анимации

XML-файл описывает лист и его именованные клипы. Пиксели остаются в PNG.

```xml
<flipbook version="1" image="hero-sheet.png" columns="4" rows="2" pixelate="true" initial="Idle">
    <animation name="Idle" fps="4" loop="true">
        <frame index="0" />
        <frame index="1" />
    </animation>
    <animation name="Run" fps="10" loop="true">
        <frame index="2" />
        <frame index="3" />
        <frame index="4" />
        <frame index="3" />
    </animation>
</flipbook>
```

```lua
-- fragment
local Xml = require('source.engine.animation.clips.formats.flipbookXml')

local sprite = ui:create('ImageRect', {
    imageMode = 'XML',
    xml = 'scene://animations/hero.xml',
    size = { 1, 0, 1, 0 },
}, collider)
local playback = Xml.playback(scene.resources, sprite)
playback:play('Run')

-- каждый кадр, с дельтой 2D-мира:
playback:update(dt2D)
```

Манифест сам задаёт изображение, сетку и фильтр. Клип выбирайте из кода (`Idle`, когда стоит, `Run`, когда идёт): логика состояний остаётся в Lua, а кадры и скорости — в XML. Индексы начинаются с 0; `loop="false"` удерживает последний кадр. Читатель отвергает неизвестные теги и атрибуты, поэтому опечатка — ошибка, а не тихое бездействие, и номера кадров сверяются с настоящим изображением.

!!! note
    Лист спрайтов в режиме XML можно подменить: задайте узлу `image` с другим PNG той же раскладки (красный и синий вариант одного героя), и клипы продолжат играть.

**Дальше:** [Карты тайлов](03-tile-maps.md).
