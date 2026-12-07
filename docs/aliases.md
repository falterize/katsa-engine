# Compatibility aliases to remove

The project rule is **no compatibility aliases** (see `docs/AGENTS.md`). This file lists every
alias, shim and legacy fallback found in `source/` at v109, so they can be removed in one pass.
It is a to-do list, not a feature description: none of these names belong in the guides, and the
reference pages (`docs/reference/`) describe only the canonical names.

How to read an entry: **where** it lives, **what** it accepts, **canonical** replacement, and a
removal note (what else must change). Line numbers are from the v109 tree and will drift.
Removing an entry may require updating scenes in `katsa-engine-examples` and the fixtures under
`validation/tests/fixtures/`; run `grep -rn` for the old name first.

## 1. Class-name aliases

`Node.aliases` in `source/engine/nodes/core/baseNode.lua:13`. It is applied in
`baseNode.lua` (`Node.define` / `Node.create`, lines 38 and 183), `classDefinition.lua:26,30`,
`specialNode.lua:17` and `world/world.lua:161` (`World3D:create`).

| Alias | Canonical class |
| --- | --- |
| `EnvironmentLighting` | `Environment` |
| `EnviromentLighting` (misspelt) | `Environment` |
| `UIGradient` | `Ramp` |
| `RigidBody` | `Body3D` |
| `Body` | `Body3D` |
| `Collider` | `Collider3D` |
| `Camera` | `Camera3D` |
| `Attachment` | `Attachment3D` |
| `Mesh` | `Mesh3D` |
| `World` | `World3D` |
| `PointLight` | `PointLight3D` |
| `SpotLight` | `SpotLight3D` |
| `DirectionalLight` | `DirectionalLight3D` |
| `Billboard` | `BillboardUI` |
| `Billboard3D` | `BillboardUI` |
| `SurfaceUI3D` | `SurfaceUI` |
| `Decal` | `Decal3D` |

Removal: delete the `aliases` table and every `Node.aliases[...]` lookup (the five places above).

Constraint aliases: `aliases = { 'PrismaticConstraint3D' }` in
`nodes/physics/3d/constraintTypes/slider.lua:7`, consumed by `constraintTypes/init.lua:2,36`.
`PrismaticConstraint3D` is the same node as the slider constraint.
Removal: delete the `aliases` field and the loop in `init.lua`.

## 2. Property-name aliases

`propertyAliases` in `source/engine/nodes/core/classPolicy.lua:1`, read through
`classDefinition.lua:6,66,127` (PascalCase and old names resolve to the camelCase property).

| Alias | Canonical |
| --- | --- |
| `fieldOfView`, `FieldOfView` | `fov` |
| `camera2D`, `Camera2D` | `currentCamera` |
| `MaxBoneInfluences`, `BonePaletteLimit` | `maxBoneInfluences`, `bonePaletteLimit` |
| `ZIndex`, `Order` | `zIndex`, `order` |
| `GeometrySource`, `CollisionLevel` | `geometrySource`, `collisionLevel` |
| `Attachment0`, `Attachment1` | `attachment0`, `attachment1` |
| `FadeIn`, `FadeOut`, `Speed` | `fadeIn`, `fadeOut`, `speed` |
| `CastShadow`, `ReceiveShadow`, `ShadowGroup` | `castShadow`, `receiveShadow`, `shadowGroup` |
| `ScrollingDirection`, `ScrollingEnabled` | `scrollingDirection`, `scrollingEnabled` |
| `CanvasPosition`, `CanvasSize`, `AutomaticCanvasSize`, `AbsoluteCanvasSize`, `AbsoluteWindowSize` | camelCase |
| `HorizontalScrollBarInset`, `VerticalScrollBarInset`, `VerticalScrollBarPosition`, `ScrollBarThickness`, `ScrollBarImageColor3`, `ScrollBarImageTransparency` | camelCase |
| `TopImage`, `MidImage`, `BottomImage` | `topImage`, `midImage`, `bottomImage` |
| `Transparency`, `BackgroundTransparency`, `ShaderTransparency` | camelCase |
| `ColorMap`, `NormalMap`, `RoughnessMap`, `MetalnessMap`, `EmissionMap`, `EmissionStrength` | camelCase |
| `Playing`, `Enabled`, `LayerGroup`, `Pixelate`, `PlaybackTime`, `ImageMode`, `ShaderPath` | camelCase |
| `Gravity`, `GravityDirection`, `TimeScale` | `gravity`, `gravityDirection`, `timeScale` |

