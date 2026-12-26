# TODO — open work on Katsa

The one list of what is still open. It is not part of `AGENTS.md`: that file holds rules and how things
work, this one holds what is left to do. Keep it current: add an item when something is found, delete
it when it is done (the details of finished work go to `docs/changelog.md` and the manual).

Rules that still apply to everything here: do not cut features, verify with a probe before shipping a
fix, say plainly what only real hardware can confirm, and the launcher UI is the last stage.

## Waiting for the owner's hardware

- **SSAO banding**: see the long item below ("SSAO banding still visible").
- **multiplayerCars** wheels, steering, dents and collision: see the backlog item below.
- **Android touch crash (v109)**: root cause was the SDL event watch running Lua on the UI thread; fixed. The JIT is on again on Android in this build: if impossible errors come back, restore the `jit.off()` guard in `Runtime.initialize`; never run Lua from SDL callbacks on other threads.
- **Android pointer tagging (v109)**: Android 11+ with targetSdk 34 tags heap pointers; LuaJIT GC64 breaks on them. The manifest opts out; confirm on the Poco that the impossible errors (`33`, compare number with string) are gone, then retry the JIT.
- **Android JIT (v109)**: on the Poco M6 Pro 4G (arm64) the log showed impossible Lua errors (`attempt to compare number with string` in `font.lua` `getWrap` on plain numbers, `bad argument #2` in the SDL poll loop). The JIT is on again (see the two items above; there is no `jit.off()` in `Runtime.initialize` and no `KATSA_JIT` switch any more); `core/loop/jitGuard.lua` turns it off for the run when the trace cache is flushed dozens of times a second. Confirm on the device that the errors are gone; if they come back, find the real cause (LuaJIT build flags/NDK, `v2.1` snapshot, a specific trace).
- **Android** (Poco M6 Pro 4G): the 720 px render height and UI scale 540 mitigation is not confirmed on the device. If it is still slow, ask for the Stats panel (`JIT ON/OFF`, per-stage ms).
- **Windows-only behaviour** that the sandbox cannot show: the `katsa_threads.dll` build and the host exporting `lua*` (Actor), DWM transparency and window z-order, the freeze when leaving windowsLab, `No answer from the server` on multiplayer.
- **Real-GPU look** of what the sandbox only verifies by pixels: prefab `World2D` inside copies and inside a `ViewportFrame`, the nickname billboards of the avatar prefab.

## Platforms (goal: every device that can run it)

Status as of v109. "CI" = built by GitHub Actions; "owner" = needs a person with the device.

| Platform | Status | What is missing |
| --- | --- | --- |
| Linux x86_64 | **Done**: built and all regression suites run in CI (Mesa software GL) | Real-GPU confirmation |
| Windows x86_64 | **Done**: cross-built in CI (llvm-mingw), the owner runs the `.exe` | The `katsa_threads.dll` and DWM items under "Waiting for the owner's hardware"; no automated run on Windows |
| macOS universal (x86_64 + arm64) | **Builds in CI**; unit tests there are non-blocking until a run is confirmed | Run on a real Mac, `.app` bundle and signing |
| Android arm64-v8a, x86_64 | **In progress**: APK built in CI (engine + examples, `android/prepare.py --project`); on a Poco M6 Pro 4G the app crashes on the first touch (breadcrumbs and the crash-report screen are in to find where) | Fix the touch crash, the black screen / "not responding" at start, performance; confirm the 720 px render height |
| Android armeabi-v7a (32-bit ARM) | Build script supports it, not in the default APK | Add to the CI APK, test on a 32-bit device |
| Windows x86 (32-bit) | Not started | i686 mingw target in `tools/native/build.py`, LuaJIT 32-bit, SDL2/OpenAL 32-bit DLLs, a CI job |
| Windows ARM64 | Not started | aarch64 mingw target, ARM64 LuaJIT (JIT works there), CI job |
| Linux arm64 / armv7 (Raspberry Pi, handhelds) | Not started | aarch64 and armhf targets (cross compiler or native ARM runner), Mesa GLES/GL check, a CI job |
| Linux x86 (32-bit) | Not started | Low priority; `-m32` build |
| iOS arm64 (iOS 12+) | Not started | SDL2 + Xcode project, LuaJIT in interpreter mode (JIT is forbidden), OpenGL ES 3.0, system OpenAL, signing; CI on macOS; needs an iPhone |
| iOS 10.3.3 / iPhone 5c (jailbreak, armv7, GLES 2.0 only) | Not started, blocked by rendering | The GLES 2.0 renderer below; 1 GB RAM, so a lean profile; cross build (Theos or Xcode 13) |
| Web (browser) | Not started, needs a decision | See "Web export" under Engine work |
| FreeBSD and other desktop Unix | Not started | Depends on SDL2 and LuaJIT availability; low priority |

