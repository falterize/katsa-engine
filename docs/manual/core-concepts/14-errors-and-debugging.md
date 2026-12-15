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

You have now seen the core of Katsa. The next sections explain one area each.
