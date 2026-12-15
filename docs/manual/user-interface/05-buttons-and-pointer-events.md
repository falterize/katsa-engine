# Buttons and pointer events

How to make a widget react to the mouse and the finger.

**You will learn**

- `ui:labelButton`, the ready-made text button,
- hover, press and click,
- how to build your own button.

## labelButton

A button is not a separate class. `ui:labelButton(settings, parent)` returns a `Label` that looks like a button and has a `Button2D` inside, which makes it clickable:

```lua
-- example
local play = ui:labelButton({
    text = 'Play',
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    size = { 0, 160, 0, 48 },
}, ui.content)
play.click:connect(function(node, x, y, pointerId)
    print('play pressed by', pointerId)
end)
play:tap()      -- fires press, release and click from code
```

The signals are the ones every widget has ([Pointers and picking](../input/03-pointers-and-picking.md)): `enter`, `leave`, `press`, `release`, `click` and so on. Connect with `node.click:connect(fn)`; `connect` returns a connection that has `:disconnect()`. Never pass a handler in the creation table.

## Hover and press looks

Change the look in the signals:

```lua
-- example
local normal, over, down = { 0.1, 0.2, 0.3 }, { 0.2, 0.4, 0.6 }, { 0.05, 0.1, 0.2 }
local button = ui:labelButton({ text = 'Options', size = { 0, 160, 0, 40 }, backgroundColor = normal }, ui.content)
button.enter:connect(function() button.backgroundColor = over end)
button.leave:connect(function() button.backgroundColor = normal end)
button.press:connect(function() button.backgroundColor = down end)
button.release:connect(function() button.backgroundColor = over end)
```

On a touch screen there is no hover: `enter` and `leave` fire for the finger while it is down.

## Your own button

Any widget with a `press` or `click` connection is a button. An image button is an `ImageRect` with a handler; a button that has an icon and a text is a `Frame` with children. To keep the look in one place, make a function:

```lua
-- fragment
local function iconButton(parent, image, onClick)
    local button = ui:create('ImageRect', { image = image, size = { 0, 48, 0, 48 } }, parent)
    button.click:connect(onClick)
    return button
end
```

For many buttons with one look, give them a tag and a style ([Styling](08-styling.md)) instead of repeating colors.

## Disabling

`enabled = false` on a button stops its input; `interactable = false` does it for the whole branch. A button that cannot be pressed should also look disabled, because neither changes the colors by itself.

!!! warning
    A destroyed widget cannot be tapped. If a handler may destroy its own button (closing a window), do the destroy last in the handler.

**Next:** [Sliders](06-sliders.md).
