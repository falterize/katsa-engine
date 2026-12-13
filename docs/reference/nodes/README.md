# Node reference

Every node class of the engine and its bundled plugins, grouped by area. Property tables list the inspector properties of the class (including inherited ones); defaults are the values of a node created with no arguments (— when the engine applies the default elsewhere). `world:create('Class', { property = value }, parent)` creates a node.

Types: `boolean`, `number`, `string`, `color`, `vector`, `table` and `node` (a reference to another node; empty until set). A `—` default means the property has no fixed value: it is unset until authored or computed from the node's state.

Property descriptions are the editor hints (`source/engine/editor/hints`) and method descriptions are the comments above the methods; `--test-docs.reference` rewrites them and `--test-v109.reference` checks that the pages match the runtime. When you add or change a node property, change its hint and run both.

## [Core nodes](core.md)

Tree, container, worker and window nodes, plus the two world roots.

`Actor`, `Folder`, `Node`, `Root`, `StorageFolder`, `Window`, `World2D`

## [Spatial nodes and cameras](spatial.md)

Node2D/Node3D groups, attachments and the cameras.

`Attachment2D`, `Attachment3D`, `Camera2D`, `Camera3D`, `Node2D`, `Node3D`, `RemoteTransform3D`, `World3D`

## [Rendering nodes](rendering.md)

Meshes, materials, decals, shaders and 3D-space UI surfaces.

`BillboardUI`, `Decal3D`, `Mesh3D`, `Shader3D`, `SurfaceAppearance3D`, `SurfaceUI`

## [Lighting and environment](lighting.md)

Lights and the per-world Environment.

`DirectionalLight3D`, `Environment`, `PointLight3D`, `SpotLight3D`

## [Particles and ribbons](effects.md)

Particle emitters and ribbons.

`Beam3D`, `ParticleEmitter2D`, `ParticleEmitter3D`, `Trail3D`

## [Animation](animation.md)

Animator, tracks, graphs and the Ramp tween node.

`AnimationGraphNode`, `AnimationTrack`, `AnimationTransition`, `AnimationTree`, `Animator`, `Bone3D`, `Ramp`

## [Audio](audio.md)

Sounds, groups, effects and the listener.

`AudioListener`, `Sound`, `SoundChorus`, `SoundDistortion`, `SoundEcho`, `SoundEffect`, `SoundFilter`, `SoundGroup`, `SoundPitch`, `SoundReverb`

## [Interaction](interaction.md)

Pointer buttons that make scene objects clickable.

`Button2D`, `Button3D`

## [2D physics](physics2d.md)

Bodies, colliders and the 2D constraint family (Box2D).

`BallSocketConstraint2D`, `Body2D`, `Collider2D`, `Constraint2D`, `DistanceConstraint2D`, `FrictionConstraint2D`, `GearConstraint2D`, `HingeConstraint2D`, `MotorConstraint2D`, `MouseConstraint2D`, `PrismaticConstraint2D`, `PulleyConstraint2D`, `RopeConstraint2D`, `SpringConstraint2D`, `WeldConstraint2D`, `WheelConstraint2D`

## [3D physics](physics3d.md)

Bodies, colliders and the 3D constraint family (Oimo/Jolt).

`BallSocketConstraint3D`, `Body3D`, `Collider3D`, `Constraint3D`, `CylindricalConstraint3D`, `GenericConstraint3D`, `HingeConstraint3D`, `RagdollConstraint3D`, `RopeConstraint3D`, `SliderConstraint3D`, `SpringConstraint3D`, `UniversalConstraint3D`, `WeldConstraint3D`

## [UI nodes](ui.md)

Screen UI nodes. They are created with `ui:create` or `world:create` and need `source.engine.ui` loaded.

`CanvasGroup`, `Frame`, `ImageRect`, `Label`, `ScrollFrame`, `Shader2D`, `Slider`, `TextBox`, `TileMap`, `UICorner`, `UINode`, `UIStroke`, `VideoFrame`, `ViewportFrame`

## [Plugin nodes](plugins.md)

Nodes added by plugins. Enable the plugin in the scene with `plugins = { name = true }` first.

`ImGuiLayer`, `InverseKinematics3D`, `LODGroup`, `NavAgent3D`, `NavArea3D`, `NavLink3D`, `NavMap3D`, `NavObstacle3D`, `Ragdoll3D`, `UIStyler`

## [Signals](signals.md)

Every signal the engine emits, by class, with its arguments.

<!-- book:nav -->
---
**Katsa book** · chapter 11, Node reference · page 1 of 14

[← Repeatable validation](../../guides/development/validation.md) · [Contents](../../book/README.md) · [Core nodes →](core.md)
<!-- /book:nav -->