Cross-cutting work that unlocks several rows:

- **GLES 2.0 renderer** (old Android, iPhone 5c, some embedded boards): a second shader dialect and a
  reduced feature set (no instancing, UBO, 3D textures, multiple render targets). It must not remove
  features from the ES 3.0 / desktop path: it is an additional quality profile with its own tests.
- **One CI matrix**: `native.yml` builds one target per job today; make the target list data (one table
  of target, runner, toolchain, artifact) so a new platform is one line, and run the regression suites on
  every target the runner can execute.
- **Per-target smoke test**: start the dev host, render ten frames, run the unit tests (already done on
  Linux and macOS) so a platform is "done" only when it runs, not when it links.
- **Performance budget for slow CPUs** (interpreter-only LuaJIT on iOS, 32-bit ARM): the quality
  profiles and `renderDensity` are the tools; measure with the Stats panel on each device class.
- Document the supported platform list and how to build for each in `docs/manual/platforms/01-running-and-packaging.md`
  once a row turns Done.

## Reported while making a game (shooter, v109.4, not checked yet)

Found by another AI session while building a simple shooter on v109.4. Not reproduced or verified
yet: check each one first, then fix the engine or the docs (no workarounds in projects).

- **renderDensity 0.5 in the sandbox**: with `renderDensity = 0.5` the sandbox (software GL) draws
  only a part of the 3D frame, with the UI on top; at 1.0 it is fine, and a real GPU has no such
  problem. The project uses 1.0 and makes the pixel look with a shader.
- **Children of a Camera3D are not drawn**: a weapon and a flashlight parented to the camera did
  not show; the project hangs them on a separate `CameraRig` node instead.
- **Mesh3D `transparency = 1` does not hide pooled meshes**: meshes from pools stay visible; the
  project uses `visible = false`.
- **Canvas shaders**: no `SCREEN_UV`; `hint_screen_texture` gave a black frame, so the project
  used `UV` and `Texel(TEXTURE, ...)`; a separate sampler uniform also drew broken.
- **Light gizmos are drawn in the game by default**: thin yellow lines on screen until
  `environment.debug.gizmos.enabled = false`. Debug drawing should be off unless asked for.
- **glb part names carry a `Shotgun.` prefix**: the model's parts are named `Shotgun.<part>`;
  check whether the importer adds the prefix or the file has it, and document the naming.
- **No way to unsubscribe from the game's event bus**: the project's `GameEvents` had no
  unsubscribe; it uses `connection:disconnect()`. Check whether the engine `Signal` docs and the
  starter make the disconnect path clear.
- **Windows build**: the workflow does not patch the exe icon and version; the SDL2 and OpenAL
  download links for Windows were not checked.

## Engine work

