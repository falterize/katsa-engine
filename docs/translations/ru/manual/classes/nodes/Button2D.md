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

- `canActivate` — source/engine/nodes/interactions/button2D.lua:36
- `cancel` — source/engine/components/interaction/pointerVerbs.lua:35
- `click` — source/engine/components/interaction/pointerVerbs.lua:46
- `getTarget` — source/engine/nodes/interactions/button2D.lua:31
- `initialize` — source/engine/nodes/interactions/button2D.lua:12
- `mount` — source/engine/nodes/interactions/button2D.lua:18
- `press` — source/engine/components/interaction/pointerVerbs.lua:13
- `release` — source/engine/components/interaction/pointerVerbs.lua:24
<!-- generated:end -->
