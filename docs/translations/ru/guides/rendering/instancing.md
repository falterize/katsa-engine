# Инстансинг

Инстансинг рисует много копий одного меша одним вызовом GPU. В Katsa два уровня: рендерер сам группирует
одинаковые узлы `Mesh3D`, а `katsa.graphics.drawInstanced` рисует меш несколько раз для вашего собственного
кода рендера.

<!-- diagram:instancing -->
<p align="center"><picture>
<source media="(prefers-color-scheme: dark)" srcset="../../images/diagrams/instancing-dark.png">
<img alt="Four different meshes need four draw calls; four identical meshes with different matrices are drawn by one drawInstanced call." src="../../images/diagrams/instancing-light.png" width="900">
</picture></p>
<!-- /diagram:instancing -->

## Автоматический инстансинг Mesh3D

Ничего включать не нужно. Рендерер берёт видимые непрозрачные узлы `Mesh3D` кадра и помещает узлы, которые
рисовались бы одинаково, в одну группу. Группа — это один инстансированный вызов отрисовки. Проход теней
группирует свои отбрасывающие объекты так же. Каждый узел по-прежнему отсекается сам по себе: узел вне вида
в группу не входит.

### Как это работает

1. Для каждого узла рендерер ищет существующую группу, чей первый узел (образец) ему равен (`same` в `source/engine/graphics/pipeline/batches.lua`). Он присоединяется к первому совпадению, иначе начинает новую группу.
2. Для каждой группы он заполняет небольшой вспомогательный меш с одной вершиной на узел. Вершина хранит матрицу модели узла (`instanceRow1` – `instanceRow4`), его нормальную матрицу и маску света.
3. Вспомогательный меш присоединяется к общей геометрии как атрибуты `perinstance`, группа рисуется одним `drawInstanced(geometry, nodeCount)`, а атрибуты отсоединяются.

Шейдеры движка читают матрицу из этих атрибутов, а не из uniform на вызов, поэтому каждый узел сохраняет своё
место в мире, а вся группа стоит один вызов.

### Что может отличаться у узлов одной группы

Эти значения хранятся для каждого узла, поэтому никогда не разбивают группу:

- `position`, `rotation`, `scale` и `size` (все попадают в матрицу модели);
- нормальная матрица и маска света, идущие вместе с матрицей.

### Что должно совпадать

Два узла делят группу только когда равен каждый пункт ниже:

| Группа | Сравниваемые значения |
| --- | --- |
| Меш и текстура | меш, нарисованный в этом кадре (уровень LOD или часть модели), `geometry`, `image` |
| Материал | разрешённый материал, `color` (все четыре канала), `alphaCutoff`, `doubleSided`, `receiveShadow` |
| Непрозрачность | непрозрачность рендера (`transparency`) |
| Поверхность | `surfaceAppearance`: совместимые скалярные и векторные настройки, равные текстуры |
| Атлас и тайлинг | `imageMode`, `atlasFrame`, `atlasGrid`, `textureSize`, `textureOffset`, `tileSize`, `tileOffset` |
| Освещение | набор источников света, влияющих на узел |
| Переключатели эффектов | `lighting`, `shadows`, `fog`, `toneMapping`: все одинаково включены или выключены |

Узел со скелетом (`skin`) равен только самому себе, поэтому всегда сидит в собственной группе.

### Цена каждого различия

Измерено на 21 кубе в одном мире (`--test-v109.instancing`):

| Сцена | Вызовы отрисовки |
| --- | --- |
| 1 куб | столько же, сколько 21 куб с разными position, `size`, `scale` и rotation |
| ещё 20 кубов с одним новым цветом | +1 |
| ещё 20 кубов, у каждого свой цвет | +20 |
| ещё 20 кубов с `transparency = 0.5` | +20 (прозрачные меши не инстансируются) |

Чтобы сцена оставалась дешёвой, давайте многим объектам один материал вместо тонировки каждого своим
`color`. Лес из одинаковых деревьев стоит один вызов; лес, где у каждого дерева слегка свой оттенок, стоит
по вызову на дерево.

Чтобы проверить сцену, читайте `katsa.graphics.getStats().drawcalls` или вызовы отрисовки в панели Stats.
Стадия профилировщика «Main submission» показывает CPU-стоимость их отправки.

## Рисование инстансов самостоятельно

`katsa.graphics.drawInstanced(mesh, count, ...)` рисует `mesh` `count` раз. Дополнительные аргументы — это
преобразование `graphics.draw` (`x, y, angle, sx, sy, ox, oy, kx, ky`). Вершинный шейдер выполняется для
каждой вершины один раз на копию. `katsa_InstanceID` — номер рисуемой копии (от 0 до `count - 1`; это
`gl_InstanceID` OpenGL). Шейдер использует его или атрибуты на инстанс, чтобы разместить каждую копию. Сам
`drawInstanced` в остальном рисует копии одинаково.

### Атрибуты на инстанс

Положите данные инстансов во второй меш с одной вершиной на инстанс, присоедините его к рисуемому мешу с шагом
`'perinstance'` и объявите то же имя как `attribute` в шейдере:

```lua
local graphics = katsa.graphics

-- The shape: two triangles that make a 6 x 6 square.
local square = graphics.newMesh({ { 'VertexPosition', 'float', 2 } }, {
    { 0, 0 }, { 6, 0 }, { 0, 6 },
    { 6, 0 }, { 0, 6 }, { 6, 6 },
}, 'triangles')

-- One vertex per instance: where its copy goes.
local offsets = graphics.newMesh({ { 'Offset', 'float', 2 } }, {
    { 2, 1 }, { 12, 1 }, { 22, 1 },
}, 'points')

local shader = graphics.newShader([[
attribute vec2 Offset;
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    return transformProjection * (vertexPosition + vec4(Offset, 0.0, 0.0));
}]])

square:attachAttribute('Offset', offsets, 'perinstance')
graphics.setShader(shader)
graphics.drawInstanced(square, 3)
graphics.setShader()
```

Обновляйте данные инстансов через `offsets:setVertices(...)`; следующая отрисовка их использует. Вызовите
`square:detachAttribute('Offset')`, когда меш снова рисуется без инстансов: присоединённый атрибут на инстанс
остаётся в силе для каждой последующей отрисовки этого меша.

`attachAttribute(name, other, step, attachName)` берёт атрибут `other` с именем `attachName` (по умолчанию
`name`). `step` — `'pervertex'` или `'perinstance'`.

### Без данных: katsa_InstanceID

Когда позиция следует из номера копии, второй меш не нужен:

```lua
local shader = graphics.newShader([[
vec4 position(mat4 transformProjection, vec4 vertexPosition) {
    float shift = float(katsa_InstanceID) * 10.0;
    return transformProjection * (vertexPosition + vec4(shift, 0.0, 0.0, 0.0));
}]])
```

### Примечания

- Шейдер — это шейдер `newShader` (функции `position` и `effect`), а не файл `Shader3D` в стиле Godot. `Shader3D` продолжает работать с автоматическим инстансингом выше.
- Отрисовка — один вызов, но вершины обрабатываются `count` раз: это окупается для многих копий небольшого меша.
- Аргументы преобразования `drawInstanced` применяются ко всем копиям одинаково.

Собственное использование движка — `source/engine/graphics/pipeline/batches.lua`: он держит один меш на группу
со строками `instanceRow1..4` (матрица модели), присоединяет его к общей геометрии, рисует и отсоединяет.

Тесты: `validation/tests/versions/v109/instancing.lua` (флаг `--test-v109.instancing`).
