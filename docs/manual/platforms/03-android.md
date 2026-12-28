# Android

Building an APK and what is different on a phone.

**You will learn**

- the toolchain,
- building and installing,
- what changes on a touch device.

## Toolchain

You need Android SDK 34, NDK r26 or newer, JDK 17 and Gradle. The project in `android/` is prepared by a script:

```text
python android/prepare.py --game <folder> --abis arm64-v8a
cd android && ./gradlew assembleDebug
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

`--game` or `--project` names what to bundle; `--abis` picks the processors (`arm64-v8a` for modern phones). Jolt is built for arm64 and arm only, so an x86_64 emulator falls back to the Oimo physics backend.

## On a phone

- Rendering uses a height of 720 pixels (`katsa.renderHeight`) and the screen is scaled, to keep fill rate low. UI is laid out in about 540 units tall, so use `Scale` sizes and `anchorPoint`.
- Touch is the primary pointer; `pointerId` tells fingers apart. Mouse-style dragging in scroll frames is off by default; touch always swipes ([Scrolling](../user-interface/07-scrolling.md)).
- The joystick relocates away from scene UI; keep runner touch actions reachable. Hide free-camera controls when there is no 3D camera.
- Three fingers on the screen open the console. Its `Share` button saves the log as a `.log` file and opens the system share sheet, so the file goes straight to a messenger, mail or a drive; games can do the same with any file of the save directory through `katsa.system.shareFile(path, title)`.
- The game turns with the phone in every direction unless `conf.lua` fixes it: `app = { orientation = 'Landscape' }` (both landscape sides) or `'Portrait'` (both portrait sides); the default is `'Any'`, which also respects the phone's rotation lock. It goes into the APK manifest and SDL's orientation hint ([conf.lua](../core-concepts/10-conf-lua.md#application-info)). At run time `katsa.window.setOrientation('Portrait')` turns or fixes it and `setOrientation('Any')` frees it again; `getOrientation()` reads it.
- `ffmpeg` video is not available; use Ogg Theora `.ogv`, which plays and records on the built-in codec.
- A perf line is logged every few seconds (frame time; the draw phase split into the 3D render and the interface, `draw 85.0 (3d 50.0, ui 35.0)`; `gpu N ms` from GPU timer queries, `n/a` on a GPU without `EXT_disjoint_timer_query` and for a moment after a resize, since queries that saw a render target deleted are never read; draw calls; `jit: ... cache flushes N | NYI: bytecode x120; ...`, the commonest reasons LuaJIT gave up compiling a trace). A `draw` much longer than `gpu` means the CPU side (Lua or the driver) limits the frame, a `gpu` close to the frame time means the GPU does. A second line, `3d phases: cache .., culling .., lights .., shadowScan .., shadowBuild .., prepass .., main .., post .. ms`, splits the 3D render (`main` includes the depth prepass and the post-processing chain, `post` is that chain alone). Once per scene, 8 s after it starts, every GL call is timed for one window and the heaviest are logged (`GL calls per frame: ... | glDrawArrays 40.0 ms (98 calls), ...`): a call that takes far longer than the rest is where the driver waits; read it with `adb logcat`. Many flushes mean the JIT keeps throwing compiled code away; the brackets say why: `machine code memory` (LuaJIT found no room for machine code), `trace limit`, or `intended` (scene changes, a stopped profile; these never count towards turning the JIT off). The engine reserves all machine code as one area at the first trace, so the GPU driver's mappings near the JIT on ARM64 cannot make it fail. An event phase over 30 ms logs `Slow event phase: N ms | reading events .. ms (1), touchmoved .. ms (2), pump .. ms (1)`: its three largest parts with their count, where `pump` is the OS and `reading events` the engine translating and merging the queued events. `KATSA_PERFLOG=profile` adds sampling profiles of slow scenes; stopping a profile flushes every trace, so it is off by default.
- A native crash (a fault inside the GPU driver or another native library) is written to a report that the next start prints into the log. It gives the faulting address and the return address, then a backtrace; each address names its library, the offset inside it (for `addr2line` or `ndk-stack`) and the nearest exported symbol. Two lines say what the engine was doing: `engine phase:` (for example `draw 3d: main pass`, `resize`, `draw interface`) and `last shader:` (`compiling pixel shader of assets/shaders/fx.glsl`, `linking ...` or `drawing with ...`).
- `android/prepare.py` pins LuaJIT to a commit and rebuilds it when the pin changes.

!!! info "Real hardware"
    The Android package and the macOS build are not yet verified on real hardware in the project's own tests. Treat first runs as tests and report problems with the log from the console.

**Next:** [Performance](04-performance.md).
