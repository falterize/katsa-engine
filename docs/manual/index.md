# The Katsa manual

The new manual of Katsa, written from scratch. It is built in stages and sits next to the guides
until it is complete; then it replaces them.

## How it is organized

1. **Introduction**: what Katsa is and what it can do.
2. **Getting started**: install, the project layout, then two tutorials: *Your first 3D game* and
   *Your first 2D game*. At the end of a tutorial you have a game that you built and ran.
3. **Core concepts**: scenes, nodes, worlds, signals, services, saving.
4. **Input, User interface, 2D, 3D, Physics, Audio, Effects, Networking**: one section per area,
   each page one idea with an example you can paste.
5. **Plugins and tools, Platforms and export, Engine internals**.
6. **Class reference**: one page per node class and per API module, like the Godot class
   reference.

## What exists now

Stages 1 to 7 are written: the **Introduction**, **Getting started**, the tutorials
[Your first 3D game](tutorials/first-3d-game/01-create-the-project.md) (nine pages) and
[Your first 2D game](tutorials/first-2d-game/01-the-2d-world.md) (six pages; the tests start every step), and
the fourteen **Core concepts** pages, from [Scenes](core-concepts/01-scenes.md) to
[Errors and debugging](core-concepts/14-errors-and-debugging.md). The sections **Input** (4 pages), **User interface** (12) and **2D** (6) follow
([Actions](input/01-actions.md), [Layout](user-interface/01-layout.md), [Camera2D](2d/01-camera-2d.md)). The sections **3D** (15 pages, from [Camera3D](3d/01-camera-3d.md)), **Physics** (6, from [Bodies and colliders](physics/01-bodies-and-colliders.md)), **Audio** (3) and **Effects** (3) follow. Then **Networking** (4, from [Server and client](networking/01-server-and-client.md)), **Plugins and tools** (7, from [Plugins](plugins-and-tools/01-plugins.md)), **Platforms and export** (4, from [Running and packaging](platforms/01-running-and-packaging.md)) and **Engine internals** (3, from [Architecture](internals/01-architecture.md)). The **class reference** has one page per node class ([Frame](classes/nodes/Frame.md), [Body3D](classes/nodes/Body3D.md)) and per API module ([katsa.timer](classes/api/katsa.timer.md)).

The class reference pages are generated from the engine and their descriptions are written by hand.
Nine pages are finished: [Mesh3D](classes/nodes/Mesh3D.md), [Body3D](classes/nodes/Body3D.md),
[Camera3D](classes/nodes/Camera3D.md), [Body2D](classes/nodes/Body2D.md), [Collider2D](classes/nodes/Collider2D.md),
[Camera2D](classes/nodes/Camera2D.md), [ParticleEmitter2D](classes/nodes/ParticleEmitter2D.md),
[Label](classes/nodes/Label.md) and [Frame](classes/nodes/Frame.md). The plan and the
stages are in [docs/inventory/docsPlan.md](https://github.com/falterize/katsa-engine/blob/main/docs/inventory/docsPlan.md).

Until the new manual is finished, use the **Getting started** and **Engine guides** tabs.
