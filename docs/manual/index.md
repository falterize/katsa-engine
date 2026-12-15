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

Stages 1 and 2 are written: the **Introduction**, **Getting started** and the tutorial
[Your first 3D game](tutorials/first-3d-game/01-create-the-project.md) (nine pages; each step is started by
the tests). The other sections follow in the stages listed in the plan.

The class reference pages are generated from the engine and their descriptions are written by hand.
Three pages are finished as a model of the format: [Mesh3D](classes/nodes/Mesh3D.md),
[Body3D](classes/nodes/Body3D.md) and [Camera3D](classes/nodes/Camera3D.md). The plan and the
stages are in [docs/inventory/docsPlan.md](https://github.com/falterize/katsa-engine/blob/main/docs/inventory/docsPlan.md).

Until the new manual is finished, use the **Getting started** and **Engine guides** tabs.
