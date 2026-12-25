# Third-party dependencies

`vendor` stores third-party code and the exact artifacts used by this project. Keep upstream licenses, version pins and local-patch notes with each dependency. Project adapters belong in `source/engine`; build and verification tools belong in `tools/build`.

| Directory | Included content | Project integration |
| --- | --- | --- |
| `json/` | JSON library and license | Data/import tools |
| `box2d/` | Box2D 2.3.1 source and zlib license (one local patch: squared weld threshold in `b2PolygonShape.cpp`) | Built into `katsa_box2d` by `tools/native/build.py`; used by `source/katsa/physics` |
| `enet/` | ENet 1.3.18 sources (reliable UDP) and MIT license | Built into `katsa_net` by `tools/native/build.py`; used by `source/katsa/net` |
| `stb/` | `stb_image`, `stb_image_write`, `stb_truetype`, `stb_vorbis` and the stb license | Compiled into `katsa_native` by `tools/native/build.py` |
| `drlibs/` | `dr_mp3` 0.7.5, `dr_flac` 0.13.5 and `dr_wav` 0.14.7 (public domain / MIT-0), pinned commit in `UPSTREAM.md` | Compiled into `katsa_native` (`native/source/native/audioFormats.c`) |
| `ogg/`, `theora/`, `vorbis/` | libogg, libtheora (decoder and encoder) and libvorbis (with libvorbisenc), BSD-3-Clause; pinned commits in `theora/UPSTREAM.md` | Compiled into `katsa_video` (`native/source/video/video.c` and `writer.c`, source lists in `tools/native/build.py`); the built-in Ogg Theora video decoder and the `.ogv` recorder |
| `oimoPhysics/` | Generated Lua runtime, Haxe source, licenses and upstream/local-patch notes | `source/engine/physics/3d/backends/oimo/` |
| `joltPhysics/` | Pinned joltc header, generated FFI declarations, platform libraries, licenses and provenance | `source/engine/physics/3d/backends/jolt/` |

Oimo's `init.lua` is the runtime module generated from Haxe. Its `source/` directory is source code for rebuilding that module, rather than a second solver that runs alongside it. The local BVH and angular-velocity fixes are recorded in [UPSTREAM.md](oimoPhysics/UPSTREAM.md).

Jolt executes compiled native code through the joltc C API. The full Jolt C++ tree is not required to launch this game. The distribution includes the artifacts it actually loads and pins the upstream source versions needed to reproduce or replace them. See [Jolt provenance](joltPhysics/UPSTREAM.md) and [native build/platform notes](joltPhysics/README.md).

```text
vendor/
  json/
  box2d/
    Box2D/                    upstream sources
    LICENSE.txt
  enet/
    include/enet/, *.c, LICENSE.txt
  stb/
    stb_*.h, stb_vorbis.c, LICENSE
  oimoPhysics/
    init.lua
    source/                   Haxe source snapshot
    UPSTREAM.md, licenses
  joltPhysics/
    include/
      joltc.h                 pinned upstream C API
      joltc.ffi.h             generated single-precision LuaJIT declarations
    native/
      win-x64/joltc.dll
      linux-x64/libjoltc.so
      android-arm/libjoltc.so
      android-arm64/libjoltc.so
    provenance.json
    UPSTREAM.md, README.md, licenses
```

From the repository root:

```text
python tools/build/oimo/build.py --haxe /path/to/haxe
python tools/build/jolt/prepareNative.py
python tools/build/jolt/generateBindings.py --check
```

Haxe 4.3.7 is an external build tool. `prepareNative.py --download` restores pinned Jolt libraries and verifies their hashes before replacing them; ordinary startup is offline.

Keep dependency upgrades separate from style-only edits. Do not reformat generated Lua, upstream Haxe, dependency headers or licenses with the first-party formatters.

## Built-in 2D solver

2D physics uses Box2D 2.3.1 from `vendor/box2d`. `tools/native/build.py` compiles it, together
with the project's C++ bridge in `native/source/box2d`, into the `katsa_box2d` library; the Lua
binding is `source/katsa/physics` and the engine adapter is `source/engine/physics/2d`. No second
copy of the upstream tree exists. The Jolt and Oimo artifacts stay pinned in their own vendor
folders.
