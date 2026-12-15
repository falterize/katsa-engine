# GenericConstraint3D

*Класс узла*

Соединение с отдельными пределами для каждой оси перемещения и поворота.

```lua
-- fragment
local a = world:create('Body3D', { position = { 0, 4, 0 } })
local b = world:create('Body3D', { position = { 2, 4, 0 }, bodyType = 'Static' })
world:create('GenericConstraint3D', { attachment0 = a, attachment1 = b })
```

<!-- generated:begin -->
Цепочка базовых классов: Constraint3D → Node

## Свойства (20)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: сустав освобождён и не симулируется (status показывает Disabled). |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| allowCollision | nil | — | — | — |  |  | Могут ли два соединённых тела по-прежнему сталкиваться друг с другом. |
| attachment0 | nil | — | — | — |  |  | Крепление первого конца. |
| attachment1 | nil | — | — | — |  |  | Крепление второго конца. |
| breakForce | number | 0 | 0 | — |  |  | Сила, выше которой связь разрывается. 0 — не разрывается. |
| breakTorque | number | 0 | 0 | — |  |  | Момент, выше которого связь разрывается. 0 — не разрывается. |
| dampingRatio | number | 0.7 | 0 | — |  |  | Демпфирование мягкой связи, 0 — без демпфирования, 1 — критическое. |
| frequency | number | 0 | 0 | — |  |  | Жёсткость мягкой связи в герцах. 0 делает её жёсткой. |
| lowerLimit | number | -45 | — | — |  |  | Нижний предел движения связи (градусы для вращения, единицы для перемещения). |
| motorForce | number | 0 | 0 | — |  |  | Наибольшая сила или момент, которые может приложить мотор. |
| motorSpeed | number | 0 | — | — |  |  | Целевая скорость мотора. |
| rotationLower | table | {0, 0, 0} | — | — |  | function | Lower rotation limit per axis {x, y, z}, in degrees, in the first attachment's frame. Equal lower and upper values lock the axis. |
| rotationUpper | table | {0, 0, 0} | — | — |  | function | Upper rotation limit per axis {x, y, z}, in degrees. |
| status | string | 'Waiting for attachments' | — | — |  |  | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |
| translationLower | table | {0, 0, 0} | — | — |  | function | Lower slide limit per axis {x, y, z}, in world units, in the first attachment's frame. Equal lower and upper values lock the axis. |
| translationUpper | table | {0, 0, 0} | — | — |  | function | Upper slide limit per axis {x, y, z}, in world units. |
| upperLimit | number | 45 | — | — |  |  | Верхний предел движения связи (градусы для вращения, единицы для перемещения). |

## Собственные методы

- `mount` — source/engine/nodes/physics/3d/constraintTypes/init.lua:25
<!-- generated:end -->
