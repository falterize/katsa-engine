# SpringConstraint3D

*Класс узла*

Пружина между двумя 3D-телами с жёсткостью и затуханием.

```lua
-- fragment
local a = world:create('Body3D', { position = { 0, 4, 0 } })
local b = world:create('Body3D', { position = { 2, 4, 0 }, bodyType = 'Static' })
world:create('SpringConstraint3D', { attachment0 = a, attachment1 = b })
```

<!-- generated:begin -->
Цепочка базовых классов: Constraint3D → Node

## Свойства (19)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: сустав освобождён и не симулируется (status показывает Disabled). |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| attachment0 | nil | — | — | — |  |  | Крепление первого конца. |
| attachment1 | nil | — | — | — |  |  | Крепление второго конца. |
| status | string | 'Waiting for attachments' | — | — |  |  | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |
| length | number | 30 | 0 | — |  | function | Rest length of the spring, in world units. |
| stiffness | number | 15 | 0 | — |  | function | Spring constant: force per world unit of stretch away from the rest length. |
| damping | number | 2 | 0 | — |  | function | Velocity damping of the spring, in force per unit of speed. Higher settles faster. |
| lowerLimit | number | -45 | — | — |  |  | Нижний предел движения связи (градусы для вращения, единицы для перемещения). |
| upperLimit | number | 45 | — | — |  |  | Верхний предел движения связи (градусы для вращения, единицы для перемещения). |
| motorSpeed | number | 0 | — | — |  |  | Целевая скорость мотора. |
| motorForce | number | 0 | 0 | — |  |  | Наибольшая сила или момент, которые может приложить мотор. |
| frequency | number | 0 | 0 | — |  |  | Жёсткость мягкой связи в герцах. 0 делает её жёсткой. |
| dampingRatio | number | 0.7 | 0 | — |  |  | Демпфирование мягкой связи, 0 — без демпфирования, 1 — критическое. |
| allowCollision | nil | — | — | — |  |  | Могут ли два соединённых тела по-прежнему сталкиваться друг с другом. |
| breakForce | number | 0 | 0 | — |  |  | Сила, выше которой связь разрывается. 0 — не разрывается. |
| breakTorque | number | 0 | 0 | — |  |  | Момент, выше которого связь разрывается. 0 — не разрывается. |

## Собственные методы

- `mount` — source/engine/nodes/physics/3d/constraintTypes/init.lua:25
<!-- generated:end -->
