# Pointers and picking

How to make something clickable: a UI widget, a 2D object, or a 3D model.

**You will learn**

- the pointer signals every UI node has,
- `Button2D` and `Button3D`,
- how the order of who gets the click is decided.

## UI nodes

Every UI node has these signals, with `(node, x, y, pointerId)`:

| Signal | When |
| --- | --- |
| `enter`, `leave` | the pointer moves onto or off the node |
| `hover` | the pointer stays over it |
| `press`, `release` | a pointer goes down or up on it |
| `move` | a pressed pointer moves |
| `click` | released over the same node that was pressed |
| `cancel` | the press ended elsewhere |

```lua
-- example
local panel = ui:create('Frame', { size = { 0, 200, 0, 60 }, backgroundColor = { 0.2, 0.3, 0.5 }, backgroundTransparency = 0 }, ui.content)
panel.enter:connect(function() panel.backgroundColor = { 0.3, 0.5, 0.8 } end)
panel.leave:connect(function() panel.backgroundColor = { 0.2, 0.3, 0.5 } end)
panel.click:connect(function(node, x, y, id) print('clicked by', id) end)
panel:tap()   -- fire press, release and click from code (a test, or a gamepad)
```

A node with a `press` or `click` connection takes part in hit-testing, so a plain `Frame` with a handler is a button. The mouse and every finger have their own pointer id (`'mouse'` for the mouse), so two fingers can hold two widgets. Nodes with `interactable = false` and everything under them ignore the pointer, which makes a decorative panel click-through.

For a text button use `ui:labelButton({ text = 'Play' }, parent)`: a `Label` with the button look and a `Button2D` inside.

## Button2D

A `Button2D` is an invisible component: put it under any node of a `World2D` (a widget, a `Node2D`, a `Body2D`) and that node becomes clickable. With `includeDescendants` (on by default) everything below the target counts, so one button on a physics body covers all its parts.

```lua
-- example
local star = ui:create('Node2D', { name = 'Star', position = { 200, 100 }, size = { 40, 40 } })
ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 1, 0.9, 0.2 }, backgroundTransparency = 0 }, star)
local button = ui:create('Button2D', {}, star)
button.click:connect(function(b, pointerId, target) print('picked', target.name) end)
print(button:tap())   -- true
```

The signals are `press`, `release`, `click` and `cancel`, each with `(button, pointerId, target)`. Letting go over the target gives `release` then `click`; letting go elsewhere gives `cancel`. A button answers only while it is `enabled` and its target is visible. `priority` orders the buttons under one click: higher first, every one still answers.

## Button3D

`Button3D` makes a `Node3D` and all the meshes below it clickable, if the player is near enough:

```lua
-- example
local door = world:create('Node3D', { name = 'Door' })
world:create('Mesh3D', { shape = 'Box', size = { 1, 2, 0.1 } }, door)
local button = world:create('Button3D', { radius = 4 }, door)
button.click:connect(function(b, pointerId, target) print('open', target.name) end)
print(button:tap())   -- from code: no distance or visibility check
```

`radius` (default 32 units) is measured from the button's target to `positionSource`, or to the world's interaction source: `world:setInteractionSource(player)`. There is no camera fallback: without a source a `Button3D` never activates by pointer. `button:canActivate()` tells whether it can. A release that is far from the press, or a camera drag, cancels instead of clicking.

## Who gets the click

The order is: screen UI, then the on-screen joystick, then world UI (`BillboardUI`, `SurfaceUI`), then the 3D world, then camera look. `ui:blocksWorldClick(x, y)` tells your own game code whether the cursor is over UI, so a shot does not fire through a menu.

The same verbs exist for code: `node:tap()`, `node:pointerDown(id)`, `node:pointerUp(id)`, `node:pointerCancel(id)`. `input:tap(x, y)` is the real path of a finger at a screen point.

**Next:** [Text input](04-text-input.md).
