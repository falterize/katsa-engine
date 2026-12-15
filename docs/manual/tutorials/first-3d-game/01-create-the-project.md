# Your first 3D game: create the project

In this tutorial you build **Coin Run**, a small 3D platformer: you run and jump over platforms, collect five coins, see a coin counter and a timer result on the screen, and the game remembers your best time. It takes about an hour and uses only nodes and a few Lua files.

**You will learn**

- how a Katsa project and a scene are laid out,
- how to build a level from nodes (`Body3D`, `Collider3D`, `Mesh3D`, lights),
- how the player moves and how input actions work,
- how to react to a collision with a trigger,
- how to draw text on the screen and how to save a value,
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

A window opens with a red capsule on a green ground, a sun, a sky and shadows. Walk with **W A S D** (or the arrow keys, or a gamepad stick) and jump with **Space**. Press **F3** for the statistics panel. The camera follows the capsule from behind.

This is the *starter project*. Everything in this tutorial changes or adds to it. Keep the window open while you work: close it, edit a file, run the command again. Katsa has no build step for Lua code.

!!! info "Real hardware"
    The window, input and audio depend on your computer. The tutorial was checked by starting every step of it and by running the scripted parts; how the game *feels* (speed, jump height) is for you to judge and change.

**Next:** [How the project works](02-how-the-project-works.md).
