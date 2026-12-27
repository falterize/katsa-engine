# World3D

*Класс узла*

3D-мир сцены: владеет деревом узлов, физикой, текущей Camera3D, гравитацией, `Environment` и часами (`timeScale`). Узлы создаются через `world:create`.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (11)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'World3D' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| inheritScale | nil | — | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| currentCamera | nil | — | — | — |  |  | Камера, которая рисует этот мир. |
| timeScale | number | 1 | 0 | 100 |  |  | Скорость часов этого мира, 1 — реальное время, 0 — пауза (диапазон 0..100). |
| gravity | number | 9.81 | 0 | — |  |  | Величина ускорения в мировых единицах в секунду в квадрате. |
| gravityDirection | userdata | Vector3(0, -1, 0) | — | — |  |  | Направление в мировых координатах; решатель его нормализует. Ноль отключает гравитацию. |

## Собственные методы

- `advance` — source/engine/nodes/spatial/world3D.lua:139
- `configure` — source/engine/nodes/spatial/world3D.lua:127
- `create` — source/engine/nodes/spatial/world3D.lua:95
- `initialize` — source/engine/nodes/spatial/world3D.lua:48
- `loadModel` — source/engine/nodes/spatial/world3D.lua:102
- `mount` — source/engine/nodes/spatial/world3D.lua:53
- `registerNodeType` — source/engine/nodes/spatial/world3D.lua:122
- `setCurrentCamera` — source/engine/nodes/spatial/world3D.lua:113
- `setInteractionSource` — source/engine/nodes/spatial/world3D.lua:133
- `updateNodes` — source/engine/nodes/spatial/world3D.lua:108
<!-- generated:end -->
