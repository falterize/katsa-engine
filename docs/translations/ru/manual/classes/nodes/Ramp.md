# Ramp

*Класс узла*

Кривая значений с целями и градиентными остановками для управления свойствами в диапазоне.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (8)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| adornee | nil | — | — | — |  |  | Узел, свойства которого меняет Ramp. Пусто — Parent. |
| goals | table | {…} | — | — |  |  | Значения свойств, которых нужно достичь. |
| mode | string | 'Static' | — | — | Static, Animated |  | Static: Ramp только поставляет значения (градиент, кривая времени жизни). Animated: он проигрывается и двигает свойства цели. |
| points | table | {{…}, {…}} | — | — |  |  | Ключи прогресса прохода: у каждой точки есть время (0..1) и значение; цветовой Ramp хранит цвета вместо чисел. |

## Собственные методы

- `addGoal` — source/engine/animation/ramp/rampLayout.lua:54
- `apply` — source/engine/nodes/animation/ramp.lua:187
- `applyLayout` — source/engine/animation/ramp/rampLayout.lua:69
- `evaluate` — source/engine/nodes/animation/ramp.lua:181
- `exportData` — source/engine/nodes/animation/ramp.lua:222
- `getEnabled` — source/engine/nodes/animation/ramp.lua:48
- `getTarget` — source/engine/animation/ramp/rampLayout.lua:16
- `gradientStops` — source/engine/animation/ramp/rampLayout.lua:112
- `initialize` — source/engine/nodes/animation/ramp.lua:73
- `isLifetime` — source/engine/animation/ramp/rampLayout.lua:22
- `isSpatialGradient` — source/engine/animation/ramp/rampLayout.lua:30
- `mount` — source/engine/nodes/animation/ramp.lua:120
- `pause` — source/engine/nodes/animation/ramp.lua:283
- `play` — source/engine/nodes/animation/ramp.lua:247
- `removeGoal` — source/engine/animation/ramp/rampLayout.lua:59
- `resume` — source/engine/nodes/animation/ramp.lua:283
- `setAdornee` — source/engine/nodes/animation/ramp.lua:166
- `setEnabled` — source/engine/nodes/animation/ramp.lua:54
- `setPlaying` — source/engine/nodes/animation/ramp.lua:65
- `stop` — source/engine/nodes/animation/ramp.lua:283
<!-- generated:end -->
