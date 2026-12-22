# Mesh3D

*Класс узла*

Рисует встроенную фигуру или импортированную геометрию в `World3D`. Меш — это только картинка: он не
сталкивается и не падает. Чтобы он стал твёрдым, положите его под `Body3D` с `Collider3D`.

```lua
-- example
local crate = world:create('Mesh3D', {
    shape = 'Box',
    size = { 2, 1, 1 },
    position = { 0, 0.5, 0 },
    color = { 0.8, 0.5, 0.2 },
    castShadow = true,
})
crate.rotation = { 0, 45, 0 }
```

`size` — размер геометрии, `scale` масштабирует всю ветку. При `lightInfluence = 0` меш рисуется своим цветом, без
света и тумана.

`size` у круглых форм значит то же, что у `Collider3D`: `Sphere` имеет ширину `size[1]`, а `Capsule` — ширину
`size[1]` и **полную** высоту `size[2]` с круглыми концами при любой высоте, поэтому `{ 0.8, 1.8, 0.8 }` — человек
ростом 1,8 м, совпадающий с коллайдером такого же размера.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (28)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| transparency | number | 0 | — | — |  |  | 0 — непрозрачно, 1 — невидимо. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector3(1, 1, 1) | — | — |  |  | Масштаб по каждой оси. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| shape | string | 'Box' | — | — | Box, Sphere, Capsule, Plane, Quad |  | Встроенная геометрия: Box, Sphere, Capsule, Plane или Quad. Игнорируется, если задана `geometry`. |
| maxDistance | number | 0 | 0 | — |  |  | Расстояние отсечения от камеры в мировых единицах; 0 отключает. |
| geometry | table | {…} | — | — |  |  | Форма или источник геометрии меша. |
| size | userdata | Vector3(1, 1, 1) | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| color | userdata | {1, 1, 1} | — | — |  |  | Цвет узла. |
| lightInfluence | number | 1 | 0 | 1 |  |  | 0: без освещения, узел показывает свой цвет и игнорирует свет, тени, туман и тональную компрессию. 1: полностью освещён сценой. Промежуточные значения смешивают оба. |
| castShadow | boolean | true | — | — |  |  | Записывает этот узел в карты теней как геометрию с альфа-тестом. |
| receiveShadow | boolean | true | — | — |  |  | Тени от других объектов затемняют этот узел. Видно, только когда узел освещён (см. его настройки света). |
| shadowGroup | string | 'Default' | — | — | Default, Player, SceneCamera | function | Группа слоёв, определяющая, в какие источники света узел отбрасывает тень и от каких принимает. |
| doubleSided | boolean | false | — | — |  |  | Рисовать обе стороны каждого треугольника. |
| alphaCutoff | nil | — | — | — |  |  | Пиксели с альфой ниже этого значения отбрасываются. |
| onTop | nil | — | — | — |  |  | Рисовать поверх остальной сцены. |
| zIndex | nil | — | — | — |  |  | Порядок отрисовки среди соседей; больший рисуется сверху. |
| shadowBoundsPadding | nil | — | — | — |  |  | Дополнительное место вокруг границ теней. |
| bonePaletteLimit | number | 32 | 1 | 32 |  |  | Запрошенное число костей на отрисовку (1..32). Треугольники сохраняют все нужные суставы; меньшие палитры могут добавить отрисовки. |
| effectiveBonePaletteLimit | number | 0 | — | — |  |  | Наибольшая используемая палитра; может превысить запрос, чтобы сохранить неделимый треугольник. |
| maxBoneInfluences | number | 8 | 1 | 8 |  |  | Сильнейшие веса, сохраняемые на вершину (1..8), затем нормализуются. Импортированные данные остаются нетронутыми. |
| skinDrawCount | number | 0 | — | — |  |  | Рисовать части после применения лимитов скина. |

## Собственные методы

- `findBlendShapeByName` — source/engine/nodes/render/mesh3D.lua:70
- `getBlendShapeCount` — source/engine/nodes/render/mesh3D.lua:49
- `getBlendShapeName` — source/engine/nodes/render/mesh3D.lua:65
- `getBlendShapeValue` — source/engine/nodes/render/mesh3D.lua:75
- `getBlendShapes` — source/engine/nodes/render/mesh3D.lua:54
- `getCollisionPoints` — source/engine/nodes/render/mesh3D.lua:89
- `initialize` — source/engine/nodes/render/mesh3D.lua:27
- `mount` — source/engine/nodes/render/mesh3D.lua:36
- `setBlendShapeValue` — source/engine/nodes/render/mesh3D.lua:82
<!-- generated:end -->
