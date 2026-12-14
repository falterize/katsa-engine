# Katsa book

Read it from the first page to the last: every page ends with links to the previous and the next one. Chapters build on each other; the last ones are reference.

Start here: [Projects and scenes](projects.md)


## 1. First steps

Install the engine, run a project or a scene, and understand how a game is organised.

1. [Projects and scenes](projects.md)
2. [conf.lua](conf.md)
3. [Quick start](../guides/development/quickStart.md)
4. [Running and building Katsa](../guides/katsa/building.md)
5. [Create an independent game](../guides/development/newGame.md)
6. [Project conventions](../guides/architecture/conventions.md)
7. [Code conventions](../guides/development/codeStyle.md)
8. [Project architecture](../architecture.md)

## 2. Scenes and nodes

How a scene is laid out, how nodes live and how you write your own.

1. [Scene authoring](../guides/development/scenes.md)
2. [The scene manager and the host](../guides/development/framework.md)
3. [The frame loop and frame times](../guides/development/frameLoop.md)
4. [Window focus](../guides/development/focus.md)
5. [Nodes, hierarchy and lifecycle](../guides/development/nodeLifecycle.md)
6. [Worlds and cameras](../guides/development/worlds.md)
7. [Node classes and naming](../guides/development/classSystem.md)
8. [Spatial transforms](../guides/development/spatialTransforms.md)
9. [Scenes as prefabs](../guides/development/prefabs.md)
10. [Actors and worker threads](../guides/development/actors.md)
11. [Node authoring and API reference](../guides/development/nodeAuthoring.md)
12. [Scene data: folders and files](../guides/development/persistence.md)
13. [Save data](../guides/development/saveData.md)
14. [Localization](../guides/development/localization.md)

## 3. User interface

Layout, text, images, scrolling, styling and world-space UI.

1. [Responsive UI](../guides/ui/uiLayout.md)
2. [Shared image component and viewport resolution](../guides/ui/images.md)
3. [Text rendering](../guides/ui/textRendering.md)
4. [UI nodes at a glance](../guides/ui/widgets.md)
5. [TextBox](../guides/ui/textBox.md)
6. [ScrollFrame](../guides/ui/scrolling.md)
7. [TileMap](../guides/ui/tileMap.md)
8. [VideoFrame](../guides/ui/video.md)
9. [Independent worlds and ViewportFrame](../guides/ui/viewportFrame.md)
10. [UI modifiers](../guides/ui/uiModifiers.md)
11. [UIStyler plugin](../guides/ui/uiStyler.md)

## 4. Rendering

Cameras, lights, shadows, shaders, surfaces and render quality.

1. [Render quality](../guides/rendering/renderQuality.md)
2. [Camera3D projection](../guides/rendering/camera3D.md)
3. [Lighting, shadows and the environment](../guides/rendering/lighting.md)
4. [Sky, fog and tone mapping](../guides/rendering/environment.md)
5. [Shaders](../guides/rendering/shaders.md)
6. [SurfaceUI and Decal](../guides/rendering/surfaces.md)
7. [Post-processing](../guides/rendering/postProcessing.md)
8. [Beam3D and Trail3D](../guides/rendering/ribbons.md)
9. [Level of detail: LODGroup](../guides/rendering/lod.md)
10. [Instancing](../guides/rendering/instancing.md)

## 5. Models and animation

Import models, play animations, blend them and solve inverse kinematics.

1. [Importing models](../guides/import/models.md)
2. [Hierarchical models and skeleton animation](../guides/import/hierarchy.md)
3. [Blend shapes (Blender Shape Keys)](../guides/import/blendShapes.md)
4. [Mesh skin limits](../guides/rendering/skinLimits.md)
5. [Playing and enabled](../guides/animation/playback.md)
6. [AnimationTree and retargeting](../guides/animation/animationTree.md)
7. [Ramp and Tween](../guides/animation/rampTween.md)
8. [Smoothing per-tick state](../guides/animation/stepValue.md)
9. [Inverse kinematics (`ik` plugin)](../guides/animation/ik.md)
10. [Ragdoll](../guides/animation/ragdoll.md)

## 6. Physics

2D and 3D physics, colliders, constraints and backends.

1. [2D physics and Camera2D](../guides/physics/physics2D.md)
2. [3D physics backends](../guides/physics/backends.md)
3. [Collider3D and attachment constraints](../guides/physics/collidersConstraints.md)
4. [Parallel physics](../guides/physics/parallel.md)
5. [Hierarchy, UI and physics](../guides/physics/nodesPhysics.md)
6. [Editable and image-derived collision geometry](../guides/physics/pointColliders.md)
7. [Collision levels](../guides/physics/collisionLevels.md)
8. [Reaching the physics of a node](../guides/physics/nodeAccess.md)

## 7. Particles and audio

Particle systems and sound.

