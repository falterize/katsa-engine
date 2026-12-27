# engine.input.inputMap

*Модуль API*

Входные действия: объявляйте действия с привязками, читайте их как нажатие, удержание или ось, с приоритетом и поглощением.

<!-- generated:begin -->
Engine module `source.engine.input.inputMap`.

## `addAction`

Source: source/engine/input/inputMap/actions.lua:77

    function InputMap:addAction(name, events, options)

Defines an action; `options` is described at `configure`. Defining a name twice is an error:
use `setEvents` to rebind.

## `addEvent`

Source: source/engine/input/inputMap/actions.lua:222

    function InputMap:addEvent(name, event)

Adds one binding (a string or `{ text, deadzone = n }`); binding the same one twice is harmless.

## `addMissing`

Source: source/engine/input/inputMap/actions.lua:101

    function InputMap:addMissing(definitions)

Adds the actions of `definitions` (the toData format) that do not exist yet and returns their
names. Rebinding the player made is kept: a scene's defaults never overwrite an action.

## `cancelListen`

Source: source/engine/input/inputMap/devices.lua:247

    function InputMap:cancelListen()

NO COMMENT

## `clearEvents`

Source: source/engine/input/inputMap/actions.lua:252

    function InputMap:clearEvents(name)

Removes every binding of an action but keeps the action (a rebinding screen starts here).

## `configure`

Source: source/engine/input/inputMap/actions.lua:57

    function InputMap:configure(name, options)

Applies the options of an action: `deadzone` (0..1, default 0.2) is how far an axis must travel
before a binding counts as down; `priority` (default 0) and `consume` (default false) decide who
gets an event that several actions share (see `setPriority`). A bare number is the deadzone.

## `getActions`

Source: source/engine/input/inputMap/actions.lua:204

    function InputMap:getActions()

NO COMMENT

## `getAxis`

Source: source/engine/input/inputMap/queries.lua:89

    function InputMap:getAxis(negative, positive)

`positive` minus `negative`, -1..1: map:getAxis('left', 'right').

## `getConsume`

Source: source/engine/input/inputMap/actions.lua:196

    function InputMap:getConsume(name)

NO COMMENT

## `getDeadzone`

Source: source/engine/input/inputMap/actions.lua:170

    function InputMap:getDeadzone(name)

NO COMMENT

## `getEvents`

Source: source/engine/input/inputMap/actions.lua:213

    function InputMap:getEvents(name)

The binding texts of an action (a copy): 'key:space', 'key:ctrl+key:s', 'pad:a@2'.

## `getPriority`

Source: source/engine/input/inputMap/actions.lua:186

    function InputMap:getPriority(name)

NO COMMENT

## `getRawStrength`

Source: source/engine/input/inputMap/queries.lua:84

    function InputMap:getRawStrength(name)

Strength before the deadzone, 0..1: what a stick reports. `getVector` works on it.

## `getStrength`

Source: source/engine/input/inputMap/queries.lua:79

    function InputMap:getStrength(name)

0 while up; keys give 1, an axis gives its travel past the deadzone rescaled to 0..1.

## `getVector`

Source: source/engine/input/inputMap/queries.lua:116

    function InputMap:getVector(left, right, up, down, out)

A vector from four actions (x = right - left, y = down - up), as Godot's Input.get_vector:
the deadzone cuts the vector as a whole (round, not square), the length is at most 1, so a stick
pushed a little left and up gives a short vector pointing there. Fills `out` (an array {x, y})
or returns a new Vector2. Y grows downwards like the screen; for a Y-up world use getWorldVector.

## `getWorldVector`

Source: source/engine/input/inputMap/queries.lua:126

    function InputMap:getWorldVector(left, right, up, down, out)

The same vector with Y up (y = up - down), the axes of Node2D and Node3D worlds.

## `hasAction`

Source: source/engine/input/inputMap/actions.lua:200

    function InputMap:hasAction(name)

NO COMMENT

## `isDown`

Source: source/engine/input/inputMap/queries.lua:62

    function InputMap:isDown(name)

NO COMMENT

## `justPressed`

Source: source/engine/input/inputMap/queries.lua:68

    function InputMap:justPressed(name)

True for the update that follows the press (`justReleased` likewise), even when the key was
released again before that update.

## `justReleased`

Source: source/engine/input/inputMap/queries.lua:73

    function InputMap:justReleased(name)

NO COMMENT

## `listenForEvent`

Source: source/engine/input/inputMap/devices.lua:236

    function InputMap:listenForEvent(callback)

Calls `callback(event)` once with the next pressed event, for "press a key to rebind". The event
is consumed: no action sees it. Returns false while another listen is waiting.

## `loadData`

Source: source/engine/input/inputMap/persistence.lua:52

    function InputMap:loadData(data)

Defines or rebinds every action of `data` (the format of toData). Actions of the map that
`data` does not mention stay as they are, so a save from an older version keeps new actions at
their defaults. An option an entry leaves out is its default, as toData writes it, so a save
that put an option back to its default restores it over the scene's value.

## `new`

Source: source/engine/input/inputMap/actions.lua:10

    function InputMap.new(definitions)

NO COMMENT

## `normalize`

Source: source/engine/input/inputMap/events.lua:227

    function InputMap.normalize(event)

Returns the canonical text of a binding string or raises an error naming the bad part.

## `onPressed`

Source: source/engine/input/inputMap/queries.lua:54

    function InputMap:onPressed(name, callback)

