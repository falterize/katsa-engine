# Body2D

*Класс узла*

Физический объект `World2D`. Как и `Body3D`, он хранит физические данные (тип, плотность, трение, затухание); форму задают дочерние `Collider2D`, а картинку — `Frame` или `ImageRect` внутри коллайдера.

```lua
-- example
local box = ui:create('Body2D', { position = { 300, 200 }, fixedRotation = true })
local collider = ui:create('Collider2D', { size = { 40, 40 } }, box)
ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.9, 0.4, 0.3 } }, collider)

local zone = ui:create('Body2D', { position = { 300, 0 }, bodyType = 'Static', isTrigger = true })
zone.triggerEnter:connect(function(other) print(other.name .. ' entered') end)
```

`position` — центр тела в единицах мира, Y вверх. `bodyType`: `'Static'`, `'Dynamic'` или `'Kinematic'`. `isTrigger` заставляет тело сообщать о пересечениях (`triggerEnter`, `triggerExit`), не блокируя. Живое тело решателя — `body.physics`: `getLinearVelocity()`, `setLinearVelocity(x, y)`, `teleport(position, angle)`.

<!-- generated:begin -->
Цепочка базовых классов: Node2D → Node

## Свойства (27)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: тело деактивировано в симуляции. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | Vector2(0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | number | 0 | — | — |  |  | Поворот в градусах. |
| size | userdata | Vector2(32, 32) | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| scale | userdata | Vector2(1, 1) | 1e-06 | — |  |  | Масштаб по каждой оси. |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| bodyType | string | 'Dynamic' | — | — | Static, Dynamic, Kinematic |  | Static, Kinematic или Dynamic. |
| mass | nil | — | 0.001 | — |  | bodyType = 'Dynamic' | Масса тела. |
| density | number | 1 | 0 | — |  | bodyType = 'Dynamic' | Масса на площадь (2D) или объём (3D). |
| friction | number | 0.5 | 0 | — |  |  | Коэффициент трения. |
| restitution | number | 0 | 0 | — |  |  | Коэффициент отскока (безразмерный, >=0). Обычно 0..1; >1 добавляет энергию. Пример: 0.7 для прыгающего мяча. В контакте учитываются оба материала. |
| gravityScale | number | 1 | — | — |  | bodyType = 'Dynamic' | Множитель гравитации мира для этого тела. |
| linearDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Затухание линейной скорости в 1/секунду (>=0). 0 — без сопротивления; 1 замедляет свободное движение примерно до 37% за секунду. Гравитация по-прежнему действует. |
| angularDamping | number | 0.05 | 0 | — |  | bodyType = 'Dynamic' | Затухание угловой скорости в 1/секунду (>=0). 0 сохраняет вращение; 2 быстро успокаивает вращение. Не зависит от трения. |
| autoSleep | boolean | true | — | — |  | bodyType = 'Dynamic' | Разрешить решателю усыплять тело, когда оно покоится. |
| bullet | nil | — | — | — |  |  | Непрерывное обнаружение столкновений с быстро движущимися телами. |
| fixedRotation | nil | — | — | — |  |  | Не даёт телу вращаться. |
| canCollide | boolean | true | — | — |  |  | Участвует ли тело в столкновениях. |
| canQuery | boolean | true | — | — |  |  | Могут ли лучи и запросы пересечений попадать в него. |
| isTrigger | boolean | false | — | — |  |  | Сообщает о перекрытиях, но не сталкивается. |
| collisionGroup | string | 'Default' | — | — | Default |  | Имя группы столкновений; группы решают, какие тела сталкиваются. |
| angularVelocity | number | 0 | — | — |  |  | Угловая скорость. |
| isSleeping | boolean | false | — | — |  |  | Только чтение: решатель усыпил тело. |
| velocity | table | {0, 0} | — | — |  |  | Линейная скорость. |

## Собственные методы

- `initialize` — source/engine/nodes/physics/2d/body2D.lua:90
- `mount` — source/engine/nodes/physics/2d/body2D.lua:106
<!-- generated:end -->
