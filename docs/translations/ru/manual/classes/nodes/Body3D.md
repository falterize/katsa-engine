# Body3D

*Класс узла*

Физический объект `World3D`. Тело хранит физические данные (тип, масса, трение, затухание); форму задают дочерние
`Collider3D`, а картинку — дочерние `Mesh3D`, которые следуют за телом.

```lua
-- example
local ball = world:create('Body3D', { position = { 0, 10, 0 }, restitution = 0.6 })
world:create('Collider3D', { shape = 'Sphere', size = { 1, 1, 1 } }, ball)
world:create('Mesh3D', { shape = 'Sphere', size = { 1, 1, 1 } }, ball)

local floor = world:create('Body3D', { bodyType = 'Static' })
world:create('Collider3D', { shape = 'Box', size = { 20, 1, 20 } }, floor)
```

`bodyType`: `'Static'` (не двигается), `'Dynamic'` (двигают силы и контакты) или `'Kinematic'` (двигает ваш код,
толкает динамические тела). `velocity` читается и пишется как свойство.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (26)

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
| bodyType | string | 'Dynamic' | — | — | Static, Dynamic, Kinematic |  | Static, Kinematic или Dynamic. |
| autoSleep | boolean | true | — | — |  | bodyType = 'Dynamic' | Разрешить решателю усыплять тело, когда оно покоится. |
| bullet | boolean | false | — | — |  |  | Непрерывное обнаружение столкновений с быстро движущимися телами. |
| mass | nil | — | 1e-05 | — |  | bodyType = 'Dynamic' | Масса в кг. Показывает массу, выведенную из плотности, пока не задано явное значение; действует только для динамических тел. |
| density | number | 1 | 1e-05 | — |  | bodyType = 'Dynamic' | Масса на площадь (2D) или объём (3D). |
| friction | number | 0.5 | — | — |  |  | Коэффициент трения. |
| restitution | number | 0 | 0 | — |  |  | Коэффициент отскока (безразмерный, >=0). Обычно 0..1; >1 добавляет энергию. Пример: 0.7 для прыгающего мяча. В контакте учитываются оба материала. |
| gravityScale | number | 1 | — | — |  | bodyType = 'Dynamic' | Множитель гравитации мира для этого тела. |
| linearDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Затухание линейной скорости в 1/секунду (>=0). 0 — без сопротивления; 1 замедляет свободное движение примерно до 37% за секунду. Гравитация по-прежнему действует. |
| angularDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Затухание угловой скорости в 1/секунду (>=0). 0 сохраняет вращение; 2 быстро успокаивает вращение. Не зависит от трения. |
| rotationFactor | nil | — | — | — |  |  | Покоординатный множитель вращения, которое может применить решатель. |
| velocity | table | {0, 0, 0} | — | — |  |  | Линейная скорость. |
| angularVelocity | table | {0, 0, 0} | — | — |  |  | Угловая скорость. |
| isSleeping | boolean | false | — | — |  |  | Только чтение: решатель усыпил тело. |
| navFloor | number | 0 | 0 | — |  |  | Этаж NavMap3D, землёй которого служит этот коллайдер. 0 или 1 — первый этаж; пандусы, настилы и другие верхние этажи используют 2, 3... |
| navWalkable | boolean | true | — | — |  |  | Запекание NavMap3D учитывает этот коллайдер. Выключите, чтобы игнорировать его (объём-триггер, декорация, движущаяся платформа). |

## Собственные методы

- `applyCollision` — source/engine/nodes/physics/3d/body3D.lua:186
- `getCollider` — source/engine/nodes/physics/3d/body3D.lua:176
- `initialize` — source/engine/nodes/physics/3d/body3D.lua:96
- `mount` — source/engine/nodes/physics/3d/body3D.lua:112
- `refreshColliders` — source/engine/nodes/physics/3d/body3D.lua:263
- `update` — source/engine/nodes/physics/3d/body3D.lua:221
<!-- generated:end -->
