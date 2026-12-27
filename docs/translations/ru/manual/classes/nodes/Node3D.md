# Node3D

*Класс узла*

Пространственная группа для 3D: позиция, поворот и масштаб, наследуемые детьми. Основа каждого узла, имеющего место в 3D-мире.

```lua
-- fragment
local pivot = world:create('Node3D', { position = { 0, 1, 0 }, rotation = { 0, 45, 0 } })
world:create('Mesh3D', { shape = 'Box' }, pivot)
```

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (10)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| scale | userdata | Vector3(1, 1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |

## Собственные методы

- `decomposeMatrix` — source/engine/nodes/spatial/transformApi.lua:61
- `getCFrame` — source/engine/nodes/spatial/node3D.lua:332
- `getEffectiveOpacity` — source/engine/nodes/spatial/node3D.lua:55
- `getLocalMatrix` — source/engine/nodes/spatial/transformApi.lua:42
- `getLocalTransform` — source/engine/nodes/spatial/transformApi.lua:49
- `getRenderWorldCFrame` — source/engine/nodes/spatial/node3D.lua:328
- `getRenderWorldMatrix` — source/engine/nodes/spatial/node3D.lua:237
- `getRenderWorldPosition` — source/engine/nodes/spatial/node3D.lua:301
- `getVisibilityState` — source/engine/nodes/spatial/node3D.lua:71
- `getWorldCFrame` — source/engine/nodes/spatial/node3D.lua:321
- `getWorldMatrix` — source/engine/nodes/spatial/node3D.lua:102
- `getWorldPosition` — source/engine/nodes/spatial/node3D.lua:309
- `getWorldTransform` — source/engine/nodes/spatial/transformApi.lua:55
- `initialize` — source/engine/nodes/spatial/node3D.lua:24
- `isVisible` — source/engine/nodes/spatial/node3D.lua:89
- `pointToLocalSpace` — source/engine/nodes/spatial/transformApi.lua:139
- `pointToWorldSpace` — source/engine/nodes/spatial/transformApi.lua:132
- `setCFrame` — source/engine/nodes/spatial/node3D.lua:337
- `setLocalMatrix` — source/engine/nodes/spatial/transformApi.lua:95
- `setLocalTransform` — source/engine/nodes/spatial/transformApi.lua:67
- `setParent` — source/engine/nodes/spatial/transformApi.lua:169
- `setWorldCFrame` — source/engine/nodes/spatial/transformApi.lua:125
- `setWorldMatrix` — source/engine/nodes/spatial/transformApi.lua:101
- `setWorldTransform` — source/engine/nodes/spatial/transformApi.lua:112
- `vectorToLocalSpace` — source/engine/nodes/spatial/transformApi.lua:155
- `vectorToWorldSpace` — source/engine/nodes/spatial/transformApi.lua:147
<!-- generated:end -->
