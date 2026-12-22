# Button2D

*Класс узла*

Делает родителя нажимаемым. Добавляет любому узлу интерфейса нажатие, отпускание, клик и отмену с приоритетом для перекрывающихся кнопок.

```lua
-- fragment
local panel = ui:create('Frame', { size = { 0, 200, 0, 60 } }, ui.content)
local button = ui:create('Button2D', {}, panel)
button.click:connect(function() print('clicked') end)
```

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (6)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Off: the button ignores pointer input. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| includeDescendants | boolean | true | — | — |  |  | Потомки родителя, выходящие за его прямоугольник, тоже считаются частью кнопки. |
| priority | number | 0 | — | — |  |  | Ранг, когда узлы соревнуются за одну роль (главное солнце среди направленных источников, детекторы, отвечающие на один клик): выше — первым, при равных используется обычный порядок. |

## Собственные методы

- `canActivate` — source/engine/nodes/interactions/button2D.lua:39
- `getTarget` — source/engine/nodes/interactions/button2D.lua:34
- `initialize` — source/engine/nodes/interactions/button2D.lua:14
- `mount` — source/engine/nodes/interactions/button2D.lua:20
- `pointerCancel` — source/engine/components/interaction/pointerVerbs.lua:42
- `pointerDown` — source/engine/components/interaction/pointerVerbs.lua:16
- `pointerUp` — source/engine/components/interaction/pointerVerbs.lua:29
- `tap` — source/engine/components/interaction/pointerVerbs.lua:53
<!-- generated:end -->
