# The Katsa manual

The manual of Katsa, in the style of the Godot docs: tutorials first, then one section per area, then
a class reference. Every page is available in English and Russian.

## How it is organized

1. **Introduction**: what Katsa is, what it can do and what it cannot do yet ([limitations](introduction/limitations.md)).
2. **Getting started**: install, the project layout, then two tutorials:
   [Your first 3D game](tutorials/first-3d-game/01-create-the-project.md) (nine pages) and
   [Your first 2D game](tutorials/first-2d-game/01-the-2d-world.md) (six pages). At the end of a tutorial you
   have a game that you built and ran.
3. **Core concepts**: scenes, nodes, worlds, signals, services, saving, from
   [Scenes](core-concepts/01-scenes.md) to [Errors and debugging](core-concepts/14-errors-and-debugging.md).
4. **One section per area**: [Input](input/01-actions.md), [User interface](user-interface/01-layout.md),
   [2D](2d/01-camera-2d.md), [3D](3d/01-camera-3d.md), [Physics](physics/01-bodies-and-colliders.md),
   [Audio](audio/01-sounds.md), [Effects](effects/01-particles.md) and
   [Networking](networking/01-server-and-client.md). Each page is one idea with an example you can paste.
5. **Plugins and tools** ([Plugins](plugins-and-tools/01-plugins.md)), **Platforms and export**
   ([Running and packaging](platforms/01-running-and-packaging.md)) and **Engine internals**
   ([Architecture](internals/01-architecture.md)).
6. **Class reference**: one page per node class ([Frame](classes/nodes/Frame.md),
   [Body3D](classes/nodes/Body3D.md)) and per API module ([katsa.timer](classes/api/katsa.timer.md)).

## About the examples

A code block that starts with `-- example` is run by the tests. A block that starts with `-- fragment` is
only compiled: it needs models, audio, a plugin, a network or real hardware. Everything that only real
hardware can confirm (the GPU, audio, Windows, Android) is marked on the page.

The class reference pages are generated from the engine and their descriptions are written by hand. The
rules for writing a page are in [docs/inventory/styleGuide.md](https://github.com/falterize/katsa-engine/blob/main/docs/inventory/styleGuide.md).
