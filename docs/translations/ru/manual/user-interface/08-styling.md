# Стили

Скруглённые углы, обводки, градиенты и одно место для хранения цветов.

**Вы узнаете**

- про `UICorner`, `UIStroke` и `Ramp`,
- про плагин `uiStyler`: таблицы стилей и темы.

## Модификаторы

Модификатор — дочерний узел, меняющий то, как рисуется его родитель.

```lua
-- example
local card = ui:create('Frame', {
    size = { 0, 220, 0, 100 },
    backgroundColor = { 0.1, 0.15, 0.25 },
    backgroundTransparency = 0,
}, ui.content)
ui:create('UICorner', { radius = { 0, 14 } }, card)
local stroke = ui:create('UIStroke', { color = { 0.4, 0.7, 1 }, thickness = { 0, 2 } }, card)
ui:create('Ramp', {
    colorStops = {
        { time = 0, color = { 0.2, 0.5, 1 } },
        { time = 1, color = { 0.8, 0.3, 1 } },
    },
}, stroke)
```

| Узел | Свойства |
| --- | --- |
| `UICorner` | `radius` `{ scale, offset }`: доля меньшей стороны плюс единицы; не больше половины стороны |
| `UIStroke` | `target` (`Border` или `Text`), `color`, `transparency`, `thickness` `{ scale, offset }` |
| `Ramp` | градиент: `colorStops` из `{ time, color, transparency }`, `offset`; Ramp под `UIStroke` красит только обводку, под узлом — заливку |

Модификаторы работают в экранном интерфейсе, `BillboardUI` и `SurfaceUI`. У них обычное время жизни: уничтожьте родителя, и они уйдут.

## Плагин uiStyler

Повторять `backgroundColor` и `UICorner` на каждой кнопке утомительно, а поменять вид позже — значит найти их все. Плагин `uiStyler` хранит стили отдельно от узлов. Включите его в `conf.lua` сцены (`plugins = { uiStyler = true }`) и дайте ему файлы стилей:

```lua
-- fragment
-- assets/styles/main.lua: файл стилей возвращает таблицу «селектор → значения»
return {
    panel = { backgroundColor = '$panel', corner = 12, stroke = { color = '$border', thickness = 1 } },
    ['Label.title'] = { textColor = '$text', fontSize = 28 },
    Button2D = { backgroundColor = '$accent', corner = 8 },
}
```

```lua
-- fragment
local styler = world2D:create('UIStyler', { theme = 'dark', stylesFolder = 'scene://styles' })
styler:bind(world2D, scene.resources)
title:addTag('title')          -- тег выбирает правила
styler:setTheme('light')       -- все стилизованные виджеты оформляются заново
```

- Селектор — это `*`, класс (`Label`; `Frame` подходит и его подклассам), тег (`.title` или просто слово в нижнем регистре), класс с тегом (`Label.title`) или имя (`#Search`). Побеждает более точное правило; при равенстве — более позднее.
- Значение — обычное значение, `'$token'` из активной темы или функция `function(tokens, node)`.
- `corner = 12` создаёт для вас `UICorner`, а `stroke = { ... }` — `UIStroke`. Свойство, заданное стилизатором, возвращается к тому, что вы написали, когда ни одно правило его больше не задаёт.

Подробно плагин разобран в разделе «Плагины и инструменты».

**Дальше:** [Интерфейс в мире](09-world-space-ui.md).
