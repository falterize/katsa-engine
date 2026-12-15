# Architecture

How the engine is layered and what a frame does.

**You will learn**

- the layers and who may require whom,
- the folders,
- the frame loop.

## Layers

```text
project (scenes, scripts, assets)
   |
engine   source/engine   nodes, ui, physics, animation, world, net, plugins
   |
katsa    source/katsa    window, graphics on OpenGL, audio, filesystem, net, input
   |
vendor / native          SDL2, OpenAL, ENet, Box2D, Jolt, stb, FFmpeg bindings
```

A layer requires only layers below it. **The core never requires a plugin.** Game features live in `source/game`, engine services in `source/engine`, third-party code in `vendor`.

| Folder | Content |
| --- | --- |
| `source/engine/` | node classes, UI, 2D and 3D physics, animation, editor, input, net, world |
| `source/katsa/` | the runtime: graphics, window, audio, filesystem, net, platform |
| `source/game/` | the scene catalog and the common collection runtime |
| `source/plugins/` | optional features ([Plugins](../plugins-and-tools/01-plugins.md)) |
| `assets/` | shared models, textures, shaders, audio, fonts |
| `validation/tests/` | every test, versioned suites in `versions/vNNN/` |
| `tools/`, `docs/`, `native/`, `vendor/` | scripts, documentation, own C and C++, pinned third-party code |

## The frame

A frame runs in this order: poll events, input actions, fixed physics steps (as many as the accumulated time allows, with an interpolation alpha for drawing), scene and node updates (`update`, then classes with `lateUpdate` in a second pass), animation, then render: shadows, the main pass, post-processing, screen UI. Each simulation advances exactly once per step; each world has its own `timeScale`.

The scene manager owns the current scene; the host owns the window, the tools and the collection runtime that example scenes run inside. A standalone game uses a minimal host.

## Why it is shaped like this

- Spatial 2D and 3D use Y up; screen layout uses Y down; the conversion sits at the camera and pointer boundary.
- A cache that claims state the driver does not have is the worst bug here, so GL state is cached in one place (`renderState`) and keyed by identities that are never reused.
- The same `Scene.create(scene, context)` shape is used for scenes and prefabs.

**Next:** [The native layer](02-native-layer.md).
