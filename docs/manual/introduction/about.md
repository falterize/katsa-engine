# About Katsa

Katsa is an open source 2D and 3D game engine. You write games in **Lua**; the engine runs them on its own **LuaJIT and OpenGL** runtime.

**You will learn**

- what Katsa is made of,
- how a game is organized, in one picture,
- where to go next.

## What it is

Katsa gives you a *tree of nodes*. A game is a set of **scenes**, and a scene creates nodes: meshes, lights, cameras, bodies, sounds, buttons, particles. The engine draws the tree, simulates its physics, plays its sounds and routes the input. Your code decides what exists and what happens.

Under the Lua code there is a small native layer (the window and input through SDL2, audio through OpenAL Soft, 2D physics with Box2D, 3D physics with Jolt or Oimo, networking with ENet). You normally never touch it.

## One game, in one picture

```text
project (a folder)              conf.lua: title, save identity, first scene
  scene (a folder)              main.lua: create / update / destroy
    scripts/ nodes/ assets/     your Lua code and files
      node tree                 World3D { meshes, bodies, lights, camera, World2D { widgets } }
```

A scene is a folder with a `main.lua`. A project is a folder with a `conf.lua` and scenes. A running scene owns one `World3D` (the 3D space) and, inside it, one `World2D` (the screen).

## Why Lua and no build step

You edit a `.lua` file and run the game again. There is no compiler between your code and the window. The same files run on desktop, and are packed into one `.katsa` file to ship.

## How to read this manual

The manual goes from the first game to the details:

1. **Introduction** (this section) and **Getting started**: install, then build a first 3D game page by page.
2. The sections after it explain one area each: scenes, input, user interface, 2D, 3D, physics, audio, effects, networking.
3. The **class reference** lists every node class and API module with all its properties.

If you want to make something right now, go to [Install and run](../getting-started/install.md) and then [Your first 3D game](../tutorials/first-3d-game/01-create-the-project.md).

**Next:** [What Katsa can do](features.md).
