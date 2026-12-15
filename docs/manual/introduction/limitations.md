# Current limitations

What Katsa does not do yet, so you are not surprised.

**You will learn**

- the limits of the tools,
- the limits of rendering and physics,
- what is not tested on hardware.

## Tools and data

- The Workspace is a runtime inspector. The engine has no scene serialiser and no Undo and Redo service; the `levelEditor` example implements its own ([Level editor](../plugins-and-tools/07-level-editor.md)). Scenes are authored in Lua.
- The save API stores plain JSON progress and preferences, not live scenes or undo history. Your game validates its own data ([Saving data](../core-concepts/11-saving-data.md)).
- The standalone host supplies engine resources and UI routing without example navigation: menus, input bindings and gameplay systems are yours.

## Rendering and UI

- Quality, shadows, resolution and large dynamic scenes can produce long frames. Turning VSync off does not guarantee a stable 60 FPS or override operating-system and driver limits ([Performance](../platforms/04-performance.md)).
- World-space UI projects rectangular local bounds, not curved or skinned surfaces.
- FBX needs external conversion to glTF; unsupported model extensions or material features may need baking or conversion ([Models](../3d/03-models.md)).

## Physics

- Body colliders need an explicit rebuild after relevant size or scale changes. Rigid bodies support positive uniform scale at creation.
- Jolt and Oimo trajectories and constraint softness differ. A cone is a 24-segment convex hull in Jolt, and several constraint families map to six-degrees-of-freedom joints. Raw solver APIs are not interchangeable.
- Particles use Lua integration and optional budgeted raycasts. They have no individual rigid bodies, no particle-to-particle collision and no two-way impulses.
- Jolt parallel execution exists on Windows x64 and Linux x64; Oimo is single-threaded; Android uses synchronous Jolt ([Parallel physics](../physics/07-parallel-physics.md)).

## Hardware status

Windows x64 native loading and worker execution are tested. The Linux worker bridge is cross-compiled but not tested on a Linux device. The included Linux x64 and Android ARM and ARM64 binaries are hash-verified, not device-tested. macOS and Windows ARM64 binaries are absent. Android may need APK-native packaging.
