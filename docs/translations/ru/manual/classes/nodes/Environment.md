# Environment

*Класс узла*

Единственный обязательный узел настроек мира: небо, окружающий свет, туман, тональная компрессия, тени, частицы, качество и отладочные виды.

```lua
-- fragment
local environment = world.environment
environment:applyQualityProfile('Medium')
```

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (8)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Environment' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | nil | — | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| ambient | table | {65, 70, 80} | — | — |  |  | Цвет ambient-света. |
| toneMapping | boolean | true | — | — |  | function | Оператор тональной компрессии. |
| exposure | number | 1 | 0.001 | — |  | function | Экспозиция тональной компрессии. |
| systemLayers | table | {…} | — | — |  | function | Слои движка, рисуемые этим окружением. |

## Собственные методы

- `applyQualityProfile` — source/engine/nodes/lighting/environment.lua:91
- `destroy` — source/engine/nodes/lighting/environment.lua:123
- `initialize` — source/engine/nodes/lighting/environment.lua:20
- `mount` — source/engine/nodes/lighting/environment.lua:98
<!-- generated:end -->
