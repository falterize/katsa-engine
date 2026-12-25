# Devices

Keyboard, mouse, touch screen and gamepads all feed the same actions. This page shows what is special about each one and how to reach the device itself when you need to.

**You will learn**

- how each device appears in actions,
- the gamepad API: rumble and motion sensors,
- how to drive input from code (touch buttons, tests).

## Keyboard and mouse

Use `key:` and `mouse:` bindings. For the pointer position, which is not an action, ask the mouse:

```lua
-- fragment
local x, y = katsa.mouse.getPosition()   -- logical window pixels
katsa.mouse.setCursor(katsa.mouse.getSystemCursor('hand'))
```

System cursors: `arrow`, `ibeam`, `wait`, `crosshair`, `sizewe`, `sizens`, `sizeall`, `no`, `hand` and a few more. `katsa.mouse.getRelativeMode()` tells whether the cursor is hidden and only movement arrives (a first-person camera).

## Touch

A finger is a *pointer* with its own id. Touch always acts like a press on the widget under the finger, and a finger can scroll a `ScrollFrame` (the mouse does that only with `dragWithMouse`). Touch needs no actions: use buttons and the pointer signals ([Pointers and picking](03-pointers-and-picking.md)). For a game that needs a stick and buttons on screen, the starter project from `createProject.py` has one in `scripts/ui/touchControls.lua`: a stick on the left half, a look drag on the right half and a Jump button. It appears on the first touch and presses actions from code (below).

## Gamepads

Xbox, PlayStation, Switch and generic pads share one layout. In bindings use `pad:a`, `axis:leftx.left`, `axis:triggerleft`; the second pad is `@2`. The first pad also walks and looks in the default scene input.

```lua
-- fragment
local pad = katsa.gamepad.first()           -- oldest connected pad, or nil
if pad then
    pad:isDown('a')                         -- or several: pad:isDown('a', 'b')
    pad:getAxis('leftx')                    -- sticks -1 to 1, triggers 0 to 1
    pad:setVibration(0.5, 1, 0.3)           -- low motor, high motor, seconds
    if pad:hasSensor('gyro') then
        pad:setSensorEnabled('gyro', true)
        local x, y, z = pad:getSensor('gyro') -- rad/s
    end
end
katsa.gamepad.byIndex(2)                    -- the second pad
```

- Buttons: `a b x y back guide start leftstick rightstick leftshoulder rightshoulder dpup dpdown dpleft dpright` and `misc1`, `paddle1`-`paddle4`, `touchpad` where the pad has them.
- `setVibration` returns `false` when the pad cannot rumble; `setVibration(0, 0)` stops it. A new call replaces the running one.
- Scene callbacks: `gamepadadded`, `gamepadremoved`, `gamepadpressed(pad, button)`, `gamepadreleased`, `gamepadaxis(pad, axis, value)`.

## Input from code

Everything the player can do can be done by code. That is how on-screen buttons and tests work.

```lua
-- fragment
local map = scene.input.map
map:pressAction('sprint')                  -- hold an action
map:releaseAction('sprint')
map:triggerAction('jump')                  -- press and release at once
map:pressVector('left', 'right', 'forward', 'back', { -0.3, -0.5 }) -- a stick by a vector
map:setEventStrength('key:space', 1)       -- fake a device event
```

`pressVector` splits the vector into the four actions the way a real stick does, so `getVector` reads it back. A screen joystick therefore drives the same code as a gamepad.

!!! note
    Rumble, motion sensors, real multitouch and suspend/resume are verified on real devices only. The sandbox has none of them.

**Next:** [Pointers and picking](03-pointers-and-picking.md).
