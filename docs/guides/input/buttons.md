# Button2D and Button3D

Both are invisible components: put one under a node and that node becomes clickable. They share
settings and signals, so 2D and 3D code reads the same. A button has no look of its own; the
node it sits under (its **target**) is what the pointer hits.

## Settings

| Setting | Meaning |
| --- | --- |
| `enabled` | Off: the target is not clickable. |
| `priority` | The order in which the buttons under one click are called: higher first, equal priorities in creation order. Every button under the click still answers; priority only sets who is called first. |
| `includeDescendants` | On (default): everything below the target counts, so one button on a model, a `Node2D` or a physics body covers all its parts. Off: only the target itself. |

`Button3D` adds:

| Setting | Meaning |
| --- | --- |
| `adornee` | Another `Node3D` to click instead of the parent (`button:setAdornee(node)`). |
| `radius` | How close the player must be, in world units (default 32). The distance is measured to the target's origin, not to the edge of its model. |
| `positionSource` | The `Node3D` the distance is measured from. When empty the world's interaction source is used (`world:setInteractionSource(node)`). There is no camera fallback: without a source the button never activates. |

A button answers only while it can be used: it is `enabled`, its target is visible and, for
`Button3D`, the source is inside `radius`. `button:canActivate()` tells which.

## Signals

`press`, `release`, `click` and `cancel`, each with `(button, pointerId, target)`.

- A pointer that goes down on the target emits `press`.
- Letting go over the same target emits `release` and then `click`.
- Letting go elsewhere emits `cancel` and no click. A `Button3D` press also cancels when the
  pointer travels more than about 8 pixels (a drag, for example turning the camera, is not a click).
- Every finger and the mouse are separate pointers, each with its own id (`'mouse'` for the mouse),
  so two fingers can hold two buttons at the same time.

Code can do the same without a pointer: `button:pointerDown(id)`, `button:pointerUp(id)`, `button:pointerCancel(id)`
and `button:tap(id)` (press and release in one go). The id defaults to `'code'`. Each returns
`false` when nothing happened: the button cannot be activated, or there was no press to release.

```lua
-- A text button: `ui:labelButton` builds a Label with the theme button look, a Button2D inside
-- (uiStyler finds every button with the 'Button2D' selector).
local quit = ui:labelButton({ text = 'Quit' }, ui.content)

-- The same by hand:
local play = ui:create('Label', { text = 'Play', size = { 0, 160, 0, 48 } }, ui.content)
ui:create('Button2D', {}, play).click:connect(function(button, id, target)
    startGame()
end)

-- A physical 2D object: its UI children are the hit area while it moves.
ui:create('Button2D', {}, body).click:connect(function() end)
```

```lua
-- A 3D button on a model: clickable when the player stands within 4 units.
world:setInteractionSource(player)
local door = world:create('Button3D', { radius = 4 }, doorModel)
door.click:connect(function(button, id, target)
    openDoor(target)
end)
```

## What can be a target

`Button2D` works on UI nodes (Frame, Label, ImageRect...), `Node2D`, `Body2D` and plain nodes of
a screen `World2D`. A `Node2D` or `Body2D` is hit through the UI nodes below it; a bare
`Collider2D` without a visual child is not picked. `Button3D` targets a `Node3D`; its meshes are
hit through the world's pointer picking, so a mesh that is hidden or outside the camera cannot
be clicked, and a screen UI node over it takes the click first.

A button sets the field its target looks up when the pointer lands on it, so a target has one
`Button2D`; destroying the button releases it. A button needs a parent: `Button2D` without one
is an error.

<!-- book:nav -->
---
**Katsa book** · chapter 8, Input · page 4 of 4

[← Gamepads, vibration and gyro](gamepad.md) · [Contents](../../book/README.md) · [katsa.net: transport →](../katsa/net.md)
<!-- /book:nav -->
