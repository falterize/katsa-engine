# Экран меню

Всё из этого раздела в одном небольшом проекте: главное меню с заголовком, кнопками, панелью настроек и плавным появлением.

**Вы узнаете**

- как построить меню из рамок, надписей и кнопок,
- как переключать панели,
- как плавно показать его твином.

## Раскладка

Колонка по центру: заголовок и три кнопки. Вторая панель, для настроек, скрыта.

```lua
-- example
local menu = ui:create('CanvasGroup', { name = 'Menu', size = { 1, 0, 1, 0 }, transparency = 1 }, ui.content)

local backdrop = ui:create('Frame', {
    size = { 1, 0, 1, 0 },
    backgroundColor = { 0.05, 0.07, 0.12 },
    backgroundTransparency = 0,
}, menu)

local column = ui:create('Frame', {
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    size = { 0, 280, 0, 260 },
}, menu)
ui:create('Label', {
    text = 'STAR HOP',
    size = { 1, 0, 0, 70 },
    fontSize = 44,
    align = 'Center',
    textColor = { 1, 0.9, 0.3 },
}, column)

local function button(text, row)
    local b = ui:labelButton({
        text = text,
        position = { 0, 0, 0, 90 + row * 56 },
        size = { 1, 0, 0, 48 },
    }, column)
    return b
end

local play = button('Play', 0)
local options = button('Options', 1)
local quit = button('Quit', 2)

local settings = ui:create('Frame', {
    name = 'Settings',
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    size = { 0, 320, 0, 160 },
    backgroundColor = { 0.1, 0.14, 0.22 },
    backgroundTransparency = 0,
    visible = false,
}, menu)
local volume = ui:create('Slider', { position = { 0, 20, 0, 40 }, size = { 1, -40, 0, 24 }, value = 0.8 }, settings)
local back = ui:labelButton({ text = 'Back', position = { 0, 20, 1, -60 }, size = { 0, 120, 0, 40 } }, settings)
```

## Поведение

```lua
-- example
local menu = ui:create('CanvasGroup', { transparency = 1 }, ui.content)
local column = ui:create('Frame', { size = { 0, 200, 0, 100 } }, menu)
local settings = ui:create('Frame', { size = { 0, 200, 0, 100 }, visible = false }, menu)
local options = ui:labelButton({ text = 'Options' }, column)
local back = ui:labelButton({ text = 'Back' }, settings)

local function show(panel)
    column.visible = panel == column
    settings.visible = panel == settings
end
options.click:connect(function() show(settings) end)
back.click:connect(function() show(column) end)
```

Открыть панель — два присваивания `visible`. Скрытая панель не получает ввод и не участвует в раскладке, поэтому выключать больше нечего.

## Плавное появление

`transparency` у `CanvasGroup` гасит всё меню разом. Анимируйте её твином (см. `Tween` в справочнике API) или шагайте в своём `update`:

```lua
-- fragment
state.fade = math.min(state.fade + dt * 2, 1)
menu.transparency = 1 - state.fade
```

## Переход в игру

Кнопка «Play» переключает сцену. Используйте `requestSwitch`, чтобы переключение произошло в безопасный момент кадра:

```lua
-- fragment
play.click:connect(function() manager:requestSwitch(gameSceneFactory) end)
quit.click:connect(function() katsa.event.quit() end)
```

Это вся часть про ввод и интерфейс. Дальше руководство переходит к разделу 2D: камеры, спрайты, карты тайлов и физика.
