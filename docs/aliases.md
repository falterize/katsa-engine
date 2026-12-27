# Aliases and legacy fallbacks

The project rule is **no compatibility aliases** (see `docs/AGENTS.md`). This file is the complete
list of every alias, shim and legacy fallback that was found in `source/` at v109.1: first what has
been removed, then everything that is still there. It is a to-do list, not a feature description:
none of these names belong in the guides, and the reference pages (`docs/reference/`) describe only
the canonical names.

How to read an entry: **where** it lives, **what** it accepts, **canonical** replacement. Line
numbers are from the v109.1 tree and will drift. Removing an entry may require updating scenes in
`katsa-engine-examples` and the fixtures under `validation/tests/fixtures/`; run `grep -rn` for the
old name first (the archive fixtures are compressed, so grep cannot see inside them: list their
members with `python3 -m zipfile -l`).

## Removed

| Removed | Now |
| --- | --- |
| `Node.aliases`, `propertyAliases`, `PrismaticConstraint3D`, PascalCase property fallbacks | canonical class and property names; the loud error names the missing one |
| 2D contact event duplicates (`triggerEntered`, `triggerExited`, `collisionEntered`, `collisionExited`) | `triggerEnter`, `triggerExit`, `collisionEnter`, `collisionExit` for both dimensions |
| Shim modules (`particles/{shapes,shadows,visibility,lighting,basis,renderer}`, `nodes/physics/3d/constraints`, `nodes/lighting/environmentLighting`, `physics/3d/constraintInputs`, `runtime/settings`) | the real modules |
| boolean `unlit`, particle `quality` input | `lightInfluence`, `Environment` quality profile |
| `persistence/files.lua` `legacyRoot` (`files/<namespace>`) | one root, `saves/<namespace>`; nothing reads the old folder |
| `source/engine/physics/init.lua` | `require('source.engine.physics.3d')` (and `.2d`); `engine/init.lua` exports `physics3D` and `physics2D` |
| `x`, `y`, `width`, `height` on UI nodes | `position` and `size` (UDim2 `{ scaleX, offsetX, scaleY, offsetY }`). World2D keeps its real `width`/`height` |
| fourth (alpha) colour channel everywhere (`color`, `backgroundColor`, `imageColor`, `textColor`, `groupColor`, Mesh3D `color`, ramp `colorStops`, imported materials) | three RGB channels plus `transparency` / `backgroundTransparency` / `imageTransparency` / `textTransparency`. A fourth channel is an assert (`<name> has three channels (RGB); set transparency for the alpha`) |
| Frame `color` and `tint` | `backgroundColor`, `imageColor` (assert if used) |
| reads of `color[4]` in rendering, picking and shadow code | transparency is the only opacity source |
| OBJ/GLB material alpha stored in `color[4]`; `.kmesh` sidecar header with four-channel colours | importers return `color` (RGB) and `transparency`; the sidecar of the example project was rewritten |

Kept on purpose (they are representations, not aliases): `physics/3d/valueTypes.lua` (public
value-type API used by scenes and both backends) and the field names of `math/vector2.lua`
(`X/Y`, `Scale/Offset`) and `math/udim2.lua` (four-number arrays).

## Removed in the second pass (v109.1)

| Removed | Now |
| --- | --- |
| `Physics.backend`, `physics.driver` (Jolt and the lifecycle) | `Physics.valueTypes`, `physics.adapter` |
| `Environment.gizmos`, `lighting.gizmos` | `Environment.debug.gizmos` |
| `World3D.folders.<AnyName>` (and `folders.Geometry`, `folders.Lights` ...) | nodes go under the world root or any Node3D; `world._node` internally |
| `scenes/cameraAlias.lua`, `oimo/compatibility.lua` | `scenes/runtime/sceneCamera.lua`, `oimo/bodyData.lua` (names only, behaviour unchanged) |
| `physics/3d/legacyImports.lua` | scene packages use the real module names |
| `.kmesh` sidecars without `sourceFingerprint` (SHA-256 `sourceHash` fallback) | rebuild the sidecar; the writer no longer stores `sourceHash` |
| Shader2D `order` as `zIndex` | `zIndex` |
| GLB marker field `frame` | `keyframe` |
| `adornee` as a node name string; the "v49" BillboardUI mix (`position` with four numbers, `screenOffset`) | a node reference; `screenPosition` and `position` |
| Decal3D `mode`, `_legacyTileFit`, `surfaceSize` (also SurfaceUI `surfaceSize`) | `imageMode`, `size` (four components) |
| Dialog filter pairs `{ 'Name', 'png;jpg' }` | strings `'*.png, *.jpg ; Name'` |
| ScrollFrame `length`, `automaticLength`, `contentHeight` | `canvasSize` (`list.canvasSize[4] = y`), `automaticCanvasSize = 'Y'` |
| Camera3D `focalLength`, `Camera3D:syncLens`, `focalFromFov`, `fovFromFocal` | `fov` only; `camera.focal` is the derived pixel focal length |
| `model:play(index)` and `legacyTrack` | `model.animator:load(index)` and `track:play()` |
| `Game.new(manager, zone, sampleType, options)` sample type and `prepareSample` | `Application.new(manager, zone, options)` |
| Ramp stop RGBA colours | `colorStops` with an RGB `color` and `transparency` |
| `ui:font(size)` (logical-unit font) | `ui:rasterFont(size)` and its returned scale; the orientation overlay uses it |
| `katsa.data.encode/decode/decompress/pack` `container` argument | `katsa.data.encode('hex', data)` |
| Particle system `wind`, `maxParticles`, `collisionBudget`, `fixedDelta`, `maxSteps` accessors | `system.settings.<name>` (the shared `environment.particles` table) |
| `persistence/data.lua` `save/load/remove` | `write/read/delete` |
| `persistence/data.lua` `readFile/writeFile/fileExists/removeFile` | `read/write/delete` with `{ format = 'binary' }`, and `exists` |

