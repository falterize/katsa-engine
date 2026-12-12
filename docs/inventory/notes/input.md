# Input: InputMap, pointers, clicks

Sources: `source/engine/input/inputMap/*.lua`, `input/input.lua`, `ui/input/interaction.lua`,
`components/interaction/pointerVerbs.lua`, `nodes/interactions/button{2D,3D}.lua`,
`world/simulation/picking.lua`.

## InputMap (actions)

One shared map per scene manager (`scene.input.map`); bindings survive scene changes. A scene adds
defaults with `conf.lua` `input = { jump = { 'key:space', 'pad:a' }, ... }` (`addMissing`: never
overwrites what the player rebound; the scene's own actions leave the map when it ends).

Action definition: a binding list, or `{ events = {...}, deadzone = 0..1 (0.2), priority = n (0),
consume = bool (false) }`; a bare number is the deadzone. A binding is one event or a chord
(`key:ctrl+key:s`), optionally `{ 'axis:leftx.left', deadzone = 0.4 }`.

Event text: `key:<name>` (a bare name means key), `mouse:<button number>`, `wheel:up|down`,
`pad:<button>[@n]` (`a b x y back guide start leftstick rightstick leftshoulder rightshoulder dpup
dpdown dpleft dpright misc1 paddle1..4 touchpad`), `axis:<axis>.<direction>[@n]` (`leftx` .left/.right,
`lefty` .up/.down, `rightx`, `righty`; `triggerleft`/`triggerright` have no direction). `@n` is the
1-based gamepad number. Constructors checked while typing: `InputMap.event.key/mouse/wheel/pad/axis`.

Queries (read once per frame after `update`): `isDown`, `justPressed`, `justReleased`,
`getStrength` (after deadzone, 0..1), `getRawStrength`, `getAxis(neg, pos)` (-1..1),
`getVector(left, right, up, down [, out])` (Y down), `getWorldVector(...)` (Y up, for Node2D/Node3D
worlds), `pressVector`/`releaseVector` (on-screen sticks), `onPressed(name, cb)`/`onReleased` (return
a connection with `:disconnect()`; callbacks run in `update`).

Editing: `addAction` (error if it exists), `addMissing`, `removeAction`, `setEvents` (rebind),
`addEvent`, `removeEvent`, `clearEvents`, `getEvents`, `getActions`, `hasAction`, `setDeadzone`/
`getDeadzone`, `setPriority`/`getPriority`, `setConsume`/`getConsume`, `configure(name, options)`.
Arbitration: a *consuming* action takes an event from every lower-ranked action (higher priority
wins; equal priority: the longer chord, so `ctrl+s` beats `s`); non-consuming actions are never
blocked by their own settings.

Code-driven input: `pressAction(name, strength)`, `releaseAction`, `triggerAction` (press + release
in one frame), `setEventStrength`, `tapEvent`, `setAxisValue`, `pollGamepads`.
Rebinding UI: `listenForEvent(cb)` (the next pressed event goes to `cb` and to no action),
`cancelListen`. Saves: `toData()` / `loadData(data)` (actions not in the data keep their defaults),
`reset()` releases everything silently.

Developer tool hotkeys are actions `tool.<id>` (see `debug/toolKey.lua`).
`scene.input:trigger(name)` presses an InputMap action, or falls back to the scene's controller.

## The controller (scene.input.controller)

`Input` routes pointers/keys/gamepad to an optional *controller* table with any of `claimPress`,
`pressWorld`, `move`, `release`, `cancel`, `reset`, `typing`, `blocked`, `update`, `draw`,
`keypressed`, `keyreleased`, `gamepadpressed`, `gamepadreleased`, `trigger`, each called as
`controller:name(input, ...)`. The engine does not decide how a scene walks or looks; the examples
install their own (`game/runtime/input/controller.lua`). Text focus first: a focused `TextBox` gets
keys and text before anything else.

## Clicking things

**UI nodes** (screen UI, Node2D worlds, SurfaceUI, BillboardUI): connect to the node:

    button:connect('click', function(node, x, y, id) ... end)

Phases emitted by `UI:pointer`: `press`, `move`, `release`, `cancel`, `enter`, `leave`, `hover`;
`click` follows a `release` that lands inside the node. Arguments are `(node, x, y, id)`; `id` is
`'mouse'`, a touch id or `'code'`. Nothing is delivered to a node (and the phase becomes `cancel`)
when it or an ancestor is destroyed, not visible, not `enabled`, not `interactable`, on a hidden
layer group or fully transparent. `node:press(id)`, `release`, `click` simulate a touch from code.
Widget signals: `Slider` `changed(value, slider)`; `TextBox` `textChanged(box, text)`,
`focused(box)`, `focusLost(box)`, `submitted(box, text)`.

**3D objects**: put a `Button3D` under the `Mesh3D` or `Node3D` (a whole model with
`includeDescendants`). Signals `press`, `release`, `click`, `cancel`, callback `(pointerId, target)`
(different order than UI nodes, see F-5). A click only activates when the object is visible, the
button enabled and the player is within `radius` world units (measured from `positionSource` or
`World3D.interactionSource` to the target origin). Competing buttons answer by `priority`, then
creation order. Picking is a ray against rendered triangles (`canQuery ~= false`, visible,
opacity > 0, seen by the camera's layer group).
`Button2D` does the same for Node2D/UI parents.

## Not yet verified (to check by running code)

- exact semantics of `hover` vs `enter`/`leave`, `move` on touch;
- Button2D/Button3D `adornee` / `radius` visibility in the inspector (the inventory shows hints of
  other classes on them).
