-- InputMap: named actions bound to keys, mouse buttons, the wheel, gamepad buttons and gamepad axes.
-- Game code asks for an action by name and never for a device:
--
--   map:addAction('jump', { 'key:space', 'pad:a' })
--   map:addAction('left', { 'key:a', 'axis:leftx.left' })
--   map:addAction('save', { 'key:ctrl+key:s' })
--   if map:justPressed('jump') then ... end        -- true for the one update after the press
--   local x = map:getAxis('left', 'right')         -- -1..1
--
-- An action has a list of bindings; any one of them triggers it. A binding is one event or a chord
-- of events joined by `+` that must all be held. An event is one string:
--   key:<name>   mouse:<button>   wheel:up|down   pad:<button>
--   axis:<axis>.<direction>       leftx/rightx .left|.right, lefty/righty .up|.down
--   axis:triggerleft              the triggers are axes with one direction (as in SDL and Godot)
-- Gamepad events take `@<n>` to name the n-th pad (`pad:a@2`); without it any pad counts. A bare
-- name means a key, but a chord needs the prefix of every part (`key:ctrl+key:s`). A binding can be
-- a table `{ 'axis:leftx.left', deadzone = 0.4 }` to override the action's deadzone for it.
-- Strings are the only representation, so a map saves and loads as plain data (`toData` /
-- `loadData`).
--
-- Devices feed the map through `setEventStrength(event, strength, pad)`; the owner (the scene
-- manager) calls `update()` once per frame before gameplay reads it, which publishes the edges
-- `justPressed` / `justReleased` and runs the listeners registered with `onPressed` / `onReleased`.
local InputMap = require('./class')
require('./events')
require('./actions')
require('./devices')
require('./queries')
require('./persistence')

return InputMap
