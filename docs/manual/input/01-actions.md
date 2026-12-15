# Actions

A game asks "is jump pressed?", not "is the space bar down?". An *action* is a name for something the player can do; its *bindings* say which keys, buttons and sticks trigger it.

**You will learn**

- how to declare actions in `conf.lua`,
- how to read them every frame,
- how the player can rebind them.

## Declare

Actions of a scene live in its `conf.lua`. They exist before your script runs and leave with the scene.

```lua
-- fragment
return {
    input = {
        jump = { 'key:space', 'pad:a' },
        left = { 'key:a', 'key:left', 'axis:leftx.left' },
        right = { 'key:d', 'key:right', 'axis:leftx.right' },
        forward = { 'key:w', 'key:up', 'axis:lefty.up' },
        back = { 'key:s', 'key:down', 'axis:lefty.down' },
        aim = { events = { 'axis:triggerleft' }, deadzone = 0.4 },
    },
}
```

Any one binding triggers the action. Join events with `+` to make a chord that needs all of them: `'key:ctrl+key:s'`.

| Binding text | Meaning |
| --- | --- |
| `key:space`, `key:a`, `key:lshift` | A keyboard key |
| `mouse:1` | A mouse button (1 left, 2 right, 3 middle) |
| `wheel:up`, `wheel:down` | One notch of the wheel |
| `pad:a`, `pad:leftshoulder` | A gamepad button |
| `axis:leftx.left`, `axis:lefty.up` | A stick pushed one way; `rightx`, `righty` for the right stick |
| `axis:triggerleft` | A trigger, 0 to 1 |
| `pad:a@2` | The same on the second gamepad only |

A typo in a binding is an error as soon as the action is defined.

## Read

`scene.input.map` is the `InputMap`. Read it in `update`:

```lua
-- fragment
local map = scene.input.map

if map:justPressed('jump') then
    player:jump()
end
local move = map:getVector('left', 'right', 'forward', 'back') -- Vector2, a stick or WASD
local turn = map:getAxis('left', 'right')                       -- -1 to 1
local sprint = map:isDown('sprint')
```

| Call | Result |
| --- | --- |
| `isDown(name)` | held now |
| `justPressed(name)`, `justReleased(name)` | true for the one frame after the change, even for a tap shorter than a frame |
| `getStrength(name)` | 0 to 1; a key gives 1, a stick gives how far it moved past the deadzone |
| `getAxis(negative, positive)` | the difference of two strengths |
| `getVector(left, right, up, down)` | a `Vector2` of length at most 1, **Y down** like the screen |
| `getWorldVector(left, right, up, down)` | the same with **Y up**, for `Node2D` and `Node3D` worlds |
| `onPressed(name, fn)` | calls `fn(name)`; returns a connection with `:disconnect()` |

Reading an action that does not exist is an error, so a misspelled name never silently reads "not pressed".

## Rebind

The map belongs to the scene manager, so a change made in a settings scene is still there in the game scene.

```lua
-- fragment
map:addEvent('jump', 'key:w')        -- one more binding
map:removeEvent('jump', 'pad:a')
map:setEvents('jump', { 'key:j' })   -- replace all bindings

-- "Press a key to change": wait for the next event and use it.
map:clearEvents('jump')
map:listenForEvent(function(event) map:addEvent('jump', event) end)

local saved = map:toData()           -- a plain table, save it with scene.data
map:loadData(saved)                  -- and load it when the game starts
```

When actions share an event, `priority` (default 0) and `consume` decide who gets it: a consuming action takes the event from every lower one, and at equal priority the longer chord wins. So `ctrl+s` does not also fire an action bound to `s`:

```lua
-- fragment
map:addAction('save', { 'key:ctrl+key:s' }, { consume = true, priority = 10 })
```

!!! tip
    Do not read devices from gameplay code (`katsa.keyboard.isDown`). Only actions can be rebound, saved and sorted by priority.

**Next:** [Devices](02-devices.md).
