# Katsa
<img width="256" height="256" alt="Logo" src="https://github.com/user-attachments/assets/f4e0a692-4519-484c-9898-bfb491d6d54d" />

A Lua 2D and 3D engine and interactive example collection on its own LuaJIT + OpenGL runtime (earlier versions used LÖVE as a wrapper): scene nodes, materials, lighting, shadows, animation, Box2D/Jolt/Oimo physics, particles, audio and 2D/world-space UI. Workspace provides runtime inspection and editing; scenes are authored in code.

[![Docs](https://img.shields.io/badge/docs-website-2ea44f)](https://falterize.github.io/katsa-engine/eng/) [![Discord](https://img.shields.io/discord/1301209073454420060?color=5865F2&logo=discord&logoColor=white&label=Discord)](https://discord.gg/Vf4uXGPfRa)
<!-- [![Release](https://img.shields.io/github/v/release/falterize/katsa-engine?label=Download&color=2ea44f)](https://github.com/falterize/katsa-engine/releases/latest) -->

## Run

Full instructions for every platform (Windows, Linux, macOS, Android), packaging and
troubleshooting: **[Running and building Katsa](https://falterize.github.io/katsa-engine/eng/manual/platforms/01-running-and-packaging.html)**.

Quick start from source:

1. Install Git, Python 3.10+, LuaJIT 2.1 and a C compiler (Windows: llvm-mingw; Linux: clang or gcc;
   macOS: Xcode command line tools).
2. Build the native libraries: `python tools/native/build.py windows` (or `linux`, `macos`).
3. Get SDL2 and OpenAL Soft: on Windows put `SDL2.dll` and `soft_oal.dll` into `lib\` together with
   the built DLLs; on Linux and macOS install them with the package manager.
4. Run the engine from this folder:

| Command | What starts |
| --- | --- |
| `luajit tools/dev/katsa.lua .` | Nothing to run: a black window and a console message. |
| `luajit tools/dev/katsa.lua path/to/scene` | One scene (folder or archive). |
| `luajit tools/dev/katsa.lua path/to/project` | A project: a folder or archive with a `conf.lua`. |

The engine ships no scenes. Clone [katsa-engine-examples](https://github.com/falterize/katsa-engine-examples)
next to it and run `luajit tools/dev/katsa.lua ../katsa-engine-examples`: the menu lists every example
scene, searchable by name and tags. Drop a scene or project on the window to switch to it. See
[Projects and scenes](https://falterize.github.io/katsa-engine/eng/manual/core-concepts/01-scenes.html).

Useful flags: `--physics-jolt` or `--physics-oimo` (3D physics backend; auto prefers Jolt),
`--shared <folder>` (more `shared://` asset folders). See the
[quality guide](https://falterize.github.io/katsa-engine/eng/manual/3d/15-render-quality.html) for resolution, VSync and sampling settings.

## Learn Katsa

The documentation lives on the website: **[falterize.github.io/katsa-engine](https://falterize.github.io/katsa-engine/eng/)** (English and
Russian). It is a manual in the style of the Godot docs: tutorials for a first 3D and a first 2D game, core concepts, one section per area (input, UI, 2D, 3D, physics, audio, effects, networking, plugins and tools, platforms, engine internals) and a class reference with one page per node class and API module. The same pages are kept in this repository in [`docs/manual`](docs/manual/index.md).

## Project layout

| Directory | Content |
| --- | --- |
| `source/engine/` | Reusable engine services and node APIs |
| `game/runtime/` (in the examples repository) | The example project's runtime: the menu, pause menu, navigation and on-screen controls |
| `source/plugins/` | Optional features in category folders: `tools` (`devTools`, `imgui`, `profiler`), `media` (`ffmpeg`, `mediaDevices`), `animation` (`ik`, `ragdoll`), `world` (`lod`, `pathfinding`), `ui` (`uiStyler`), `services` (`ads`) |
| `validation/` | All tests: integration, performance, fixtures and versioned regression suites (`validation/tests/`) |
| `native/` | The project's C/C++ sources: one folder per native library in `native/source` |
| `assets/` | Only what the engine itself needs: shaders, the default font, fallback textures, the click sound |
| `vendor/` | Pinned third-party dependencies and licenses (Box2D, ENet, stb, dr_libs, Ogg, Vorbis, Theora, Jolt, Oimo, json) |
| `tools/` | Asset generation, importing, building, documentation and dependency verification |
| `docs/` | The [manual](docs/manual/index.md) (also published as the [website](https://falterize.github.io/katsa-engine/eng/)), instructions for AI agents (`docs/AGENTS.md`), changelog and images |

Every World2D/World3D automatically owns an `Environment` with categorized Debug and particle
settings. Both world dimensions select their view through `currentCamera`.

Build an archive with `python tools/build/packageProject.py --output dist`
([packaging](https://falterize.github.io/katsa-engine/eng/manual/platforms/01-running-and-packaging.html#packaging)). Project code is MIT; see
[LICENSE](LICENSE) and the [asset/dependency notices](https://falterize.github.io/katsa-engine/eng/credits.html).

## Credits

Katsa is built on the work of others. Each library keeps its own license next to its sources
(`vendor/`, `assets/fonts/engine`, `source/plugins/tools/imgui/vendor`).

| Component | Author | Used for |
| --- | --- | --- |
| [LuaJIT](https://luajit.org/) | Mike Pall | the scripting runtime |
| [SDL2](https://libsdl.org/) | Sam Lantinga and contributors | window, input and the Android activity |
| [Box2D](https://github.com/erincatto/box2d) | Erin Catto | 2D physics |
| [Jolt Physics](https://github.com/jrouwe/JoltPhysics), [joltc](https://github.com/amerkoleci/joltc), [JoltPhysicsSharp](https://github.com/amerkoleci/JoltPhysicsSharp) | Jorrit Rouwe; Amer Koleci | 3D physics backend and its C API and binaries |
| [OimoPhysics](https://github.com/saharan/OimoPhysics) | Yuya Saito (saharan) | pure Lua 3D physics backend |
| [ENet](https://github.com/lsalzman/enet) | Lee Salzman | reliable UDP for `katsa.net` |
| [stb](https://github.com/nothings/stb) | Sean Barrett | image loading and PNG writing, TrueType and Ogg Vorbis decoding |
| [dr_libs](https://github.com/mackron/dr_libs) | David Reid | MP3 and FLAC decoding |
| [libogg, libvorbis, libtheora](https://xiph.org/) | Xiph.Org Foundation | Ogg Theora video decoding (`VideoFrame`) |
| [Dear ImGui](https://github.com/ocornut/imgui), [cimgui](https://github.com/cimgui/cimgui) | Omar Cornut; the cimgui contributors | the engine tool windows (`imgui` plugin) |
| [json.lua](https://github.com/rxi/json.lua) | rxi | JSON |
| [DejaVu Sans](https://dejavu-fonts.github.io/) | Bitstream, Inc. and the DejaVu authors (Stepan Roh and others) | the default UI font |

### AI assistance

Katsa was developed with a great deal of help from AI services, which wrote and reviewed much of
the code, tests and documentation under the author's direction. Credit goes to these services and
to the companies behind them:

| Service | Company | Used for |
| --- | --- | --- |
| [Codex](https://openai.com/codex/) | OpenAI | early engine development, code and review |
| [Claude](https://claude.com/) (Claude Code) | Anthropic | development, refactoring, tests, documentation |

Assets of the example scenes (models, textures, music) and their credits live in the
[examples repository](https://github.com/falterize/katsa-engine-examples).
