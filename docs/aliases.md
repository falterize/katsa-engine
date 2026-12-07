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

## Still present

### Properties and inputs accepted next to the canonical one

| Where | Accepts | Canonical |
| --- | --- | --- |
| `cameras/camera.lua` (25, 77, 131), `Camera3D:syncLens()` | `focalLength` and `focal`: the same lens as `fov`; the latest edit wins | `fov` (`focal` is also the pixel focal length used by projection, culling and shaders) |
| `ui/layout/scrollCanvas.lua` (25), `ui/nodes/scrollFrame.lua` (50-60) | `length`, `automaticLength` kept live next to `canvasSize`, `automaticCanvasSize` | `canvasSize`, `automaticCanvasSize` |
| `ui/spatial/billboard.lua` (27-31) | "v49 loader" mix: a four-component `position` becomes `screenPosition`; `position`/`spatialPosition` fallbacks | explicit `screenPosition` and `spatialPosition` |
| `ui/spatial/billboard.lua` (58) | `adornee` given as a node name string | node reference |
| `ui/nodes/shader2D.lua` (24) | `order` read as `zIndex` | `zIndex` |
| `nodes/render/decal3D.lua` (11-25, 53), `components/media/image.lua` (147) | `mode` kept in sync with `imageMode`; `mode = 'Tiles'` without `imageMode` (`_legacyTileFit`); `surfaceSize` | `imageMode`, `size` (four components) |
| `nodes/animation/ramp.lua` (72, 108-111, 143) | Ramp-level `interpolation` as the import default for timelines without a mode | `ramp.points.interpolation`, `ramp.bindings.<goal>.interpolation` |
| `import/glb.lua` (49-60) | marker field `frame` | `keyframe` |
| `ui/init.lua` (306) | `ui:font(size)` with the native Font/DPI semantics | `ui:rasterFont(size)` |
| `editor/hints/common.lua` (53), `cameras/camera.lua` (34) | `layers` bit masks on cameras and shadows next to `layerGroup` | `layerGroup` |
| `katsa/dialog/filters.lua` (3) | the older `{ 'Name', 'png;jpg' }` filter pairs | `'*.png, *.jpg ; Images'` strings |
| `katsa/core/data/encoding.lua` (48) | `container` argument of `encode` (`'string'` or `'data'`, only a string is produced) | drop the argument |
| `engine/physics/3d` and docs `backends.md` | third-argument sample-type strings of the physics constructor | the options table |
| `particles` settings | legacy direct particle-system properties shared with `environment.particles` | `world.environment.particles` |

### Compatibility layers and aliases in code

| Where | What | Canonical / note |
| --- | --- | --- |
| `animation/skeleton/rig.lua` (94-103) | `model:play(index)` through `legacyTrack`; legacy scene calls only refresh matrices | `Animator` / `AnimationTrack` |
| `animation/rampLayout.lua` (103-119) | default cache key `'legacy'` | pass an explicit key |
| `physics/3d/init.lua` (28) | `Physics.backend`, a "historical public alias" of the value types | `Physics.valueTypes` |
| `physics/3d/internal/lifecycle.lua` (102), `backends/jolt/driver.lua` (70) | `physics.driver` "legacy native diagnostics alias" | `physics.adapter` |
| `physics/3d/backends/oimo/compatibility.lua` | shared Lua geometry/event helpers used by Oimo and Jolt (`jolt/{driver,colliders,contacts,filters}.lua`) | rename to what it is, or move to `physics/3d/internal` |
| `physics/3d/legacyImports.lua`, used by `scenes/package.lua` (172) | maps old module names (`source.engine.physics.<x>`, `nodes.physics.<x>`) inside archived scene packages | delete with the old packages that need it |
| `nodes/lighting/environment.lua` (40), `graphics/lighting/defaults.lua` (47) | `Environment.gizmos` shares `Environment.debug.gizmos` | `Environment.debug.gizmos` |
| `world/world.lua` (81) | `World3D.folders.<AnyName>` resolves to the world root (`folders.Geometry`, `folders.Lights` ...) | add nodes to the world / a Node3D |
| `scenes/cameraAlias.lua`, installed by `runtime/game.lua` (12) and `scenes/host.lua` (14) | read-only `scene.camera` | not a compatibility layer, but the name says "alias"; rename to `sceneCamera.lua` |
| `ui/init.lua` (149) | world-space UI keeps a flattened visual hierarchy | design decision |
| `persistence/data.lua` (110, 139) | `Data:settings(...)` wrapper, "compatibility entry points" `save/load/remove`, `readFile/writeFile/removeFile`, `fileExists`; old extensionless slots `progress.a.json` / `progress.b.json`; `directory()` | explicit filenames with `read/write/exists/delete`; `scopeDirectory()` |
| `import/packedModel.lua` (106-120) | `.kmesh` sidecars written before `sourceFingerprint` fall back to the SHA-256 `sourceHash` | rebuild the sidecar |
| `runtime/startup.lua` | collection-only adapters (demo scene factory, migration hook, test registry) | by design, not copied into a new game |

### Duplicate editor UI for builds without ImGui

`devtools/navigation.lua` ("Legacy navigation"), `devtools/overlay.lua` (legacy Stats panel and
Tools button), `devtools/editor.lua` (legacy Workspace panel and property popups),
`engine/debug/menu.lua`, `engine/debug/consolePanel.lua`, `editor/inspectors/*`,
`editor/tree/workspaceRows.lua`, `editor/inspectors/nodeChoices.lua`. They are the duplicate editor
UI of the audit; remove them only if ImGui becomes mandatory.

## After removal

1. Delete the entry and every use (`grep -rn '<name>' source validation docs`).
2. Run `--test`, `--test-v106.8` and the current focused suite.
3. Rebuild the archive fixtures under `validation/tests/fixtures/` that use an old name.
4. Add a line to `docs/changelog.md`.
