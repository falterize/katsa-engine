# Level editor

A map editor built only from the engine's public API, and a model for your own tools.

**You will learn**

- what the editor does,
- its controls,
- the `.katsa` location format.

## What it is

`levelEditor` is an example scene of the examples project. It touches nothing under `source/`, `native/`, `vendor/` or the engine shaders: everything the engine lacks (a scene serializer, gizmos, snapping, undo, a ZIP writer) lives in the scene. It is both a tool you can use and a large example of building a tool on Katsa.

It has the layout of a Godot-style editor: a toolbar on top, **Workspace** on the left and **Properties** on the right, a bottom dock with **Assets**, **Locations** and **Console**, and a menu bar (File, Edit, View, Create). The 3D view is a `ViewportFrame` with its own world and camera.

## Using it

- Move the camera: hold the right mouse button and fly with `W A S D`, `Q` and `E` for down and up, Shift for fast, the wheel for speed.
- Select with the left button (Ctrl adds, Shift selects a range, drag a rectangle selects what falls inside). `F` frames the selection, `Home` frames everything.
- Tools: select, move, rotate and scale (`Q W E R` when not flying), with snapping steps and World or Local space. A free move drag can snap to the surface under the pointer.
- Create with **Shift+A** or the **+** button: one searchable list of meshes, lights, cameras, triggers and colliders. Models and images import through the Assets dock.
- Undo and redo (`Ctrl+Z`, `Ctrl+Y`), duplicate, cut, copy, paste, delete, group, hide and lock through the shortcuts and context menus.
- Save and open levels (`Ctrl+S`, `Ctrl+O`), with autosave.

Every editor key is an `InputMap` action, so all of them can be rebound in the Settings window (Shortcuts); Appearance switches the dark and light theme through the [UI styler](02-ui-styler.md). On a phone every panel reads one pointer, the mouse or the first finger acting as the left button.

## `.katsa` locations

A level is exported as a `.katsa` file: a plain ZIP with a description of the objects and the assets they use, written to `editor/exports/<name>.katsa` in the save folder. *Import .katsa* adds the objects of a file to the open level as one undo step. A `.katsa` file is the same archive format that a game is packaged in ([Running and packaging](../platforms/01-running-and-packaging.md)).

## What it does not save

Properties the engine cannot serialise stay out and are listed: references between nodes that are not part of the level, runtime state and scripts. An object created in code at run time is not in the file.

!!! tip
    To build your own editor, read how the scene uses `ViewportFrame` for the view, `InputMap` for the keys, `uiStyler` for themes and `katsa.filesystem` for files: they are all public API.

**Next:** [Platforms: running and packaging](../platforms/01-running-and-packaging.md).
