# Create the project

In this tutorial you build **Coin Run**, a small 3D platformer: you run and jump over platforms, collect five coins against the clock, and the game remembers your best time. It takes about an hour and uses only nodes and a few Lua files.

**You will learn**

- how a Katsa project and a scene are laid out,
- how to build a level from nodes (`Body3D`, `Collider3D`, `Mesh3D`, lights),
- how the player, its camera and its controls are made,
- how to react to a touch with a trigger and a signal,
- how to add a system, draw text on the screen and save a value,
- how to pack the game into one file.

Every page ends with a game that runs. If you get lost, the page before it is a working state.

## What you need

The engine checkout with its native libraries built, and LuaJIT. If `luajit tools/dev/katsa.lua .` already shows a window in your checkout, you are ready; otherwise read [Install and run](../../getting-started/install.md) first.

## Create the project

From the engine folder run:

```text
python tools/project/createProject.py ../coin-run --name coin-run
```

The script makes the folder `coin-run` next to the engine. It must not exist yet and must be outside the engine folder. The name has lowercase letters, digits and hyphens.

## Run it

```text
luajit tools/dev/katsa.lua ../coin-run
```

A window opens with a red capsule on a green ground, two platforms, a sun, a sky and shadows. This is the *starter project*, and it already plays:

| Device | Move | Look | Jump | Run |
| --- | --- | --- | --- | --- |
| Keyboard and mouse | W A S D or the arrows | click the world, then move the mouse; Esc frees the cursor | Space | Shift |
| Gamepad | left stick | right stick | A | press the left stick |
| Touch screen | drag on the left half | drag on the right half | the round button | push the stick all the way |

The mouse wheel (or the d-pad) moves the camera closer or farther. Press **F3** for the statistics panel and **F2** for the editor.

Everything in this tutorial changes or adds to the starter. Keep the window open while you work: close it, edit a file, run the command again. Katsa has no build step for Lua code.

!!! info "Real hardware"
    The window, input and audio depend on your computer. The tutorial was checked by starting every step of it and by running the scripted parts; how the game *feels* (speed, jump height) is for you to judge and change.

**Next:** [How the project works](02-how-the-project-works.md).