Runs `callback(name)` when the action is pressed. Returns a connection with :disconnect().

## `onReleased`

Source: source/engine/input/inputMap/queries.lua:58

    function InputMap:onReleased(name, callback)

NO COMMENT

## `pollGamepads`

Source: source/engine/input/inputMap/devices.lua:191

    function InputMap:pollGamepads(gamepads)

Reads every connected pad for the axes some action listens to. `gamepads` is katsa.gamepad
(getCount, byIndex). Pads that disappeared read zero once, so no direction stays stuck.

## `pressAction`

Source: source/engine/input/inputMap/devices.lua:215

    function InputMap:pressAction(name, strength)

Code-driven input, for on-screen buttons and tests: the action behaves as if one of its own
bindings was pressed, whatever it is bound to. `strength` is 0..1 (default 1) like an axis.
Pressed from code stays down until `releaseAction`, independent of real devices.

## `pressVector`

Source: source/engine/input/inputMap/queries.lua:137

    function InputMap:pressVector(left, right, up, down, vector)

Sets four actions from a vector (an array or Vector2), the way a stick would: `{ -0.3, -0.5 }`
presses `left` at 0.3 and `up` at 0.5. For on-screen sticks; `releaseVector` lets go.

## `rearbitrate`

Source: source/engine/input/inputMap/devices.lua:121

    function InputMap:rearbitrate()

After a priority or consume change: every action is recomputed against the new ranking.

## `refresh`

Source: source/engine/input/inputMap/devices.lua:104

    function InputMap:refresh(action)

Refreshes an action; a consuming one also refreshes the actions that share its events, because
it may have just taken them (or given them back).

## `releaseAction`

Source: source/engine/input/inputMap/devices.lua:222

    function InputMap:releaseAction(name)

NO COMMENT

## `releaseSceneActions`

Source: source/engine/input/inputMap/actions.lua:133

    function InputMap:releaseSceneActions(names)

The scene that declared `names` (useSceneActions) closed: an action no open scene declares
any more leaves the map.

## `releaseVector`

Source: source/engine/input/inputMap/queries.lua:146

    function InputMap:releaseVector(left, right, up, down)

NO COMMENT

## `removeAction`

Source: source/engine/input/inputMap/actions.lua:256

    function InputMap:removeAction(name)

NO COMMENT

## `removeEvent`

Source: source/engine/input/inputMap/actions.lua:237

    function InputMap:removeEvent(name, event)

NO COMMENT

## `reset`

Source: source/engine/input/inputMap/persistence.lua:9

    function InputMap:reset()

Releases everything (focus loss, scene change) without publishing release edges.

## `setAxisValue`

Source: source/engine/input/inputMap/devices.lua:168

    function InputMap:setAxisValue(axis, value, pad)

A gamepad axis value -1..1 becomes the events of its two directions (a trigger has one).

## `setConsume`

Source: source/engine/input/inputMap/actions.lua:190

    function InputMap:setConsume(name, consume)

NO COMMENT

## `setDeadzone`

Source: source/engine/input/inputMap/actions.lua:159

    function InputMap:setDeadzone(name, deadzone)

NO COMMENT

## `setEventStrength`

Source: source/engine/input/inputMap/devices.lua:131

    function InputMap:setEventStrength(event, strength, pad)

Device input: `strength` 0 releases the event, 1 is a plain press, axes pass their travel.
`pad` is the gamepad number (1-based) for pad and axis events. While `listenForEvent` waits,
the first pressed event goes to the listener and reaches no action.

## `setEvents`

Source: source/engine/input/inputMap/actions.lua:146

    function InputMap:setEvents(name, events)

Replaces every binding of an action (the rebinding call).

## `setPriority`

Source: source/engine/input/inputMap/actions.lua:178

    function InputMap:setPriority(name, priority)

When several actions are bound to the same event, a *consuming* action takes it from every
action that ranks lower: the higher `priority` wins, and at equal priority the longer chord
(`ctrl+s` beats `s`). Actions that do not consume are never blocked by their own settings, so by
default nothing changes; priority only matters against a consuming action.

## `tapEvent`

Source: source/engine/input/inputMap/devices.lua:207

    function InputMap:tapEvent(event)

A momentary event (a wheel notch): pressed and released at once.

## `toData`

Source: source/engine/input/inputMap/persistence.lua:26

    function InputMap:toData()

Plain data for save files: { jump = { 'key:space', 'pad:a' }, aim = { events = {...}, deadzone = 0.4,
priority = 10, consume = true } }; settings at their defaults are left out. A binding with its own
deadzone is `{ 'axis:leftx.left', deadzone = 0.4 }`.

## `triggerAction`

Source: source/engine/input/inputMap/devices.lua:230

    function InputMap:triggerAction(name)

Press and release in one go: the action reports `justPressed` and `justReleased` next update.

## `update`

Source: source/engine/input/inputMap/queries.lua:14

    function InputMap:update()

Publishes the edges collected since the last call and runs the listeners. Call once per frame,
before gameplay reads the map.

## `useSceneActions`

Source: source/engine/input/inputMap/actions.lua:116

    function InputMap:useSceneActions(definitions)

A scene's `settings.input`: adds the missing actions like addMissing and counts every scene
that declares an action a scene added, so `releaseSceneActions` keeps it while another scene
(the next one of a switch, which opens before the old one closes) still declares it. Actions
that existed before (project actions) are not counted and stay. Returns the counted names.
<!-- generated:end -->