- **PascalCase enum sweep (owner rule)**: done for window content scaling, animation `curve`/`reference`, audio `waveform`/`filterType`, `clipMode` and text `align`/`verticalAlign`. The documentation inventory must look for any enum-like string left lowercase (options that are not in `propertySchema`, XML attributes, config tables) and rename it in one batch per enum, no aliases. Low-level `katsa.*` names (GL texture filter, `katsa.audio` effect names) stay lower case; the engine maps at the boundary.
- ~~Last `scene.world` users~~: done, prefab scripts use `scene.root:find(...)` (pack time) and `scene.node:create` (per copy).
- **One scale for both dimensions (default done in v109.2)**: `unitsPerMeter` now defaults to 1 in 2D and 3D (gravity 9.81, `Character` defaults in metres). The example scenes keep their own explicit `unitsPerMeter` (20 in 3D, 64 in 2D) and still work. Left: rescale those scenes to metres (sizes, speeds, cameras, models), the shadow and nav defaults that assume 20 units per metre, with screenshot checks of every scene; optional, it changes no behaviour.

- **Owner's list (2026-11-14)**: (1) SSAO (v108.8 shipped the depth-aware upsample and the soft intensity curve; the owner still has to confirm the banding on hardware) still bands over the whole screen on the owner's hardware (replicationLab screenshot: horizontal stripes on the map floor; I enabled SSAO in that scene's `level.lua` in v108.8, so it shows there; see also the older SSAO item below). (2) Audit all node classes for empty properties that do nothing, e.g. `visible` on `StorageFolder` (it is always hidden): remove them through the class `omit` list, with a test per class.
- **Terrain plugin (owner, 2026-12-02)**: a `terrain` plugin in the style of Roblox Terrain (a voxel/heightfield terrain node with materials, painting, water, collision and a LOD/chunk mesher), shown as a node with properties in the inspector like `InverseKinematics3D`. Plus a Terrain tool in the LevelEditor scene to create and configure it (brush, sculpt, paint, materials, size). Needs a design first (data format, chunk streaming, physics collider generation for Jolt, save format in the scene).
- **Warn when a plugin is not enabled (owner, 2026-12-02)**: done for node classes (an unknown class of a known plugin names the plugin and the `plugins = { name = true }` line). Left: a property or `extend` method of an inactive plugin (calling a missing method is a plain nil call), a debug section of an inactive plugin, `Plugins.require` of an inactive plugin; add a test per path.
- Audit every node class for properties that do nothing (see the item above); `v108_8/noOpProperties.lua` exists, check what it already covers.
- ImGui follow-ups: Windows and Android binaries (the owner builds them or CI does), `ImGuiLayer` docking option. Debug, Profiler and Console are ImGui windows now; Explorer, Properties and the main toolbar are ImGui too (owner asked later); the audio mixer overlay and the pause menu are still the engine UI; the old Debug overlay/console/diagnostics remain as the fallback without the native library.
- **Per-layer 3D for Shader2D (done as `viewLayers`)**: follow-ups: a layer pass redraws every frame (it does not reuse frames like the main render), an inspector multi-select for the group list (it is a comma separated string), and a quality profile entry for the pass density.
- **Shadow zig-zag on skinned low-poly meshes** (owner, stareShooter Destare ear/body: dark wedges following triangle edges): suspect the facet normal from `dFdx/dFdy(worldPosition)` in `world.glsl` (v108.7 hills fix), which mixes triangles at their edges in a 2x2 quad. Not reproduced in the sandbox (Blender is missing, the orbit camera ignores `KATSA_CAM`). Prove with a probe before changing it; the fix must keep the hills acne fix.
- **SSAO banding still visible on the owner's hardware (open, v108.7 attempt did not fix it)**: stareShooter, Camera3D `position = (-4.3898, 1.2821, 0.84169)`, `rotation = (5, 220.75, 0)`: horizontal striped hatching on the checker floor with SSAO on, clean with it off. v108.7 changed `post/ssao.glsl` (slope tolerance ignores depth edges and floors at the 24-bit depth step, factor 2.0): on llvmpipe it removed the bands (also the black ground of the `shadows` scene at a low camera) but the owner's screenshot (real GPU, probably other render density / driver) still shows them, so the sandbox does not reproduce the real cause. Next: ask for `Environment.render` density and quality, render the raw occlusion target and the blurred one separately (add a debug view like F4 Shadow view), suspect depth precision of the real driver (`depth24` sampled as `r`; try `depth32f`), half-resolution depth lookup (sample the depth texture at the matching full-resolution texel) and the blur step.
- multiplayerCars backlog (items 1-3 implemented in v108.7, awaiting the owner's hardware check; the rest not started): (1) wheels spin backwards when driving forward and vice versa; (2) steering and motion must be physical through the wheels: no front wheels, no turning; (3) after many hits the dented vertices drift backwards and the hood stretches into a strip (cap the accumulated offset or keep dents relative to the rest pose); (4) adapt the collision to the deformation, as a simplified shape that follows the car geometry without fine detail.
- **Video UI node (`VideoFrame`)** (2026-11-29: FFmpeg is now the optional `ffmpeg` plugin; 2026-11-28: node, FFmpeg backend, worker thread, audio clock, screen/Billboard/Surface UI done; guide `docs/manual/user-interface/11-video.md`; remaining: items 3, 4 shader, 5 and 6 SurfaceAppearance3D below, CI FFmpeg libs/test skip, Windows/Android check): only images exist today (`ImageLabel`, atlas/XML) and there is no video decoder. The name follows the Roblox-style node names (`ImageLabel`, `ScrollFrame`, `ViewportFrame`). Goal: load all popular formats (MP4, MOV, MKV, WebM, AVI, OGV; H.264, H.265, VP8, VP9, AV1, Theora, MPEG-4, ProRes). Plan:
  1. `UINode` with `source`, `playing`, `looped`, `volume`, `speed`, `time`, `scaleType` and `finished`/`looped` signals, drawn through the shared image component so layers, clipping, corners and UIStyler work unchanged; a small backend interface behind it.
  2. Main PC backend: FFmpeg (`libavformat`/`libavcodec`) loaded as shared libraries through FFI, like the other native libraries; use prebuilt LGPL shared builds (no GPL or nonfree parts, e.g. BtbN FFmpeg-Builds from GitHub) so nothing is compiled in CI and the engine stays clear of the LGPL; about 10-20 MB of libraries in a release. H.264/H.265 are patent-encumbered, VP9/AV1/Theora are free: note it in the docs.
  3. ~~Vendored fallback backend without any dependency~~ (2026-11-29: done: Ogg Theora + Vorbis built into `katsa_native` via libogg/libtheora/libvorbis in `vendor/`; `.ogv` plays everywhere without FFmpeg).
  4. Decode on a worker thread into a frame queue, YUV to RGB in a shader, audio into the engine mixer as the master clock.
  5. Mobile backends later: Android MediaCodec, iOS/macOS AVFoundation.
  6. Also: a `SurfaceAppearance3D` video texture, a docs guide, a test with a generated clip.
- **Web export (owner, 2026-12-06)**: run a Katsa project in a browser. Needs a decision before work starts. LuaJIT has no WebAssembly port (its JIT and FFI need native code), so the runtime would be built with Emscripten: SDL2 + a PUC Lua 5.1 compiled into one WASM module, and WebGL 2 for rendering. Open points:
  1. **FFI**: the engine calls native libraries through `ffi` (SDL, OpenAL, Box2D, Jolt, stb, threads). In WASM there is no `ffi`; those libraries would be linked into the module and exposed as Lua C modules behind the same `katsa.*` and `native` interfaces, so the engine layer above stays unchanged. This is the largest part.
  2. **Rendering**: shaders are already written in one dialect and translated to GLSL ES 300, which is what WebGL 2 uses; check the feature set (no 3D texture/instancing differences, no `glMapBuffer`, no geometry shaders) and add a quality profile if something has to be reduced. Features are not removed from the desktop path.
  3. **Threads** (Actor, parallel physics, video decode): need `SharedArrayBuffer`, which the browser only gives to pages served with COOP/COEP headers; fall back to running the work on the main thread when it is missing.
  4. **Files and saves**: packed project loaded over HTTP into the in-memory filesystem; the save directory on IndexedDB (IDBFS), flushed on exit and on a timer.
  5. **Audio**: OpenAL Soft's WebAudio backend, started after the first user gesture (browsers block it before).
  6. **Windows and input**: one canvas, so extra `Window` nodes (and the window functions: borderless, opacity, position) have no meaning; they must report that plainly (`warn`) instead of failing. Fullscreen and the pointer lock use the browser API. The main-loop must yield to the browser (`emscripten_set_main_loop`).
  7. **Cost**: the module is large (several MB), so a lean build profile (no ImGui tools, no FFmpeg plugin) and streaming load matter.
  Alternative to compare first: run the unmodified desktop build on a server and stream it (no port, but latency and hosting cost). A first prototype to prove the path: SDL2 + Lua + `katsa.graphics` clearing and drawing one mesh in a browser, then the dev host, then a scene. Say plainly what only a real browser can confirm (WebGL limits, audio unlock, memory).
- **AnimationTree**: a Godot-style graph canvas does not exist.
- **Models**: possible follow-ups `-convcol`, `-trigger`, per-mesh import settings.
- **Packager**: fused `--test-*` flags without an explicit game path are not picked up by the registry (`katsa Game --test-v108.5` works); investigate if it matters.
- **Prefabs**: `scene://` assigned to an existing node later is resolved against the scene that holds the world (the node cannot tell which scene wrote it); use `<name>://` or `scene.resources:canonical`. A real fix means resolving at load time in every resource loader. Not planned.

## Larger designs

Longer write-ups of open work (moved here from the former root `TODO.md`).

### UI: event-driven layout invalidation

`UI:layout()` decides whether anything changed by scanning every property of every node
(`source/engine/ui/layout/changeTracking.lua`, compiled schemas in `ui/layout/valueSnapshot.lua`).
That costs roughly 0.75 ms per call at 640 UI nodes (it was 1.2 ms before type tests stopped
going through `node:isA`), and it runs on every call of `getAbsolutePosition()`,
`getAbsoluteSize()`, `UI:hit()`, `UI:pointer()` and once per draw. The cost grows with the node
count, so large UIs (the level editor) pay for it several times per frame.

Status (v108.9): the absolute getters scan once per frame (`UI:layoutOnce`) and the scan is sparse
(0.36 ms at 611 nodes). The event-driven redesign below is only worth doing if profiles on real
hardware still show `UI:changed()`.

Goal: make `layout()` nearly free when nothing changed.

- Mark a node dirty when a layout-relevant property is written: through `__newindex` for absent
  keys, `PropertyChanges.set` for observed fields, and the managed vector `revision` for
  `position[1] = x` style writes.
- The hard part: properties stored as raw fields on the instance never reach `__newindex`, so
  they must move behind the typed/observed store (or be written through setters) before polling
  can be dropped. Engine code that writes scroll offsets, text measurements and layout results
  with `rawset` needs the same audit.
- Findings (v108.9 probe, 611 editor nodes, `ui:changed()` 1.08 ms on llvmpipe): UI vectors already
  bump the node's `_propertyRevision` (managed values, `valueTypes.assign`), but scalar properties
  (`text`, `fontSize`, `visible`, `backgroundTransparency`...) are raw instance fields: a write to
  an existing key never reaches `__newindex`, so nothing bumps. The Node3D route (move them into
  `_observedValues`, see `nodes/core/propertyChanges.lua`) makes every read of such a property a
  metamethod call, which hits drawing and hit-testing hard on UI nodes. Before any rewrite,
  benchmark the read overhead; the cheaper experiment is to gate only the `Snapshot.fields` call
  on a revision once the layout-relevant scalars are observed. Full Godot-style deferred layout
  (queue at end of frame, minimum-size propagation, container sort queue) also touches
  `layout/arrangement.lua` and `scrollCanvas.lua` and is not needed for the speed-up.
- Keep the polling scan as a debug check (`KATSA_VERIFY_LAYOUT`): run both and assert that the
  dirty flags never miss a change. The v106.8 suite (991+ UI checks) and the scene smoke tests
  are the regression net; real-GPU and Windows behaviour need the owner's confirmation.
- Until then, per-frame polling code should lay out once per frame (the level editor's
  `Kit.rect`) instead of calling the absolute getters in loops.

### multiplayerCars: collisions with other cars

- **Fixed (v108.9):** a car rammed by a client-driven car was launched (28 m/s in the probe, "into the
  sky" at time scale 4). The server keeps a kinematic stand-in for every client-driven car; its
  velocity was derived from the pose change per physics step, which is zero between network updates
  and several times the real speed on the step a pose lands, and a kinematic body never loses
  speed in a hit (infinite mass) while the real car was stopped by the same hit on its client. The
  stand-in now takes the replicated speed, and `PhysicsCar:limitPush` limits what a struck car can
  gain to the equal-mass collision result and caps hit speed and lift. Probe:
  `--test-v108.9.cars.accel` (`KATSA_SCALE=4` runs it at time scale 4).
- **Open:** the two-sided hit is still approximate. Properly, the server should run one shared
  contact with finite masses (the driver's client sends the impact, the server applies the
  impulse to the bot, and the client applies the reaction), instead of two independent solves.
- **Open, needs a decision:** car acceleration feels too fast. It matches the configuration
  (`acceleration = 24` m/s^2, 0 to 100 km/h in about 1.3 s; it was 14 before the "snappier car
  physics" commit) and both worlds step exactly once per 1/60 s, so it is tuning, not a
  server/client split artefact. Candidate: 14 to 16, with a gentler start and the top-speed taper.

## Ideas (not started, not asked for)

- Pick a single `*.katsa` automatically when the launcher finds only one.
- CI: run `tools/dev/testChanged.lua --since <base> --run` on pull requests instead of the full suites.
- Input action map follow-ups.
- **LOD follow-ups** (LODGroup with names, quality bias, zoom compensation, cross-fade, animation rates, shadow level and billboard level is done): automatic mesh simplification at import (pure Lua, static meshes first, cached next to the model; skinned meshes and shape keys later); choosing the level for several cameras (split screen); switching physics by distance; a dithered fade (screen-door) instead of the transparency fade; shadows from a coarser mesh instead of no shadow; billboards from several angles (impostors).
- **Temporal effects follow-ups** (history and velocity hints for `Shader2D` are done): velocity for user-shader vertex displacement, blend shapes, particles and transparent meshes, a built-in TAA pass on top of both. Check on real hardware: `rgba16f` canvases on mobile and the look of the Datamosh.
- README screenshots.
- Lag at high TimeScale (5): inherent (five fixed steps per frame); only mitigation ideas remain.

## Last

- Launcher UI (the owner decides when).

- ~~**Button2D / Button3D click components**~~: done (`source/engine/nodes/interactions/button2D.lua`, `button3D.lua`). Left: replace text `Button` nodes by `Label` + `Button2D` (see the parity item below).
- **2D/3D setting parity audit** (2026-11-28): found gaps to decide on. `Node2D` has no `layerGroup` or `inheritScale` (Node3D has both); `Camera2D` has no `visible`; `ParticleEmitter2D` has no `pixelate`/`fitMode`/`layerGroup`/`inheritScale` (3D emitter has them); `Camera2D.followTarget` vs the Camera3D `follow*` family (kept apart on purpose: Camera2D has no smoothing). Button2D/Button3D already share names. Replace text `Button` nodes by `Label` + `Button2D` (about 250 uses in the examples plus engine panels) once the visual defaults (theme button look) move into uiStyler.

- **Windows .exe resources, check on real Windows**: the icon and VERSIONINFO are written (peResources.py, verified against llvm-rc and llvm-readobj); confirm Explorer's file properties, the Task Manager name and the icon look right, and decide about signing (signed hosts are refused). iOS plist notes still open.
- **appShowcase on real Windows**: the black frame at Start is gone with the Overscan switch (owner confirmed, 2026-12-06). Still to confirm: the Overscan layout matches the one without it pixel for pixel (the UI took its size from the wider window before; fixed in the sandbox, not seen on Windows), the shrink is smooth, the taskbar stays hidden under the borderless full-display window, the pixel step (`layoutScale`) looks right, and the pointer lands on the close button (otherwise the log prints the pointer and button rectangles).
- **Fullscreen toggle flicker on Windows** (owner, 2026-12-05): switching to fullscreen and back sometimes flashes the screen black once or several times, and the taskbar shows and hides at those moments. `Platform:setFullscreen` now raises the window after entering fullscreen (taskbar part, unverified), and `Window.setFullscreen` queues a resize event so the loop redraws a few frames after the change; the black frames are the compositor discarding the window contents during the mode change and need real-hardware tests (ideas: more redraw frames after a mode change, a `windowRedrawFrames` request from `Window.setFullscreen`). A borderless-sized window instead of the system switch is now available as `window:setOverscan` (Godot's +2 px trick); it removed the flash in appShowcase, so the plain fullscreen toggle is the remaining case.
- **One scene system for every window** (owner, 2026-12-05): done in v109 for events, scene stack, resizing, focus and closing (`windowHost.lua`, `windowParity` test). Done for other windows: the error report and frame reuse. Window node and process channels are done. Still main-only: test runners. Per-window DPI scale, `uiScale` on the Window node, `quitOnClose` and content scaling (`setContentScale`, `setOverscan`) are done for every window. Open: a `Window` node per-window vsync is not possible with one shared GL context (`fps` is the pacing), and real-Windows checks of focus, z-order, modal input and the console terminals.

- **Possibly dead modules** (2026-12-09, `tools/dev/deadModules.py` after v109, v106.8, v107, v108.5, v108.7, physics2d and all scene smoke runs; some load only on rare paths: workers, Android, crash screen, editor popups, ffmpeg), decide one by one:
    - `source/engine/cameras/debugCamera.lua`
    - `source/engine/debug/crash/crashHistory.lua`
    - `source/engine/debug/crash/errorScreen.lua`
    - `source/engine/editor/curves/curveView.lua`
    - `source/engine/editor/curves/goalEditor.lua`
    - `source/engine/editor/curves/popupBody.lua`
    - `source/engine/editor/curves/sequenceEditor.lua`
    - `source/engine/editor/debug/diagnostics.lua`
    - `source/engine/editor/inspectors/boneMaskEditor.lua`
    - `source/engine/editor/inspectors/uniformEditor.lua`
    - `source/engine/editor/panels/groupEditor.lua`
    - `source/engine/editor/panels/matrixDialog.lua`
    - `source/engine/editor/panels/popup.lua`
    - `source/engine/editor/panels/popupColor.lua`
    - `source/engine/editor/panels/popupStyle.lua`
    - `source/engine/editor/panels/popupValues.lua`
    - `source/engine/editor/panels/shaderLayers.lua`
    - `source/engine/graphics/debug/shadowProbe.lua`
    - `source/engine/graphics/quality/qualityProfiles.lua`
    - `source/engine/init.lua`
    - `source/engine/math/cframe.lua`
    - `source/engine/ui/input/regions.lua`
    - `source/engine/video/worker.lua`
    - `source/katsa/graphics/gl/glShaderCheck.lua`
    - `source/katsa/host/entry.lua`
    - `source/katsa/notification/android.lua`
    - `source/katsa/platform/headlessEgl.lua`
    - `source/katsa/thread/worker.lua`
    - `source/plugins/media/ffmpeg/binding/libav.lua`
    - `source/plugins/media/ffmpeg/decoder.lua`

- **mediaDevices on real hardware** (2026-12-09): the plugin is done and tested on test devices; still to try on real machines: microphone switching on Windows, the V4L2 webcam on Linux (YUYV and Motion-JPEG), permission prompts. Webcam backends for Windows (Media Foundation) and macOS (AVFoundation) do not exist yet; `getWebcams()` is empty there.

- **multiplayerCars: a car part left behind until Physics 3D debug is switched on** (owner, 2026-12-09, third case after two steering-wheel reports): a bot's body stayed where the bot was (drawn, no collider) while the bot drove away without it, and enabling F4 > Physics 3D debug brought it back. Not reproduced in the sandbox: `KATSA_STALE_DENT=1 --test-v109.cars.stale` dents and repairs every car while it drives and checks every part against what the renderer drew (8220 node and 5712 drawn checks, no stale part); the frame cache is volatile in every frame there ("Animation"), so a reused frame is not the cause. Open leads: the debug pass touches `Physics:debugPoses()` (render poses of bodies), instanced draw of parts that share the asset geometry (copy-on-write in `carModel.deform`), geometry swap shared/own copy of a part right when the car is moving. Next time it happens: note whether the ghost is a repaired/dented part, and run with `--log` so the console shows the car views (`car view took ...` lines) around the moment.

- **Explicit world creation in `main.lua`** (owner idea, 2026-12-09): instead of the host always building the world, renderer, UI and input before `create`, a scene would call `scene:createWorld2D()` and/or `scene:createWorld3D()` itself, so a UI-only or 2D-only scene pays for nothing it does not use and no `runtime` flag is needed. Needs the host, `frame.lua`, the overlays and the example modules (navigation, F4, Workspace) to work without a 3D world or renderer, and every example scene to call the new functions. Measured benefit is small (the whole extra Renderer/World/UI setup is about 3-11 ms when a scene opens), so the value is flexibility. Suggested first step: add the two functions as optional calls on top of today's behaviour, then decide about turning the default creation off.

- **Features the legacy navigation Tools panel had and ImGui has not** (2026-12-10): global time-scale button, audio mixer sliders, music toggle, billboards on/off, billboard motion toggle, demo shader effects. They went away with the header (they only showed on machines without ImGui); recover from git history (`game/runtime/navigation.lua` before v109.2 devTools) if wanted as ImGui windows or toolbar items. `validation/tests/integration/{runtime,features}.lua` (`--test-shadows`) still describe the old header and the 2018 'original' scene and no longer run.


- **Project and scene global modules like Godot autoloads** (owner, 2026-12-14): a project's `conf.lua` lists module paths that become globals for the whole project, and a scene's `conf.lua` lists modules that are globals only inside that scene. The global's name is written in the module itself (like a Godot autoload's name), not in the list. To decide in a separate discussion: how a module declares its name, load order and dependencies between such modules, what happens on a name clash with an engine global (`CFrame`, `Signal`, see `source/engine/core/globals.lua`), scene unload cleanup, and the editor listing. No aliases; examples, docs and tests follow.

- **Replace `replicated` / `replicatedProperties`?** (owner, 2026-12-14): maybe rename or redesign the replication properties (used by `source/engine/net/replication/*` and the inspector schema). Think about the naming first (for example how Godot's `MultiplayerSynchronizer` / `replication_config` names it) and whether one node-based setting (a synchronizer node with a property list) is clearer than two properties; no aliases, update examples, docs and tests when it changes.
