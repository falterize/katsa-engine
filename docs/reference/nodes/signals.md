# Node signals

Every signal the engine emits on its own, by node class. A signal is a field of the node:
`node.click:connect(function(...) end)`; the callback receives the arguments in the **Arguments**
column. A signal name is case sensitive, and reading a name the class does not declare
(`node.clicked`) is nil, so connecting to it fails at once. The signal of one attribute, property or
clip marker comes from `node:getAttributeSignal(name)`, `node:getPropertySignal(key)` and
`track:getMarkerSignal(name)`. Your own signals are declared on your node class
(`signals = { 'opened', 'closed' }`), see [node lifecycle](../../guides/development/nodeLifecycle.md).

## Every node

| Signal | Arguments | When |
| --- | --- | --- |
| `started` | `node` | The node began to run (its `start` ran after it joined the tree) |
| `destroying` | `node` | `destroy()` was called; `node.parent` is already nil |
| `parentChanged` | `parent`, `oldParent` | The node was reparented |
| `descendantAdded` | `node` | A node joined below this one (only emitted while something is connected) |
| `attributeChanged` | `name`, `value` | `setAttribute` changed an attribute |
| `getAttributeSignal(name)` | `value` | The same, for one attribute |
| `propertyChanged` | `key`, `value`, `component` | The editor wrote a property |
| `getPropertySignal(key)` | `value`, `component` | The same, for one property |

## UI and interaction

| Class | Signal | Arguments | When |
| --- | --- | --- | --- |
| Any pressed UI node | `click` | `node`, `x`, `y`, `id` | A pointer released over the node it pressed |
| Button2D, Button3D | `press` | `node`, `id`, `target` | The button was pressed (pointer or `button:pointerDown()`) |
| Button2D, Button3D | `release` | `node`, `id`, `target` | A held press ended |
| Button2D, Button3D | `click` | `node`, `id`, `target` | A release over the button |
| Button2D, Button3D | `cancel` | `node`, `id`, `target` | A held press was cancelled without a click |
| Slider (UI) | `changed` | `value`, `slider` | The value changed |
| TextBox | `textChanged` | `box`, `text` | The text changed |
| TextBox | `submitted` | `box`, `text` | Enter (or Ctrl+Enter in a multi line box) |
| TextBox | `focused` | `box` | The box took keyboard focus |
| TextBox | `focusLost` | `box` | The box lost focus |
| TileMap | `cellPointer` | `phase`, `x`, `y`, `id` | A pointer acted on a cell |
| VideoFrame | `finished` | `video` | Playback reached the end |
| VideoFrame | `restarted` | `video` | A looping video started over |
| ImGuiLayer | `gui` | `ig` | Draw ImGui widgets here |

## Windows

| Signal | Arguments | When |
| --- | --- | --- |
| `opened` | `window` | The window opened |
| `closeRequested` | — | The user closed the window and something is connected: the game decides (without a listener the window just closes) |
| `closed` | — | The window closed |
| `resized` | `width`, `height` | The size changed |
| `draw` | `window` | The window draws a frame |

A Window also emits the window events it receives under their katsa names: `mousepressed`,
`mousemoved`, `mousereleased`, `wheelmoved`, `touchpressed`, `touchmoved`, `touchreleased`,
`textinput`, `keypressed`, `keyreleased`, `filedropped` and `gamepadadded`, `gamepadremoved`,
`gamepadpressed`, `gamepadreleased`, `gamepadaxis`. The events `focus` and `visible` are the signals
`focusChanged` and `visibilityChanged` (a Window has the property `visible` and the method
`focus`); see [windows](../../guides/katsa/windows.md).

## Animation

| Class | Signal | Arguments | When |
| --- | --- | --- | --- |
| AnimationTrack | `started`, `stopped`, `completed` | `track` | Playback state changes |
| AnimationTrack | `marker` | `name`, `value`, `track` | A clip marker was passed |
| AnimationTrack | `getMarkerSignal(name)` | `value`, `track` | The same, for one marker |
| AnimationTree | `stateChanged` | `machine`, `from`, `to` | A state machine changed state (names) |
| Ramp | `started`, `completed`, `stopped`, `resumed` | `track` | Playback state changes |

## Physics

| Class | Signal | Arguments | When |
| --- | --- | --- | --- |
| Body3D | `contactBegin`, `contactEnd` | `otherNode`, `contact` | Two shapes started or stopped touching |
| Body3D | `triggerEnter`, `triggerExit` | `otherNode` | A body entered or left a trigger |
| Body2D | `collisionEnter`, `collisionExit` | `otherNode`, `contact` | Solid contact began or ended |
| Body2D | `collisionHit` | `otherNode`, `contact` | A hit; the event carries the normal impulse |
| Body2D | `triggerEnter`, `triggerExit` | `otherNode`, `contact` | A sensor was entered or left |
| Constraints | `broken` | the constraint (2D joints: reaction force and torque) | The constraint broke |

## Navigation

| Class | Signal | Arguments | When |
| --- | --- | --- | --- |
| NavAgent3D | `arrived` | — | The agent reached its target |
| NavAgent3D | `pathFailed` | — | No path was found |
| NavAgent3D | `linkReached` | `link` | The agent crossed a navigation link |

## Scene

The scene (not a node) emits `created`, `ready`, `presentation`, `update`, `beforeUpdate`,
`afterUpdate`, `beforeUI`, `afterUI`, `afterRender`, `resize`, `pause`, `exit`, `release` and
input signals such as `pointerreleased`, `pointercancelled`, `keyreleased` and `mousebutton`. See
[the frame loop](../../guides/development/frameLoop.md).

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 14 of 14

[← Plugin nodes](plugins.md) · [Contents](../../book/README.md) · [katsa API reference →](../api/README.md)
<!-- /book:nav -->
