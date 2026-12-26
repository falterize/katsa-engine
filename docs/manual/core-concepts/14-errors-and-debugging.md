# Errors and debugging

What happens when something is wrong, and how to find out why.

**You will learn**

- what the error screen shows,
- how to read the console and the statistics,
- the checks you can run before you ship.

## The error screen

An error in your code opens one **red error screen**. It says what went wrong, in which node or object, its parent and world, the file and the line, and the full stack. The same text is saved to `last-error.txt` in the save folder (the last ten errors are kept). Read the first lines of the stack: they name your file.

The most common ones:

| Message | Meaning |
| --- | --- |
| `UI widgets require a CanvasGroup or BillboardUI ancestor` | A `Label` or `Frame` was created with no parent in a World2D. Pass `world.content` as the parent. |
| `attempt to index a nil value` at a `find` | The node is not there (a misspelled name, or a different parent). Print `node:getChildren()`. |
| `bad argument ... to 'tonumber'` after `read` | `read` returns two values; take the first one. |

### Reading a message

Every engine error says what it is about, so you do not have to guess:

- **The node**, by its path from the world and its class: `Cannot place World3D/Crate/Hitbox (Collider3D) under World3D/Props (Folder): Collider3D requires a Body3D parent`. A node that cannot be created is named by class and name: `Cannot create Mesh3D "Rock": ...`. An error from a node's method starts with the node: `World2D/Camera (Camera2D): zoom must be finite and positive, got 0`.
- **The value it got**, after `got`: `Body3D.mass must be a finite number, got string "fast"`, `table {1, 2}`, `nil`.
- **The file and the part of it**: `Cannot import model "assets/models/rock.obj": line 4 ("f 1 2 7"): position index 7 is out of range`; for glTF the mesh, primitive, animation channel or accessor; for saves the file, the sizes and the limit; for shaders the file and the line.
- **The stack** down to your line: the error screen and `last-error.txt` show it in full.

Errors that do not stop the game (a broken shader, a missing image or model) go to the error journal: the console line names the node and the file too, and the object is drawn without the broken part.

Wrong hierarchies and paths give a **warning** that says what to do (a `Body3D` under a `Mesh3D`, `require` with slashes), not a silent failure.

## The tools

- **F1** the console: log output and commands.
- **F2** the Workspace: look at the running tree and edit values.
- **F3** the statistics: where the frame time goes (scene update, physics, drawing).
- **F4** the debug panel: shadow view, normal view, physics shapes.

For physics problems turn on `world:find('Environment').debug.physics.enabled = true` to see the colliders. A body that "does not collide" is usually missing a `Collider3D`, or its collider is a trigger.

## Before you ship

- `luajit tools/dev/katsa.lua ../my-game --smoke-test` starts the project, runs ten frames, loads every class and fails if the scene wrote an error.
- `KATSA_SMOKE_FRAMES=300` runs more frames, and `KATSA_SMOKE_SHOT=shot.png` saves the last frame as an image into the save folder: a quick way to look at a game on a machine with no display.
- Run it on every platform you ship to: the engine's tests run on software OpenGL, so only a device shows the real speed and look.

**Next:** [Screenshots and recording](15-screenshots-and-recording.md).
