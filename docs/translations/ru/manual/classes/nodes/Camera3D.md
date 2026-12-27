# Camera3D

*Класс узла*

«Глаз» `World3D`. Мир рисует через `currentCamera`; движок сам камеру не создаёт.

```lua
-- example
local camera = world:create('Camera3D', {
    position = { 0, 6, -14 },
    rotation = { 20, 0, 0 },
    fov = 70,
})
world.currentCamera = camera
```

`projectionMode`: `'Perspective'` (`fov`, `near`, `far`) или `'Orthographic'` (`orthoSize`, `zoom`). Между экраном и
миром переводят `camera:project`, `camera:screenRay` и `camera:pixelsPerUnitAt`.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (15)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| inheritScale | boolean | true | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| projectionMode | string | 'Perspective' | — | — | Perspective, Orthographic |  | Perspective уменьшает далёкие объекты; Orthographic сохраняет постоянный масштаб. |
| fov | number | 83.974424991633 | 1 | 179 |  | projectionMode = 'Perspective' | Вертикальное поле зрения в градусах. |
| near | number | 1 | 0.001 | — |  | projectionMode = 'Perspective' | Ближняя дистанция отсечения в перспективе; должна быть меньше far. |
| far | number | 5000 | 0.002 | — |  |  | Дальняя дистанция отсечения; должна быть больше near. |
| drawDistance | number | 244.94897427832 | 1 | — |  |  | Наибольшее расстояние от камеры, которое рисуется. |
| followMode | string | 'Free' | — | — | Free, FirstPerson, ThirdPerson |  | Стиль слежения камеры. |
| pitchLimit | nil | — | 0 | 89 |  | followMode = 'Free' | Наибольший угол взгляда вверх или вниз в градусах для `look` у камеры Free; пусто — без ограничения. |

## Собственные методы

- `canSee` — source/engine/cameras/camera.lua:243
- `checkFov` — source/engine/cameras/camera.lua:64
- `getLookRotation` — source/engine/cameras/camera.lua:252
- `isOrthographic` — source/engine/cameras/camera.lua:84
- `look` — source/engine/cameras/camera.lua:265
- `mount` — source/engine/nodes/spatial/camera3D.lua:60
- `move` — source/engine/cameras/camera.lua:280
- `new` — source/engine/cameras/camera.lua:15
- `pixelsPerUnitAt` — source/engine/cameras/camera.lua:210
- `project` — source/engine/cameras/camera.lua:188
- `screenRay` — source/engine/cameras/camera.lua:220
- `update` — source/engine/cameras/camera.lua:90
- `viewToScreen` — source/engine/cameras/camera.lua:201
- `zoomBy` — source/engine/cameras/camera.lua:72
<!-- generated:end -->
