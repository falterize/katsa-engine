# Авторы и благодарности

Katsa построен на работе других людей. Каждая библиотека хранит свою лицензию рядом с исходниками
(`vendor/`, `assets/fonts/engine`, `source/plugins/tools/imgui/vendor`).

| Компонент | Автор | Для чего |
| --- | --- | --- |
| [LuaJIT](https://luajit.org/) | Mike Pall | среда выполнения скриптов |
| [SDL2](https://libsdl.org/) | Sam Lantinga и участники | окно, ввод и Android-активность |
| [Box2D](https://github.com/erincatto/box2d) | Erin Catto | 2D-физика |
| [Jolt Physics](https://github.com/jrouwe/JoltPhysics), [joltc](https://github.com/amerkoleci/joltc), [JoltPhysicsSharp](https://github.com/amerkoleci/JoltPhysicsSharp) | Jorrit Rouwe; Amer Koleci | бэкенд 3D-физики, его C API и бинарные сборки |
| [OimoPhysics](https://github.com/saharan/OimoPhysics) | Yuya Saito (saharan) | бэкенд 3D-физики на чистом Lua |
| [ENet](https://github.com/lsalzman/enet) | Lee Salzman | надёжный UDP для `katsa.net` |
| [stb](https://github.com/nothings/stb) | Sean Barrett | загрузка изображений и запись PNG, декодирование TrueType и Ogg Vorbis |
| [dr_libs](https://github.com/mackron/dr_libs) | David Reid | декодирование MP3, FLAC и WAV |
| [libogg, libvorbis, libtheora](https://xiph.org/) | Xiph.Org Foundation | декодирование видео Ogg Theora (`VideoFrame`) и запись `.ogv` (`scene:record`) |
| [FFmpeg](https://ffmpeg.org/), [dav1d](https://code.videolan.org/videolan/dav1d), [libvpx](https://chromium.googlesource.com/webm/libvpx), [Opus](https://opus-codec.org/) | разработчики FFmpeg; VideoLAN; WebM Project; Xiph.Org Foundation | другие видеоформаты и их запись (плагин `ffmpeg`) |
| [Dear ImGui](https://github.com/ocornut/imgui), [cimgui](https://github.com/cimgui/cimgui) | Omar Cornut; участники cimgui | окна инструментов движка (плагин `imgui`) |
| [json.lua](https://github.com/rxi/json.lua) | rxi | JSON |
| [DejaVu Sans](https://dejavu-fonts.github.io/) | Bitstream, Inc. и авторы DejaVu (Stepan Roh и другие) | шрифт интерфейса по умолчанию |

## Помощь ИИ

Katsa разработан при большой помощи ИИ-сервисов: они писали и проверяли значительную часть кода, тестов
и документации под руководством автора. Благодарность этим сервисам и стоящим за ними компаниям:

| Сервис | Компания | Для чего |
| --- | --- | --- |
| [Codex](https://openai.com/codex/) | OpenAI | ранняя разработка движка, код и ревью |
| [Claude](https://claude.com/) (Claude Code) | Anthropic | разработка, рефакторинг, тесты, документация |

Ресурсы примеров (модели, текстуры, музыка) и их авторство описаны в
[репозитории примеров](https://github.com/falterize/katsa-engine-examples).