## Removed in v109.4

| Removed | Now |
| --- | --- |
| `Affine.withoutScale` | `Affine.rotation` |
| Shader3D `order` as `zIndex` | `zIndex` |
| UICorner `radiusScale`, `cornerRadius` | `radius = { scale, offset }` |
| Collider3D `getPointsFromModel`, `setPointsFromModel` | `getPointsFromMesh`, `setPointsFromMesh` |
| `Localization.t` | `Localization.translate` |
| `Systems.discover(scene, ...)` (a function beside the method) | `scene.systems:discover(context, state, settings)` |
| 2D body `getLinearVelocity`, `setLinearVelocity(x, y)`, `getPosition` | `getVelocity(out)`, `setVelocity({ x, y })`, the node's `getWorldPose()` |
| 2D body number forms `teleport(x, y, angle)`, `applyForce(x, y, px, py)`, `applyImpulse(x, y, px, py)` | the 3D forms: `teleport({ x, y }, angle)`, `applyForce({ x, y })`, `applyForceAt(force, position)`, `applyImpulse`, `applyImpulseAt` |
| `World3D:raycast`, `World2D:raycast` (the world node passing the call on) | `world.physics:raycast(...)` |
| Ready-made assemblies: Body3D node `addCollider`, `physics/3d/character.lua` (Character controller), `scenes/runtime/stateSystem.lua`, `scenes/runtime/overlays.lua` (the overlay CanvasGroup), the scene manager's error label inside the scene | built in the project from nodes: `world:create('Collider3D', props, body)`; the starter project's `player.lua` and `systems/simulation.lua`; the examples' `game/runtime/overlays.lua`; scene errors in the console |

## Still present, kept on purpose

These are not aliases: removing them would remove a feature or a real data format. Say so if one
of them should go anyway.

| Where | What | Why it stays |
| --- | --- | --- |
| `math/vector2.lua`, `math/udim2.lua` | `X/Y`, `Scale/Offset` fields; UDim2 as a four-number array | value-type representation used everywhere |
| `physics/3d/valueTypes.lua` | public value-type API | used by scenes and both backends |
| `layers` bit masks on cameras, lights and nodes (`components/rendering/layering.lua`, `world/layerGroups.lua`) | compiled form of `layerGroup`; rendering and shadows test the bits | `layerGroup` is the authored setting, the mask is derived from it |
| `scrollX`, `scrollY` of ScrollFrame next to `canvasPosition` | the scroll offset | `scrollX/scrollY` are the scroll API (`ui:scrollBy`, inertia, scrollbars) |
| `Ramp.interpolation` | default curve mode for the goals of a Ramp that have no `points.interpolation` | evaluation default, hidden in the inspector |
| `persistence/data.lua` | `settings(...)` wrapper (dirty-tracking preferences object), `directory()` | a real feature with its own module, not a duplicate of `read/write` |
| `ui/init.lua` | world-space UI keeps a flattened visual hierarchy | design decision |
| `runtime/startup.lua` | the dev host / collection entry: test registry, `--physics-oimo`, `--physics-jolt`, `--hot-reload` | not an alias, startup flags of the collection |
| `scenes/runtime/sceneCamera.lua` | read-only `scene.camera` | the documented way to read the current camera |
| `animation/ramp/rampLayout.lua` | the key `'points'` for the primary stop set (was `'legacy'`) | an internal cache key |

### Duplicate editor UI for builds without ImGui

In the examples project, `game/runtime/navigation.lua` ("Legacy navigation"),
`game/runtime/editor.lua` (legacy Workspace panel and property popups),
`game/runtime/debugMenu.lua` and `debugPanel.lua` (the F4 menu); in the engine
`engine/debug/console/overlay.lua` (legacy Stats panel), `engine/debug/console/consolePanel.lua`, `editor/inspectors/*`,
`editor/tree/workspaceRows.lua`, `editor/inspectors/nodeChoices.lua`. They are the fallback when
the ImGui library is missing (committed binaries cover Linux x64, Windows x64 and Android; macOS has none). Remove them only if ImGui becomes
mandatory.

## After removal

1. Delete the entry and every use (`grep -rn '<name>' source validation docs`).
2. Run `--test`, `--test-v106.8` and the current focused suite.
3. Rebuild the archive fixtures under `validation/tests/fixtures/` that use an old name.
4. Add a line to `docs/changelog.md`.
