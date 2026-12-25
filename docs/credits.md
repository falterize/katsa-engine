# Credits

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
| [dr_libs](https://github.com/mackron/dr_libs) | David Reid | MP3, FLAC and WAV decoding |
| [libogg, libvorbis, libtheora](https://xiph.org/) | Xiph.Org Foundation | Ogg Theora video decoding (`VideoFrame`) and `.ogv` recording (`scene:record`) |
| [FFmpeg](https://ffmpeg.org/), [dav1d](https://code.videolan.org/videolan/dav1d), [libvpx](https://chromium.googlesource.com/webm/libvpx), [Opus](https://opus-codec.org/) | the FFmpeg developers; VideoLAN; the WebM Project; Xiph.Org Foundation | other video formats and their recording (`ffmpeg` plugin) |
| [Dear ImGui](https://github.com/ocornut/imgui), [cimgui](https://github.com/cimgui/cimgui) | Omar Cornut; the cimgui contributors | the engine tool windows (`imgui` plugin) |
| [json.lua](https://github.com/rxi/json.lua) | rxi | JSON |
| [DejaVu Sans](https://dejavu-fonts.github.io/) | Bitstream, Inc. and the DejaVu authors (Stepan Roh and others) | the default UI font |

## AI assistance

Katsa was developed with a great deal of help from AI services, which wrote and reviewed much of
the code, tests and documentation under the author's direction. Credit goes to these services and
to the companies behind them:

| Service | Company | Used for |
| --- | --- | --- |
| [Codex](https://openai.com/codex/) | OpenAI | early engine development, code and review |
| [Claude](https://claude.com/) (Claude Code) | Anthropic | development, refactoring, tests, documentation |

Assets of the example scenes (models, textures, music) and their credits live in the
[examples repository](https://github.com/falterize/katsa-engine-examples).
