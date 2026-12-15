# A menu screen

Everything from this section in one small project: a main menu with a title, buttons, a settings panel and a fade-in.

**You will learn**

- how to build a menu from frames, labels and buttons,
- how to switch panels,
- how to fade it with a tween.

## The layout

A centered column: a title and three buttons. A second panel for settings sits hidden.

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

## Behavior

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

Opening a panel is two `visible` assignments. A hidden panel gets no input and takes no layout, so there is nothing else to switch off.

## Fading in

`transparency` of the `CanvasGroup` fades the whole menu at once. Animate it with a tween (see `Tween` in the API reference), or step it in your `update`:

```lua
-- fragment
state.fade = math.min(state.fade + dt * 2, 1)
menu.transparency = 1 - state.fade
```

## Going to the game

The Play button switches the scene. Use `requestSwitch` so the change happens at a safe moment of the frame:

```lua
-- fragment
play.click:connect(function() manager:requestSwitch(gameSceneFactory) end)
quit.click:connect(function() katsa.event.quit() end)
```

That is the whole input and interface part. From here the manual goes on with the 2D section: cameras, sprites, tile maps and physics.