1. [3D particles: ParticleEmitter3D](../guides/particles/api.md)
2. [2D particles and shared settings](../guides/physics/particles2D.md)
3. [Particle lighting, shadows and collisions](../guides/particles/collisionsLighting.md)
4. [Particle visibility and budgets](../guides/particles/visibility.md)
5. [Sound nodes](../guides/audio/audioNodes.md)
6. [SoundManager and AudioListener](../guides/audio/audioModules.md)
7. [Microphones and webcams (`mediaDevices` plugin)](../guides/audio/mediaDevices.md)

## 8. Input

Actions, input maps and gamepads.

1. [InputMap: named actions](../guides/input/inputMap.md)
2. [Example runtime: touch controls and scene actions](../guides/input/actions.md)
3. [Gamepads, vibration and gyro](../guides/input/gamepad.md)
4. [Button2D and Button3D](../guides/input/buttons.md)

## 9. Multiplayer

The network layer, replication and a complete sample.

1. [katsa.net: transport](../guides/katsa/net.md)
2. [Multiplayer (engine networking)](../guides/development/multiplayer.md)
3. [Node replication](../guides/development/replication.md)
4. [Replication lab](../guides/development/replicationLab.md)
5. [multiplayerCars: the networked sample scene](../guides/development/multiplayerCars.md)

## 10. Tools and workflow

Editors, plugins, debugging, profiling and tests.

1. [Workspace editor](../guides/editor/workspace.md)
2. [Level editor scene (`levelEditor`)](../guides/development/levelEditor.md)
3. [Plugins](../guides/development/plugins.md)
4. [ImGui plugin](../guides/development/imgui.md)
5. [Console, logs and crash reports](../guides/development/console.md)
6. [Debug settings and error reports](../guides/development/debugging.md)
7. [Hot reload](../guides/development/hotReload.md)
8. [Statistics and history](../guides/development/statistics.md)
9. [Runtime performance](../guides/development/performance.md)
10. [Device benchmark](../guides/development/deviceBench.md)
11. [Profiling and budgets](../guides/performance/profiling.md)
12. [Testing](../guides/development/testing.md)
13. [Repeatable validation](../guides/development/validation.md)

## 11. Node reference

Every node class with its properties, defaults and methods, by area.

1. [Node reference](../reference/nodes/README.md)
2. [Core nodes](../reference/nodes/core.md)
3. [Spatial nodes and cameras](../reference/nodes/spatial.md)
4. [Rendering nodes](../reference/nodes/rendering.md)
5. [Lighting and environment](../reference/nodes/lighting.md)
6. [Particles and ribbons](../reference/nodes/effects.md)
7. [Animation](../reference/nodes/animation.md)
8. [Audio](../reference/nodes/audio.md)
9. [Interaction](../reference/nodes/interaction.md)
10. [2D physics](../reference/nodes/physics2d.md)
11. [3D physics](../reference/nodes/physics3d.md)
12. [UI nodes](../reference/nodes/ui.md)
13. [Plugin nodes](../reference/nodes/plugins.md)
14. [Node signals](../reference/nodes/signals.md)

## 12. API reference

Every function of the katsa.* runtime API, by module.

1. [katsa API reference](../reference/api/README.md)
2. [katsa.app](../reference/api/app.md)
3. [katsa.audio](../reference/api/audio.md)
4. [katsa.data](../reference/api/data.md)
5. [katsa.dialog](../reference/api/dialog.md)
6. [katsa.event](../reference/api/event.md)
7. [katsa.filesystem](../reference/api/filesystem.md)
8. [katsa.gamepad](../reference/api/gamepad.md)
9. [katsa.graphics](../reference/api/graphics.md)
10. [katsa.image](../reference/api/image.md)
11. [katsa (root)](../reference/api/katsa.md)
12. [katsa.keyboard](../reference/api/keyboard.md)
13. [katsa.log](../reference/api/log.md)
14. [katsa.math](../reference/api/math.md)
15. [katsa.mouse](../reference/api/mouse.md)
16. [katsa.net](../reference/api/net.md)
17. [katsa.net.lan](../reference/api/net.lan.md)
18. [katsa.notification](../reference/api/notification.md)
19. [katsa.physics](../reference/api/physics.md)
20. [katsa.process](../reference/api/process.md)
21. [katsa.sound](../reference/api/sound.md)
22. [katsa.system](../reference/api/system.md)
23. [katsa.thread](../reference/api/thread.md)
24. [katsa.timer](../reference/api/timer.md)
25. [katsa.window](../reference/api/window.md)

## 13. Notes and limits

Saved data, platform layer, conventions, limits and licenses.

1. [katsa runtime layer](../guides/katsa/platform.md)
2. [Windows: transparency and extra OS windows](../guides/katsa/windows.md)
3. [Public libraries](../guides/development/libraries.md)
4. [Services](../guides/development/services.md)
5. [Current limitations](../guides/development/limitations.md)
6. [Dependencies and licenses](../guides/development/licenses.md)
7. [Stare Shooter scene](../guides/development/stareShooter.md)
