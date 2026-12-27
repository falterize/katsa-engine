# Camera2D

*Класс узла*

Глаз `World2D`. Мир рисуется через его `currentCamera`; пространственные узлы двигаются вместе с камерой, экранные виджеты — нет.

```lua
-- example
local player = ui:create('Body2D', { position = { 100, 50 } })
local camera = ui:create('Camera2D', {
    followTarget = player,
    offset = { 0, 120 },
    zoom = 1.5,
})
ui.currentCamera = camera
```

`followTarget` заставляет камеру смотреть на узел; `offset` сдвигает точку взгляда (единицы мира). `zoom` увеличивает картинку; `referenceHeight` — высота в пикселях, соответствующая зуму 1. Сглаживания у камеры нет: она точно следует интерполированной позе цели. Переводят `camera:worldToScreen(x, y)` и `camera:screenToWorld(x, y)`.

<!-- generated:begin -->
Цепочка базовых классов: Node2D → Node

## Свойства (14)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | number | 0 | — | — |  |  | Поворот в градусах. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| zoom | number | 1 | 0.001 | — |  |  | Коэффициент зума, 1 — без зума. |
| followTarget | nil | — | — | — |  |  | Узел, за которым следует камера. |
| fov | number | 60 | 1 | 179 |  |  | Поле зрения в градусах. |
| referenceHeight | number | 720 | 1 | — |  |  | Высота в пикселях, соответствующая зуму 1. |
| drawDistance | number | 100000 | 0 | — |  |  | Наибольшее расстояние от камеры, которое рисуется. |
| offset | table | {0, 0} | — | — |  |  | Прибавляется к позиции цели в мировых единицах {x, y}: камера смотрит с такого смещения от цели (или от собственной позиции без цели). |

## Собственные методы

- `apply` — source/engine/nodes/spatial/camera2D.lua:123
- `getFocalLength` — source/engine/nodes/spatial/camera2D.lua:97
- `getVisibleSize` — source/engine/nodes/spatial/camera2D.lua:116
- `initialize` — source/engine/nodes/spatial/camera2D.lua:18
- `mount` — source/engine/nodes/spatial/camera2D.lua:27
- `project` — source/engine/nodes/spatial/camera2D.lua:152
- `projectionScale` — source/engine/nodes/spatial/camera2D.lua:64
- `screenToWorld` — source/engine/nodes/spatial/camera2D.lua:134
- `setFocalLength` — source/engine/nodes/spatial/camera2D.lua:102
- `unproject` — source/engine/nodes/spatial/camera2D.lua:159
- `updateFollow` — source/engine/nodes/spatial/camera2D.lua:42
- `worldToScreen` — source/engine/nodes/spatial/camera2D.lua:143
<!-- generated:end -->
