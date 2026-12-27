# UICorner

*Класс узла*

Скругляет углы родительского узла интерфейса.

```lua
-- fragment
ui:create('UICorner', { radius = { 0, 12 } }, panel)
```

<!-- generated:begin -->
Цепочка базовых классов: UINode → Node

## Свойства (4)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| radius | userdata | Vector2(0, 12) | 0 | — |  |  | Радиус угла как {scale, offset}: scale — доля меньшей стороны родителя, offset — в пикселях; ограничен половиной меньшей стороны. |

## Собственные методы

- `applyLayout` — source/engine/ui/nodes/uiCorner.lua:16
- `drawSelf` — source/engine/ui/nodes/uiCorner.lua:24
- `initialize` — source/engine/ui/nodes/uiCorner.lua:11
<!-- generated:end -->
