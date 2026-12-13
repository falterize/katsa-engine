# Project conventions

These rules keep a Katsa project readable. The engine, the examples and the documentation follow them;
follow them in your game too. Formatting and module layout of Lua code are in
[Code conventions](../development/codeStyle.md).

## Names

| Kind | Style | Examples |
| --- | --- | --- |
| Properties, functions, modules, variables | lowerCamelCase | `castShadow`, `getWorldMatrix`, `frameLoop.lua` |
| Node classes | PascalCase | `Body3D`, `ScrollFrame` |
| Enum-like values | PascalCase **strings** | `'Dynamic'`, `'Sphere'`, `'Perspective'` |
| Image, shader and model files | lowerCamelCase | `stoneFloor.png` |

Constants that belong to katsa or OpenGL keep the external API's exact spelling (`nearest`, `linear`,
`static`/`stream` audio types, the `triangles` mesh mode). Registered resource names, custom group names
and similar identifiers are case-sensitive names, not enum values.

There are no aliases. When something is renamed the old name disappears everywhere, so a name you find in
the documentation is the only name there is.

## One way to do a thing

Build scenes from **nodes**: `world:create('Mesh3D', ...)`, `Body3D`, `Collider3D`, lights and cameras.
Do not reach into parallel service APIs to create what a node already is. UI is created with
`ui:create(className, properties, parent)`. A prefab has the same shape as a scene:
`Scene.create(scene, context)`.

Put each concern where it belongs: texture sampling and map settings in `SurfaceAppearance3D`, spatial
transforms in `Node3D`/`Mesh3D`, shader behaviour in `Shader3D`. Helpers create real, inspectable child
nodes; game behaviour stays in the game, not in the engine.

## Input

Scenes read **InputMap actions** declared in their `conf.lua`, not raw devices such as `katsa.keyboard.isDown`.
Actions have a `priority` and can `consume` their input, so UI, tools and gameplay do not fight over a key
([InputMap](../input/inputMap.md)).

## Units and coordinates

World space is Y up in 2D and 3D, with +Z forward in 3D; angles in properties are degrees. Screen UI layout is
Y down; the conversion happens at the boundary (Camera2D, spatial UI, pointer input). UI sizes follow the
UDim2 model: `Offset` is real pixels, `Scale` a fraction of the parent, `anchorPoint` runs 0 to 1
([UI layout](../ui/uiLayout.md)). Details of transforms are in [Spatial transforms](../development/spatialTransforms.md).

## Folders

- `assets/textures`: `surfaces`, `sky`, `ui`, `characters`, `particles`, `materials`, `engine`;
  `assets/audio`: `music`, `ambient`, `effects`; `assets/models`: `characters`, `examples`, `sources`;
  `assets/shaders`: `engine`, `examples`, `particles`. Keep a model's sidecar files (materials, textures)
  next to the model.
- A scene folder has `conf.lua`, a lifecycle-only `main.lua`, `assets`, `nodes`, `systems` and `scripts`
  ([Scene authoring](../development/scenes.md)). Composition lives in `scripts/content.lua`.
- Game features live in the game's folders, reusable services in `source/engine`, third-party code in
  `vendor`. The engine core never requires a plugin.

## Errors

Report what went wrong with the node or object, its parent and world, the file and line. A wrong hierarchy
or a wrong path (for example `require('scene/x')` with a slash, or a `Body3D` under a `Mesh3D`) should warn
and say what to do instead. A missing image or model renders a visible diagnostic placeholder instead of
stopping the game.

<!-- book:nav -->
---
**Katsa book** · chapter 1, First steps · page 6 of 8

[← Create an independent game](../development/newGame.md) · [Contents](../../book/README.md) · [Code conventions →](../development/codeStyle.md)
<!-- /book:nav -->
