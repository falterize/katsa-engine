# UICorner

*Класс узла*

Скругляет углы родительского узла интерфейса.

```lua
-- fragment
ui:create('UICorner', { radius = { 0, 12 } }, panel)
```

<!-- generated:begin -->
Цепочка базовых классов: UINode → Node

## Свойства (3)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| radius | userdata | Vector2(0, 12) | — | — |  |  | Радиус угла как {scale, offset}: scale — доля меньшей стороны родителя, offset — в пикселях; ограничен половиной меньшей стороны. |

## Собственные методы

- `applyLayout` — source/engine/ui/nodes/uiCorner.lua:13
- `drawSelf` — source/engine/ui/nodes/uiCorner.lua:21
- `initialize` — source/engine/ui/nodes/uiCorner.lua:7
<!-- generated:end -->
