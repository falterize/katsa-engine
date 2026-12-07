# Interaction

Pointer buttons that make scene objects clickable.


Node index: [Button2D](#button2d), [Button3D](#button3d)

### Button2D

Pointer button for a World2D: turns clicks on its parent into events.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `includeDescendants` | boolean | `true` | — | Button3D: the whole model below the target is clickable, not only the target node. Button2D: descendants overflowing the parent rectangle also count. |
| `priority` | number | `0` | — | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |

Methods:

- `Button2D:canActivate()` — A Button2D answers pointer hits only while it is on and its target is visible.
- `Button2D:cancel(id)`
- `Button2D:click(id, checked)`
- `Button2D:getTarget()`
- `Button2D:press(id, checked)`
- `Button2D:release(id)`

### Button3D

Pointer button for a World3D: turns clicks on its parent mesh into events.

Base class and inherited properties: [Node](core.md#node).

| Property | Type | Default | Range / options | Description |
| --- | --- | --- | --- | --- |
| `adornee` | node | — | — | Independent spatial support in this World3D. Parent still owns the node. Removed support hides it until a new reference or explicit None is chosen. |
| `includeDescendants` | boolean | `true` | — | Button3D: the whole model below the target is clickable, not only the target node. Button2D: descendants overflowing the parent rectangle also count. |
| `radius` | number | `32` | — | UICorner: Vector2 Scale/Offset relative to the shorter side, clamped to half that side. Button3D: world-unit distance from interaction source to Mesh3D origin. |
| `priority` | number | `0` | — | Ranking when nodes compete for one role (the main sun among directional lights, the detectors answering one click): higher goes first, equal priorities fall back to the usual order. |
| `positionSource` | node | — | — | Player position source for the Radius check, not the clicked target. None uses World3D.interactionSource. The target is Parent Mesh3D; distance is measured to its origin. No camera fallback. |

Methods:

- `Button3D:canActivate()`
- `Button3D:cancel(id)`
- `Button3D:click(id, checked)`
- `Button3D:contains(mesh)` — True when `mesh` is the target or (with `includeDescendants`) lies anywhere below it, so one button on a Node3D covers a whole model of many parts.
- `Button3D:getTarget()`
- `Button3D:press(id, checked)`
- `Button3D:release(id)`
- `Button3D:setAdornee(node)`

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 9 of 13

[← Audio](audio.md) · [Contents](../../book/README.md) · [2D physics →](physics2d.md)
<!-- /book:nav -->
