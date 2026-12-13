# Workspace editor

The Workspace is the engine's runtime inspector: a drawer with the live node tree and the properties of the
selected node. It is a debugging tool, not a scene editor: changes last until the scene ends, source files are
never rewritten, and there is no undo stack or scene serialization (a scene that wants those builds them, as the
`levelEditor` example does, see [Level editor](../development/levelEditor.md)).

## Opening it

Open the side tab or press **F2**. Opening and closing use real time, take 0.25 seconds and can reverse in the
middle of the motion. The tree shows the `World3D`, the scene's `World2D` with its `CanvasGroup` hierarchy,
`BillboardUI` children and the Lighting settings; the editor's own `CanvasGroup` is left out. Branches
collapse, and both panes scroll by touch and mouse wheel.

## Editing properties

Select a node to see its public properties, grouped by the inspector schema. Boolean buttons toggle directly.
Number, string and vector-component buttons open an input field: **Apply** or Enter commits, **Cancel** or
Escape drops the edit. On Android the native keyboard opens, and `Camera3D` movement is suspended while you type.
Validation rejects non-finite numbers, ranges outside the property's limits and conflicting mesh names.

- `UICorner` and `UIStroke` lengths display Scale and Offset; a `UDim2` shows two pairs.
- A `Ramp` edits stops live (alpha, RGB or HEX), with Add, Remove and a deep Cancel.
- Image and decal mode controls reveal only the settings that apply and keep the inactive values.
- Node-reference properties (`Adornee`, `positionSource`, constraint attachments) have node pickers; `Parent`
  is read-only. `Button3D` nodes expose `radius`, `enabled` and `positionSource`.
- Custom node classes registered in a world supply `propertySchema` descriptors to the same inspector
  ([Plugins](../development/plugins.md), [Node authoring](../development/nodeAuthoring.md)).
- Renames update `World3D.byName` and `BillboardUI` adornee references. Position and rotation edits teleport
  rigid bodies through the physics backend.

**Local shadows** switches the sun off and enables local shadow mapping. New local lights cast shadows by
default; an explicit `castShadow = false` stays off. Lighting settings and light flags can also be edited alone.

## What it cannot change

- Collider size and scale of a live body: they need a rebuild, so the property editor rejects them.
- `World3D` keeps its fixed physical coordinate system; its transform fields are not shown.
- A value driven by a script, controller or animation is overwritten by its owner on the next frame.
- GPU objects, callbacks and caches are not editable.

<!-- book:nav -->
---
**Katsa book** · chapter 10, Tools and workflow · page 1 of 13

[← multiplayerCars: the networked sample scene](../development/multiplayerCars.md) · [Contents](../../book/README.md) · [Level editor scene (`levelEditor`) →](../development/levelEditor.md)
<!-- /book:nav -->
