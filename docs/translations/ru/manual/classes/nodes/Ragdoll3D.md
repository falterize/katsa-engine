# Ragdoll3D

*Класс узла*

Превращает модель со скином в физический рэгдолл. Требует плагин `ragdoll`.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (14)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| active | boolean | false | — | — |  |  | Вкл.: скелет следует за физическими телами. Выкл.: им управляет анимация. |
| damping | number | 0.15 | 0 | 10 |  |  | Линейное и угловое демпфирование: больше — быстрее успокаивается. |
| density | number | 1 | 0.01 | — |  |  | Масса на объём каждого сегмента. |
| friction | number | 0.8 | 0 | 4 |  |  | Поверхностное трение сегментов. |
| jointLimit | number | 55 | 0 | 180 |  |  | Предел качания и скручивания суставов в градусах (масштабируется на каждый сустав). |
| priority | number | 100 | — | — |  |  | Порядок среди модификаторов одной модели; меньше — раньше. |
| rig | string | 'Humanoid' | — | — | Humanoid |  | Как кости группируются в сегменты. |
| source | nil | — | — | — |  |  | Тело, со скоростью которого стартует рэгдолл (тело персонажа). |
| status | string | '' | — | — |  |  | Почему рэгдолл не смог запуститься, если не смог. |
| thickness | number | 0.22 | 0.05 | 0.5 |  |  | Радиус капсулы как доля длины сегмента. |

## Собственные методы

- `getBody` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:121
- `initialize` — source/engine/nodes/core/specialNode.lua:50
- `process` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:113
- `scriptUpdate` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:100
- `update` — source/plugins/animation/ragdoll/nodes/ragdoll3D.lua:100
<!-- generated:end -->