Hand-written fallbacks that read the PascalCase name directly (remove together with the table):

- `nodes/ui/screenUI.lua:39-51` (`Transparency`, `LayerGroup`, `TimeScale`, `Gravity`, `GravityDirection`)
- `nodes/spatial/world3D.lua:35-44` (`TimeScale`, `Gravity`, `GravityDirection`)
- `import/models.lua:137-138` (`MaxBoneInfluences`, `BonePaletteLimit` import settings)

Value-type field aliases: `math/vector2.lua:4` accepts `X/Y/x/y` and also `Scale/Offset/scale/offset`
as component names (`fields` table passed to `Managed.create`). Check `math/vector3.lua`,
`math/color*.lua` and `math/udim2.lua` for the same pattern before removing.

## 3. Event-name aliases

`physics/2d/contacts.lua:79-87` emits every 2D contact event twice: `triggerEnter` and
`triggerEntered`, `triggerExit` and `triggerExited`, `collisionEnter` and `collisionEntered`,
`collisionExit` and `collisionExited`. Pick one spelling per event, emit only that, and update the
signal lists in the inspector hints and `docs/guides/physics/`.

## 4. Re-export shims (one-line compatibility modules)

Each file only `return`s another module. Replace the requires of the shim by the target and delete
the file.

| Shim | Target |
| --- | --- |
| `engine/particles/shapes.lua` | `engine/particles/3d/shapes` |
| `engine/particles/shadows.lua` | `engine/particles/3d/shadows` |
| `engine/particles/visibility.lua` | `engine/particles/3d/visibility` |
| `engine/particles/lighting.lua` | `engine/particles/3d/lighting` |
| `engine/particles/basis.lua` | `engine/particles/3d/basis` |
| `engine/particles/renderer.lua` | `engine/particles/3d/renderer` |
| `engine/nodes/physics/3d/constraints.lua` | `constraints3D` |
| `engine/nodes/lighting/environmentLighting.lua` | `environment` |
| `engine/physics/3d/constraintInputs.lua` | `constraints/inputs` |
| `engine/physics/3d/valueTypes.lua` | `backends/oimo/types` (value API, see 6) |
| `runtime/settings.lua` | `engine/graphics/lighting/defaults` |
| `engine/physics/init.lua` | selects `physics/3d` ("historical entry point") |

## 5. Legacy input fallbacks (properties accepted at creation)

| Where | Accepts | Canonical |
| --- | --- | --- |
| `components/illumination/lighting.lua:10-20` | boolean `unlit` | `lightInfluence` (0 or 1) |
| `components/rendering/tint.lua:31` | a fourth colour channel assigned after creation | `transparency` |
| `nodes/effects/particleEmitter3D.lua:66-72` | `quality = 'Low' / 'Medium' / 'High'` | `maxParticles`, `rate` |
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

## 6. Compatibility layers that need a decision

These are not plain renames; removal changes structure. Decide before touching them.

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

## 7. After removal

1. Delete the entry and every use (`grep -rn '<name>' source validation docs`).
2. Run `--test`, `--test-v106.8` and the current focused suite.
3. Rebuild the archive fixtures under `validation/tests/fixtures/` that use an old name
   (`tools/build/packageScene.py`).
4. Add a line to `docs/changelog.md`.
