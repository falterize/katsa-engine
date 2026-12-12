# Button2D и Button3D

Оба — невидимые компоненты: поместите один под узел, и этот узел станет кликабельным. У них общие
настройки и сигналы, поэтому код для 2D и 3D читается одинаково.

| Настройка | Значение |
| --- | --- |
| `enabled` | Выключено: цель не кликабельна. |
| `priority` | Когда на один клик отвечают несколько кнопок, большая идёт первой. |
| `includeDescendants` | Включено (по умолчанию): считается всё под целью, поэтому одна кнопка на модели, `Node2D` или физическом теле покрывает все его части. Выключено: только сама цель. |

`Button3D` добавляет `adornee` (клик по другому узлу), `radius` и `positionSource` (расстояние от
источника взаимодействия). Сигналы у обеих: `press`, `release`, `click`, `cancel`, каждый с
`(button, pointerId, target)`. Код может вызывать `press(id)`, `release(id)`, `cancel(id)` и `click(id)`.

```lua
-- A text button: `ui:labelButton` builds a Label with the theme button look, a Button2D inside
-- (uiStyler finds every button with the 'Button2D' selector).
local quit = ui:labelButton({ text = 'Quit' }, ui.content)

-- The same by hand:
local play = ui:create('Label', { text = 'Play', size = { 0, 160, 0, 48 } }, ui.content)
ui:create('Button2D', {}, play):connect('click', function(button, id, target)
    startGame()
end)

-- A physical 2D object: its UI children are the hit area while it moves.
ui:create('Button2D', {}, body):connect('click', function() end)
```

`Button2D` работает с узлами интерфейса (Frame, Label, ImageRect...), `Node2D`, `Body2D` и простыми узлами
экранного `World2D`. По `Node2D` или `Body2D` попадают через узлы интерфейса под ним; голый
`Collider2D` без визуального потомка не выбирается.
