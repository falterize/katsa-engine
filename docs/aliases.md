# Compatibility aliases to remove

The project rule is **no compatibility aliases** (see `docs/AGENTS.md`). This file lists every
alias, shim and legacy fallback found in `source/` at v109, so they can be removed in one pass.
It is a to-do list, not a feature description: none of these names belong in the guides, and the
reference pages (`docs/reference/`) describe only the canonical names.

How to read an entry: **where** it lives, **what** it accepts, **canonical** replacement, and a
removal note (what else must change). Line numbers are from the v109 tree and will drift.
Removing an entry may require updating scenes in `katsa-engine-examples` and the fixtures under
`validation/tests/fixtures/`; run `grep -rn` for the old name first.

## Removed in v109.1

Class-name aliases (`Node.aliases`, `PrismaticConstraint3D`), property-name aliases
(`propertyAliases` and the PascalCase fallbacks in `screenUI.lua`, `world3D.lua`,
`import/models.lua`), the duplicate 2D contact events (`triggerEntered`, `triggerExited`,
`collisionEntered`, `collisionExited`; 3D triggers now emit `triggerEnter` / `triggerExit` too), the
shim modules (`particles/{shapes,shadows,visibility,lighting,basis,renderer}`,
`nodes/physics/3d/constraints`, `nodes/lighting/environmentLighting`,
`physics/3d/constraintInputs`, `runtime/settings`), the boolean `unlit` and the particle `quality`
inputs. Scenes, tests and the archive fixture `animationPhysicsLab.zip` use the canonical names.

Kept on purpose: `physics/3d/valueTypes.lua` (the public value-type API used by scenes and both
backends) and the value-type field names of `math/vector2.lua` (`X/Y`, `Scale/Offset`).

## Still to remove

### Legacy input fallbacks (properties accepted at creation)

| Where | Accepts | Canonical |
| --- | --- | --- |
| `components/rendering/tint.lua:31` | a fourth colour channel assigned after creation | `transparency` |
| `nodes/render/decal3D.lua:20,53` and `components/media/image.lua:147` | missing `imageMode` with `mode = 'Tiles'` (`_legacyTileFit`); `surfaceSize` | `imageMode`, `size` (four components) |
| `ui/nodes/uiNode.lua:11` | `x`, `y`, `width`, `height` | `position`, `size` (UDim2) |
| `ui/style.lua:1,17` | legacy RGBA fourth channel | `transparency` |
| `ui/layout/scrollCanvas.lua:25` | `length` kept live next to `canvasSize` | `canvasSize` |
| `ui/spatial/billboard.lua:27-31` | "v49 loader" `position`/`spatialPosition`/`screenPosition`/`screenOffset` mix | explicit screen and spatial fields |
| `ui/spatial/billboard.lua:58` | `adornee` given as a name string ("Unknown legacy Adornee name") | node reference |
| `cameras/camera.lua:25,77,131` | `focalLength` and `focal` (same lens as `fov`; latest edit wins) | `fov` |
| `animation/skeleton/rig.lua:94-103` | `model:play(index)` with `legacyTrack` | `Animator` / `AnimationTrack` |
| `import/glb.lua:49,60` | marker field `frame` | `keyframe` |
| `engine/animation/rampLayout.lua:103-119` | default cache key `'legacy'` | explicit key |

### Compatibility layers that need a decision

These are not plain renames; removal changes structure. Decide before touching them.

- `engine/physics/init.lua` is not only a shim: `source/runtime/startup.lua`, `engine/init.lua`,
  `world/world.lua` and tests require it as the 3D entry point (with `setDefaultBackend`). Rename
  the call sites to `physics/3d` first.
- `cameras/camera.lua` `focalLength`/`focal` is the camera's pixel focal length used by projection,
  culling, occlusion and shaders, not just an input alias; replacing it by `fov` is a refactor.
- `x/y/width/height` in `UINode.initialize` and the fourth RGBA channel (`ui/style.lua`,
  `components/rendering/tint.lua`) are used by many tests (`labelButton({ width = 32, ... })`,
  `color = { 1, 0, 0, 1 }`); migrate those call sites in one pass before removing.

- `engine/physics/3d/backends/oimo/compatibility.lua` is used by both the Oimo and the Jolt
  adapters (`backends/jolt/{driver,colliders,contacts,filters}.lua`). It keeps "the historical
  raw/math API ... compatible with v101". Rename it to what it really is (shared geometry helpers)
  or move the helpers into `physics/3d/internal`.
- `engine/physics/3d/init.lua:28`: `Physics.backend` is documented as a "historical public alias"
  of the Oimo value types (`Physics.valueTypes`). Remove `backend`, keep `valueTypes`.
- `engine/physics/3d/internal/lifecycle.lua:102` and `backends/jolt/driver.lua:70`:
  `driver` is a "legacy native diagnostics alias".
- `engine/physics/3d/legacyImports.lua`, used by `scenes/package.lua:172`: maps old module names in
  scene packages. Drop it together with the old scenes that need it.
- `engine/nodes/lighting/environment.lua:40`: `Environment.gizmos` is a "shared-table compatibility
  alias" of `Environment.debug.gizmos`.
- `engine/world/world.lua:81`: `World3D.folders.<AnyName>` resolves to the world root so that old
  `folders.Geometry` / `folders.Lights` code still works.
- `engine/persistence/files.lua:13,25,75,111,163`: `legacyRoot = 'files/<namespace>'` is read next
  to the current root. Needs a one-time save-data migration if removed.
- `engine/scenes/cameraAlias.lua` (installed by `runtime/game.lua:12` and `scenes/host.lua:14`):
  read-only `scene.camera` property. Not a compatibility layer, but its name says "alias";
  consider renaming it to `sceneCamera.lua`.
- `engine/ui/init.lua:156`: world-space UI keeps a flattened hierarchy "for compatibility".
- Editor fallbacks for builds without the ImGui library: `devtools/navigation.lua` ("Legacy
  navigation"), `engine/debug/menu.lua`, `engine/debug/consolePanel.lua`, the legacy Workspace
  panel and property popups (`editor/inspectors/*`, `editor/tree/workspaceRows.lua`). They are the
  duplicate editor UI described in the audit; remove them only if ImGui becomes mandatory.

## After removal

1. Delete the entry and every use (`grep -rn '<name>' source validation docs`).
2. Run `--test`, `--test-v106.8` and the current focused suite.
3. Rebuild the archive fixtures under `validation/tests/fixtures/` that use an old name
   (`tools/build/packageScene.py`).
4. Add a line to `docs/changelog.md`.
