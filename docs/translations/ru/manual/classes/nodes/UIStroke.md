# UIStroke

*Класс узла*

Рисует контур вокруг родительского узла интерфейса.

```lua
-- fragment
ui:create('UIStroke', { thickness = 2, color = { 1, 1, 1 } }, panel)
```

<!-- generated:begin -->
Цепочка базовых классов: UINode → Node

## Свойства (7)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| target | string | 'Border' | — | — | Border, Text |  | Border обводит контур узла; Text обводит его буквы. |
| color | userdata | {0, 0, 0} | — | — |  |  | Цвет узла. |
| transparency | number | 0 | — | — |  |  | 0 — непрозрачно, 1 — невидимо. |
| thickness | userdata | Vector2(0, 2) | — | — |  |  | Vector2 Scale/Offset: min(ширина, высота родителя)*Scale + Offset в пикселях. При отрисовке Border ограничен 64 px, Text — 8 px. |

## Собственные методы

- `applyLayout` — source/engine/ui/nodes/uiStroke.lua:15
- `drawSelf` — source/engine/ui/nodes/uiStroke.lua:22
- `initialize` — source/engine/ui/nodes/uiStroke.lua:6
<!-- generated:end -->
