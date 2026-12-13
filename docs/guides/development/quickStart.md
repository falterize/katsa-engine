# Quick start

This page takes you from a fresh checkout to a running game in five steps. Each step links to the
page that explains it in full.

## 1. Get the engine running

Install the prerequisites and build the native library for your platform as described in
[Running and building Katsa](../katsa/building.md). From the engine folder, check that the runtime
starts:

```text
luajit tools/dev/katsa.lua .
```

The engine ships no scenes of its own, so this only shows a message that there is nothing to run.
That is expected: a scene or a project is what gives it something to run
([Projects and scenes](../../book/projects.md)).

## 2. Look at the examples

The example collection is a separate repository, `katsa-engine-examples`, and is an ordinary project:

```text
luajit tools/dev/katsa.lua ../katsa-engine-examples
```

Its menu lists the scenes; search or pick tags to filter. Every scene is a small lab for one area
(rendering, physics, animation, UI, audio, particles, multiplayer). Press **F2** to open the
[Workspace editor](../editor/workspace.md), which shows the running node tree and the properties of
the selected node; **F1** opens the console, **F3** the statistics and **F4** the debug panel.

## 3. Create your own game

```text
python tools/project/createProject.py ../MyGame --name my-game
luajit tools/dev/katsa.lua ../MyGame
```

The starter project is a capsule you walk and jump with on two platforms, with a sun, sky and
shadows, made only of nodes. See [Create an independent game](newGame.md) for what it contains.

## 4. Learn the three ideas everything rests on

| Idea | Where to read |
| --- | --- |
| A game is a **project** of **scenes**; a scene has a `conf.lua`, a lifecycle-only `main.lua` and scripts | [Scene authoring](scenes.md) |
| Everything on screen and in the simulation is a **node** in a tree, created with `world:create(className, properties, parent)` | [Nodes, hierarchy and lifecycle](nodeLifecycle.md) |
| One **fixed-step frame loop** updates input, scripts, physics, animation and rendering in a set order | [The frame loop](frameLoop.md) |

## 5. Ship it

`python tools/build/packageProject.py --output dist` writes a `.katsa` archive (a ZIP with your
project). Fuse it with a host executable using `--host` to get a single program. The runtime is not
embedded in the archive otherwise. Platform notes are in [Windows: transparency and extra OS windows](../katsa/windows.md)
and [The katsa runtime layer](../katsa/platform.md).

## Choosing a physics backend

Without a flag the engine uses Jolt when it is available and Oimo otherwise. Force one with
`--physics-jolt` or `--physics-oimo`; Stats shows the active backend. The Body3D, Collider3D and
Constraint3D nodes are the same on both ([3D physics backends](../physics/backends.md)).

## Where next

- Writing code: [Project conventions](../architecture/conventions.md) and
  [Code conventions](codeStyle.md).
- Every node and its properties: [Node reference](../../reference/nodes/README.md).
- Every `katsa.*` function: [API reference](../../reference/api/README.md).
- Checking your work: [Testing](testing.md).

<!-- book:nav -->
---
**Katsa book** · chapter 1, First steps · page 3 of 8

[← conf.lua](../../book/conf.md) · [Contents](../../book/README.md) · [Running and building Katsa →](../katsa/building.md)
<!-- /book:nav -->
