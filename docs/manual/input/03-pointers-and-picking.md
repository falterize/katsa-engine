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

## Where is the pointer?

There are three ways, from the most convenient.

**1. Pointer hooks of the scene.** The state your `create` returns may define `pointerpressed`, `pointermoved` and `pointerreleased`. They get `(id, x, y)` for the mouse (`'mouse'`, left button only) and for every finger, in screen pixels with Y down, before the UI sees the event. This is the easiest way to learn where a click or a touch landed:

```lua
-- fragment
function Scene.create(scene, context)
    local state = {}

    function state:pointerpressed(id, x, y)
        local world2D = scene.root:find('World3D/World2D')
        local point = world2D.currentCamera:unproject(x, y)     -- { x, y } in the 2D world
        print(id, 'screen', x, y, 'world', point[1], point[2])
    end

    function state:pointermoved(id, x, y, dx, dy)
        -- called while the mouse moves or a finger drags
    end

    function state:pointerreleased(id, x, y) end

    return state
end
```

The `id` tells fingers apart (a number per finger) and from the mouse (`'mouse'`). Keep a table `down[id] = { x, y }` to follow several fingers at once.

**2. A widget's own signals.** Put a transparent full-size `Frame` as a "touch area". Its signals also give `(node, x, y, pointerId)`, and the widget takes part in the order of who gets the click, so a menu above it still wins:

```lua
-- example
local area = ui:create('Frame', { size = { 1, 0, 1, 0 }, backgroundTransparency = 1 }, ui.content)
local seen = {}
area.press:connect(function(node, x, y, id) seen[#seen + 1] = { x, y, id } end)
area.move:connect(function(node, x, y, id) seen[#seen] = { x, y, id } end)
area:pointerDown('finger1')
area:pointerUp('finger1')
print(#seen, seen[1] and seen[1][3])
```

**3. Polling.** `katsa.mouse.getPosition()` gives the mouse right now (logical pixels). There is no polling call for fingers: use the hooks or the signals above.

### From the screen to the world

The numbers above are screen pixels. To get a point in the world:

```lua
-- example
local camera = ui:create('Camera2D', { position = { 100, 50 }, zoom = 1 })
ui:setCurrentCamera(camera)
local point = camera:unproject(0, 0)         -- a screen point to { x, y } in the 2D world
local x, y = camera:project(point)           -- and back to window pixels: x, y
print(point[1], point[2], x, y)
```

`project` and `unproject` work in window pixels, so they agree with pointers even when the 2D world is fitted with bars (`layoutMode = 'Fit'`). To place a widget at a pointer, convert the pixel into the layout units of the screen widgets with `ui:screenToLayout(x, y)`.

In 3D a screen point is a **ray**, not a point; ask what it hits:

```lua
-- fragment
local origin, direction = camera3D:screenRay(x, y)          -- the ray through that pixel
local t = -origin[2] / direction[2]                          -- distance to the ground plane y = 0
if t > 0 then
    local hit = { origin[1] + direction[1] * t, 0, origin[3] + direction[3] * t }
end
```

To find a body, cast the same ray in the physics world; to find a mesh, use `Button3D`. If you only need to know whether the cursor is over a menu, ask `ui:blocksWorldClick(x, y)` before you act on the world.

!!! note
    Touch on a real device, several fingers and the mouse leaving the window are verified on hardware only; the sandbox sends synthetic events.

## Who gets the click

The order is: screen UI, then the on-screen joystick, then world UI (`BillboardUI`, `SurfaceUI`), then the 3D world, then camera look. `ui:blocksWorldClick(x, y)` tells your own game code whether the cursor is over UI, so a shot does not fire through a menu.

The same verbs exist for code: `node:tap()`, `node:pointerDown(id)`, `node:pointerUp(id)`, `node:pointerCancel(id)`. `input:tap(x, y)` is the real path of a finger at a screen point.

**Next:** [Text input](04-text-input.md).
