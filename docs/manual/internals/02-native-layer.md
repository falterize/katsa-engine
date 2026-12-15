# The native layer

The C and C++ under the Lua runtime, and how Lua reaches it.

**You will learn**

- what is native,
- how the libraries are loaded,
- how to build them.

## What is native

| Library | Purpose |
| --- | --- |
| `katsa_native` | window and input through SDL2, OpenGL loading, image and audio decoding |
| `katsa_box2d` | Box2D 2D physics |
| Jolt, Oimo | 3D physics backends (Jolt is native, Oimo is Lua) |
| `katsa_net` | ENet UDP transport |
| `katsa_threads` | worker threads |
| `katsa_video` | video decoding |
| OpenAL | audio output |

The project's own C and C++ is in `native/`; third-party code (Box2D, stb, ENet and others) is pinned in `vendor/` with its license and local patches recorded, and is never hand-formatted.

## From Lua

LuaJIT's FFI calls the libraries directly, so there is no binding layer to maintain. Keep these rules:

- keep a Lua reference to every callback you give to C for as long as C may call it, and keep the JIT safeguards that the existing modules use around them;
- dispatch physics contact events after the native solver unlocks;
- keep allocations out of hot loops: reuse buffers, cdata and tables.

## Loading and building

The loader looks for libraries by platform and architecture in `KATSA_LIB_DIR`, the executable's folder and `lib/`. A missing optional library (for example `katsa_net`) disables its feature with a clear message instead of crashing. Build with `python tools/native/build.py <target> [lib]`.

!!! info "Real hardware"
    Native builds are checked on Linux in the sandbox. Windows and Android binaries need confirmation on those systems.

**Next:** [Contributing](03-contributing.md).
