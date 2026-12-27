# AnimationTree

*Класс узла*

Конечный автомат и граф смешивания, управляющий Animator по параметрам, триггерам и переходам.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (10)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| active | boolean | true | — | — |  |  | Управляет Animator, пока включено. Выключите, чтобы заморозить веса смешивания. |
| liveEdit | boolean | true | — | — |  |  | Когда граф собран из дочерних AnimationGraphNode, пересобирать его сразу после их правки. |
| animator | nil | — | — | — |  |  | Animator модели, которой управлять. Пусто — модель, под которой стоит этот узел. |
| definition | nil | — | — | — |  |  | Таблица графа (см. `engine/animation/tree`); если задана, используется вместо `definitionFile`. |
| definitionFile | nil | — | — | — |  |  | Файл, описывающий граф. |
| state | nil | — | — | — |  |  | Активное состояние первого конечного автомата графа. |

## Собственные методы

- `connect` — source/engine/nodes/animation/animationTree.lua:53
- `get` — source/engine/nodes/animation/animationTree.lua:145
- `initialize` — source/engine/nodes/animation/animationTree.lua:40
- `mount` — source/engine/nodes/animation/animationTree.lua:45
- `rebuild` — source/engine/nodes/animation/animationTree.lua:98
- `set` — source/engine/nodes/animation/animationTree.lua:135
- `travel` — source/engine/nodes/animation/animationTree.lua:158
- `trigger` — source/engine/nodes/animation/animationTree.lua:150
- `update` — source/engine/nodes/animation/animationTree.lua:116
<!-- generated:end -->
