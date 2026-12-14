# Interaction

Pointer buttons that make scene objects clickable.


Node index: [Button2D](#button2d), [Button3D](#button3d)

### Button2D

Pointer button for a World2D: turns clicks on its parent into events.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `includeDescendants` | boolean | `true` | — | Descendants of the parent that overflow its rectangle also count as part of the button. |
| `priority` | number | `0` | — | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |

Methods:

- `Button2D:canActivate()` — A Button2D answers pointer hits only while it is on and its target is visible.
- `Button2D:pointerCancel(id)` — Cancels a press that is held by the pointer id (default 'code') without a click. Returns false when nothing was held.
- `Button2D:tap(id, checked)` — Press and release in one go: emits press, release and click.
- `Button2D:getTarget()` — Returns the node the button acts for: its parent.
- `Button2D:pointerDown(id, checked)` — Presses the button for a pointer id (default 'code'), as a finger or the mouse would. Returns false when it cannot be pressed.
- `Button2D:pointerUp(id)` — Releases the press of a pointer id (default 'code'); a release over the button fires click. Returns false when nothing was held.

### Button3D

Pointer button for a World3D: turns clicks on its parent mesh into events.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `adornee` | node | — | — | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| `includeDescendants` | boolean | `true` | — | The whole model below the target is clickable, not only the target node. |
| `radius` | number | `32` | — | Largest distance, in world units, from the interaction source to the target's origin for a click to count. |
| `priority` | number | `0` | — | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |
| `positionSource` | node | — | — | Player position source for the Radius check, not the clicked target. None uses World3D.interactionSource. The target is Parent Mesh3D; distance is measured to its origin. No camera fallback. |

Methods:

- `Button3D:canActivate()` — Returns true when the button may be pressed: enabled, alive and, with a radius, with the player inside it.
- `Button3D:pointerCancel(id)` — Cancels a press that is held by the pointer id (default 'code') without a click. Returns false when nothing was held.
- `Button3D:tap(id, checked)` — Press and release in one go: emits press, release and click.
- `Button3D:contains(mesh)` — True when `mesh` is the target or (with `includeDescendants`) lies anywhere below it, so one button on a Node3D covers a whole model of many parts.
- `Button3D:getTarget()` — Returns the node the button acts for: its adornee, or its parent.
- `Button3D:pointerDown(id, checked)` — Presses the button for a pointer id (default 'code'), as a finger or the mouse would. Returns false when it cannot be pressed.
- `Button3D:pointerUp(id)` — Releases the press of a pointer id (default 'code'); a release over the button fires click. Returns false when nothing was held.
- `Button3D:setAdornee(node)` — Sets the adornee: the Node3D the button is attached to instead of its parent; nil clears it.

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 9 of 14

[← Audio](audio.md) · [Contents](../../book/README.md) · [2D physics →](physics2d.md)
<!-- /book:nav -->
