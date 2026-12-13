# Запуск и сборка Katsa

Это руководство проведёт вас от свежего клона до работающего движка и готовой к поставке игры на Windows,
Linux, macOS и Android. Каждую команду нужно выполнять из корня репозитория.

- [Как работает Katsa](#how-katsa-runs): части, [что такое хост](#what-the-host-is) и три способа запустить игру
- [Быстрый старт](#quick-start-run-from-source): запуск из исходников за несколько минут
- [Windows](#windows), [Linux](#linux), [macOS](#macos), [Android](#android): полные шаги для каждой платформы
- [Упаковка игры](#packaging-a-game), [справочник build.py](#buildpy-reference),
  [устранение неполадок](#troubleshooting)

## Как работает Katsa { #how-katsa-runs }

Движок — это код на Lua (`source/`) поверх небольшого нативного слоя:

| Часть | Что это | Кто предоставляет |
| --- | --- | --- |
| LuaJIT | виртуальная машина Lua | исполняемый файл `luajit` (разработка) или встроен в хост Katsa |
| Хост `katsa` / `katsa.exe` | крошечный исполняемый файл: LuaJIT плюс рантайм Lua, дописанный как ZIP | собирается из `native/source/host` |
| `katsa_native` | UTF-8 файлы, изображения, Ogg Vorbis, MP3, FLAC и декодирование шрифтов | собирается из `native/source/native` |
| `katsa_box2d` | 2D-физика (Box2D) | собирается из `native/source/box2d` + `vendor/box2d` |
| `katsa_net` | сеть (ENet) | собирается из `native/source/net` + `vendor/enet` |
| `katsa_threads` | рабочие потоки для узла Actor | собирается из `native/source/threads` |
| `katsa_video` | встроенный декодер видео Ogg Theora + Vorbis для `VideoFrame` (libogg, libtheora, libvorbis из `vendor/`) | собирается из `native/source/video` |
| SDL2 | окно, контекст OpenGL, ввод | скачивается (см. каждую платформу) |
| OpenAL Soft | звук | скачивается |
| FreeType (необязательно) | альтернативный рендерер шрифтов | скачивается; при отсутствии используется встроенный |
| Jolt (`joltc`) | 3D-физика | собрана заранее в `vendor/joltPhysics/native/`, делать ничего не нужно |

Нативные библиотеки — **для каждой платформы и архитектуры CPU**: `.dll` никогда не работает на Linux, `.so` для
arm64 — никогда на x86_64. Движок ищет их в таком порядке: папка из переменной окружения `KATSA_LIB_DIR`, папка
исполняемого файла, `lib/` рядом с исполняемым файлом, а при запуске из исходников также `native/build/<platform>/`.

### Что такое хост { #what-the-host-is }

Хост (`katsa.exe` на Windows, `katsa` на Linux и macOS, `libmain.so` на Android) — небольшая программа, около
800 КБ, которая делает одно: превращает код Lua в программу, запускаемую двойным щелчком, без установленного
`luajit`.

1. Он читает **собственный файл**. После машинного кода дописан ZIP-архив (рантайм Lua `source/`, а для «слитой» игры ещё и файлы игры). Раскладка описана в `native/source/host/host.h`.
2. Он создаёт состояние Lua и запускает `__katsa/boot.lua` из этого архива. Дальше движок стартует точно так же, как из исходников.
3. Он даёт Lua одну глобальную переменную `katsa_host`: `exe` (путь файла, UTF-8), `args` (командная строка, UTF-8) и `read(name)` (файл из архива).
4. Он экспортирует C API Lua, который нужен `katsa_threads` для создания рабочих состояний узлов `Actor`. Без этого рабочие потоки не запустятся в упакованной игре.

Сам по себе хост — пустая оболочка: в нём нет ни движка, ни игры. Файл становится запускаемым `katsa.exe` или
`MyGame.exe` только после того, как `packageKatsa.py` допишет архив:

```text
host (native/build/<platform>/katsa[.exe])  +  ZIP archive  =  dist/katsa[.exe]  (or dist/MyGame[.exe])
```

Хост пересобирают редко: только когда меняется `native/source/host` или `native/source/threads`, либо для новой
платформы. Изменение кода Lua не требует сборки хоста, потому что код Lua живёт в архиве и заменяется при
упаковке. Разработка из исходников (`luajit tools/dev/katsa.lua .`) хост вообще не требует.

Есть три способа запустить игру:

| Способ | Команда | Когда |
| --- | --- | --- |
| Из исходников | `luajit tools/dev/katsa.lua <scene or project>` | разработка: правьте Lua, перезапускайте, сборка хоста не нужна |
| Общий рантайм | `katsa <game folder or .katsa>` | один установленный движок, несколько игр |
| Слитый исполняемый файл | `MyGame.exe` | поставка одним файлом (плюс библиотеки) |

Файл `.katsa` — это обычный ZIP папки игры. Папки, архивы `.katsa`/`.zip` и слитые исполняемые файлы ведут себя
одинаково. Полезные флаги: `--scene <id or path>` запускает сцену открытого проекта напрямую (папка сцены также
запускается сама: `katsa <scene folder>`), `--shared <folder>` добавляет папку `shared://`, `--physics-jolt` /
`--physics-oimo` выбирают бэкенд 3D-физики, `--test-<name>` запускает набор тестов (см.
[тестирование](../development/testing.md)).

## Быстрый старт (запуск из исходников) { #quick-start-run-from-source }

1. Установите **Git**, **Python 3.10+** и **LuaJIT 2.1** (`luajit` в `PATH`; Windows: см. шаг 1 в
   [Windows](#windows)).
2. `git clone https://github.com/falterize/katsa-engine` и `cd katsa-engine`.
3. Получите нативные библиотеки для вашей платформы: соберите их (`python tools/native/build.py <platform>`, см.
   вашу платформу ниже) и добавьте SDL2 и OpenAL Soft.
4. `luajit tools/dev/katsa.lua .` открывает чёрное окно: движок не поставляет сцен. Клонируйте
   [katsa-engine-examples](https://github.com/falterize/katsa-engine-examples) рядом и запустите
   `luajit tools/dev/katsa.lua ../katsa-engine-examples`, чтобы увидеть меню сцен (см.
   [Проекты и сцены](../../book/projects.md)).

### Windows { #windows }

<details><summary>Windows: инструменты, библиотеки, запуск из исходников, сборка katsa.exe</summary><br>

Команды — для **PowerShell** в папке репозитория. PowerShell запускает программы из текущей папки только с
префиксом `.\`: `.\dist\katsa.exe`, а не `dist\katsa.exe`.

**1. Инструменты**

| Инструмент | Где | Проверка |
| --- | --- | --- |
| Git, Python 3.10+ | <https://git-scm.com>, <https://python.org> (или Microsoft Store) | `python --version` |
| llvm-mingw (компилятор C/C++) | <https://github.com/mstorsjo/llvm-mingw/releases>: `llvm-mingw-<date>-ucrt-x86_64.zip`, распакуйте, добавьте его папку `bin` в `PATH` | `x86_64-w64-mingw32-clang --version` |
| LuaJIT (`luajit.exe`, только для запуска из исходников) | соберите его ([шаг 5](#5-optional-build-katsaexe)) или возьмите любую сборку LuaJIT 2.1 для Windows | `luajit -v` |

**2. Сборка библиотек проекта**

```powershell
python tools\native\build.py windows
```

Результат в `build\native\windows\`: `katsa_native.dll`, `katsa_box2d.dll`, `katsa_net.dll` и
`katsa_threads.dll`. `katsa_video.dll` — встроенный декодер видео. DLL FFmpeg плагина `ffmpeg` здесь не
собирается: она живёт в плагине (`source/plugins/media/ffmpeg/native/`), как у ImGui. Предупреждение от `stb_vorbis`
безвредно. Чтобы пересобрать только некоторые, назовите их: `python tools\native\build.py windows net threads`
([справочник](#buildpy-reference)).

**3. Добавьте SDL2 и OpenAL Soft**

- SDL2: `SDL2-2.30.x-win32-x64.zip` с <https://github.com/libsdl-org/SDL/releases>, возьмите `SDL2.dll`.
- OpenAL Soft: zip с <https://openal-soft.org/#downloads>, возьмите `bin\Win64\soft_oal.dll`.

Положите оба файла в `lib\` в корне репозитория.

**4. Запуск из исходников**

```powershell
copy build\native\windows\*.dll lib\
luajit tools\dev\katsa.lua .
```

Теперь в `lib\` лежат шесть DLL: четыре из шага 2, `SDL2.dll` и `soft_oal.dll`.

<a id="5-optional-build-katsaexe"></a>

**5. Необязательно: сборка katsa.exe**

Хост линкует LuaJIT статически, поэтому ему нужна Windows-версия `libluajit`, собранная тем же компилятором.

1. Получите исходники LuaJIT: `git clone --branch v2.1 --depth 1 https://github.com/LuaJIT/LuaJIT C:\katsa-luajit\LuaJIT`.
2. Соберите статическую библиотеку. Для сборки LuaJIT нужен `make`, которого в llvm-mingw нет. Либо
   - в WSL (или на Linux) с llvm-mingw в `PATH` там; папка Windows `C:\katsa-luajit` внутри WSL — это
     `/mnt/c/katsa-luajit`:
     `make -C /mnt/c/katsa-luajit/LuaJIT HOST_CC=gcc CROSS=x86_64-w64-mingw32- TARGET_SYS=Windows BUILDMODE=static amalg`, либо
   - на Windows с `make` (например, `winget install ezwinports.make`):
     `make -C C:\katsa-luajit\LuaJIT CC=x86_64-w64-mingw32-clang BUILDMODE=static`
     (этот вариант сопровождающие не пробовали).

   Результат — `LuaJIT\src\libluajit.a`; `LuaJIT\src\luajit.exe` — рабочий `luajit` для шага 4.
3. Соберите хост:

   ```powershell
   $env:LUAJIT_WIN_LIB = "C:\katsa-luajit\LuaJIT\src\libluajit.a"
   $env:LUAJIT_WIN_INCLUDE = "C:\katsa-luajit\LuaJIT\src"
   python tools\native\build.py windows host
   ```

   Результат: `build\native\windows\katsa.exe`. Задайте `$env:KATSA_GUI = "1"` перед сборкой, чтобы получить
   исполняемый файл без окна консоли. Хост экспортирует C API LuaJIT (он нужен рабочим потокам Actor);
   `build.py` добавляет флаг линкера.
4. Превратите его в рантайм и запустите с ним репозиторий:

   ```powershell
   python tools\build\packageKatsa.py --runtime-only --host build\native\windows\katsa.exe --output dist\katsa.exe
   mkdir dist\lib -Force
   copy lib\*.dll dist\lib\
   .\dist\katsa.exe .
   ```

Имена папок могут содержать любые символы (например, кириллицу или японский): хост передаёт пути в Lua как
UTF-8, а DLL загружаются через Unicode API Windows.

</details>

### Linux { #linux }

<details><summary>Linux: пакеты, библиотеки, сборка хоста</summary><br>

1. Пакеты: `sudo apt install build-essential clang python3 git libsdl2-2.0-0 libopenal1`
   (Fedora: `sudo dnf install clang SDL2 openal-soft`). Добавьте `xvfb` для безголовых запусков тестов.
2. LuaJIT: `git clone --depth 1 --branch v2.1 https://github.com/LuaJIT/LuaJIT && make -C LuaJIT && sudo make -C LuaJIT install`
   (устанавливается в `/usr/local`; при `PREFIX=$HOME/lj` вместо этого экспортируйте `LUAJIT_PREFIX=$HOME/lj`).
3. Соберите всё, включая хост:

   ```sh
   export LUAJIT_PREFIX=/usr/local
   python3 tools/native/build.py linux
   ```

   Результат в `native/build/linux/`: четыре файла `.so` и хост `katsa`.
4. Запуск из исходников: `luajit tools/dev/katsa.lua .`
5. Запуск через хост: `python3 tools/build/packageKatsa.py --runtime-only --host native/build/linux/katsa --output dist/katsa`,
   скопируйте `native/build/linux/*.so` в `dist/lib/`, затем `dist/katsa .`.
6. Тесты: `tools/dev/runTests.sh --test-v108.7` или `xvfb-run -a luajit tools/dev/katsa.lua . --test-v108.7`
   без дисплея. После изменения `native/source/threads` запустите также `sh validation/native/threadsStress.sh`.

</details>

### macOS { #macos }

<details><summary>macOS: инструменты, библиотеки, подпись</summary><br>

Собирайте на Mac (Apple `clang`). Библиотеки **универсальные** (x86_64 + arm64); хост собирается для
архитектуры Mac, на котором идёт сборка.

1. `xcode-select --install`, затем `brew install python luajit sdl2 openal-soft git`.
2. `export LUAJIT_PREFIX=$(brew --prefix luajit)`, затем `python3 tools/native/build.py macos`.
   (`MACOSX_DEPLOYMENT_TARGET` по умолчанию 10.13. Если в Homebrew нет `libluajit-5.1.a`, соберите LuaJIT как в
   шагах для Linux с `MACOSX_DEPLOYMENT_TARGET=11.0 make`.)
3. Скопируйте системные библиотеки рядом с результатом:
   `cp $(brew --prefix sdl2)/lib/libSDL2.dylib native/build/macos/` и
   `cp $(brew --prefix openal-soft)/lib/libopenal.1.dylib native/build/macos/`.
4. Запуск из исходников: `luajit tools/dev/katsa.lua .`
5. Упакуйте, как в разделе [Упаковка игры](#packaging-a-game), с `--host native/build/macos/katsa`, положите
   файлы `.dylib` рядом (или в `lib/`, или в `Contents/Frameworks` бандла `.app`).
6. На Apple Silicon подпишите исполняемый файл после дописывания архива:
   `codesign --force --sign - dist/MyGame`. Без сертификата разработчика первый запуск требует
   правый клик > Открыть.

Сборка для macOS компилируется и тестируется модульными тестами workflow `native.yml`, но сопровождающие не
запускали её на реальном железе.

</details>

### Android { #android }

<details><summary>Android: SDK/NDK, prepare.py, Gradle, релиз</summary><br>

Шаблон проекта — папка `android/` (Gradle + SDL2). `libmain.so` — это хост (`native/source/host`); при старте он
копирует `assets/game.katsa` во внутреннее хранилище (только если файл изменился), запускает из него рантайм Lua
и пересылает stdout/stderr в logcat (`adb logcat -s katsa`).

1. Установите **Android Studio** (или инструменты командной строки), затем в *SDK Manager*: SDK Platform 34,
   *CMake 3.22.1* и **NDK r26+**. Задайте `ANDROID_HOME` (SDK) и `ANDROID_NDK_HOME` (например,
   `$ANDROID_HOME/ndk/26.3.11579264`). Требуется JDK 17.
2. На Linux или macOS с `git`, `make`, `gcc` и Python 3 (Windows: используйте WSL):
   `python3 android/prepare.py`. Он
   - клонирует SDL2 2.30.9, OpenAL Soft 1.23.1 и LuaJIT 2.1 в `android/deps/`,
   - кросс-собирает статический LuaJIT для каждого ABI,
   - запускает `tools/native/build.py android` и копирует библиотеки Katsa и `libjoltc.so` в
     `android/app/src/main/jniLibs/<abi>/`,
   - упаковывает игру и рантайм Lua в `android/app/src/main/assets/game.katsa`.

   `--abis arm64-v8a` собирает только для современных телефонов (быстрее); `--game <folder>` упаковывает вашу
   игру (по умолчанию — этот репозиторий). `armeabi-v7a` дополнительно требует `gcc -m32` на машине сборки.
3. Сборка: `cd android`, затем `./gradlew assembleDebug` (`gradlew.bat` на Windows) или откройте `android/` в
   Android Studio и нажмите Run. Первая сборка компилирует SDL2 и OpenAL Soft (несколько минут).
4. Установка: `adb install -r app/build/outputs/apk/debug/app-debug.apk`.
5. После изменения только файлов игры: `python3 android/prepare.py --skip-deps`, затем шаг 3.
   У движка нет собственных сцен: `--project ../katsa-engine-examples` упаковывает проект (его `conf.lua`,
   `game/`, `assets/`) вместе с движком, так что APK показывает меню примеров.
6. Релиз: задайте собственный `applicationId` в `android/app/build.gradle`, создайте хранилище ключей и
   `signingConfig`, затем `./gradlew bundleRelease` (Play Store) или `assembleRelease`.

**Windows без WSL**: единственному шагу, которому нужны `make`/`gcc`, — статический LuaJIT. Скачайте артефакт
`katsa-android-luajit` последнего запуска workflow `native`, распакуйте в `android/deps/luajit/` (чтобы
существовал `android/deps/luajit/arm64-v8a/lib/libluajit-5.1.a`), затем
`python android/prepare.py --abis arm64-v8a` и `android\gradlew.bat assembleDebug`.

Размер экрана и скорость: APK рендерит с высотой 720 px, а Android масштабирует на экран
(`<meta-data android:name="katsa.renderHeight">` в `AndroidManifest.xml`; `0` = нативное разрешение, чётче, но
медленнее на GPU среднего уровня). UI раскладывается примерно в 540 единицах высоты;
`KATSA_UI_SCALE=2 luajit tools/dev/katsa.lua .` показывает предпросмотр масштаба на десктопе. Jolt поставляется
только с бинарными файлами arm64 и arm, поэтому эмулятор x86_64 использует бэкенд Oimo для 3D-физики.

</details>

## Упаковка игры { #packaging-a-game }

Все платформы используют один упаковщик, `tools/build/packageKatsa.py`:

Для упаковки нужен Pillow: он собирает иконки платформ из одного PNG:
`pip install -r tools/build/requirements.txt`.

| Вывод | Команда |
| --- | --- |
| Архив игры (запуск `katsa Game.katsa`) | `python tools/build/packageKatsa.py --source <game folder> --output dist/Game.katsa` |
| Общий рантайм | `python tools/build/packageKatsa.py --runtime-only --host native/build/<platform>/katsa[.exe] --output dist/katsa[.exe]` |
| Один слитый файл (игра + рантайм) | `python tools/build/packageKatsa.py --source <game folder> --host native/build/<platform>/katsa[.exe] --output dist/Game[.exe]` |
| Весь репозиторий как игра | `python tools/build/packageProject.py --output dist --host native/build/<platform>/katsa[.exe]` (`--with-validation` добавляет тесты) |
| Модели `.blend`, конвертируемые при упаковке | добавьте `--convert-blend` (нужен Blender на машине сборки) |

Поставляйте исполняемый файл вместе с нативными библиотеками его платформы, рядом или в `lib/`.
`validation/`, `docs/`, `tools/` и `native/` никогда не упаковываются.

## Справочник build.py { #buildpy-reference }

<details><summary>Аргументы build.py и переменные окружения</summary><br>

```
python tools/native/build.py <target> [library ...]
```

| Аргумент | Значение |
| --- | --- |
| `<target>` | `windows`, `linux`, `macos` или `android` |
| без библиотеки | собрать все библиотеки; хост — только если задана его переменная LuaJIT |
| `katsa_native`, `katsa_box2d`, `katsa_net`, `katsa_threads`, `katsa_video`, `host` | собрать только их |
| `net`, `katsa_net.c`, `--katsa_net.c` | то же, что `katsa_net` (префикс и расширение необязательны) |
| имя исходного файла (`font.c`, `joint.cpp`, `lan.c`, `actor.c`) | библиотека, которой принадлежит этот файл |

| Переменная окружения | Для чего |
| --- | --- |
| `LUAJIT_WIN_LIB`, `LUAJIT_WIN_INCLUDE` | хост Windows: статическая `libluajit.a` и папка с `lua.h` |
| `LUAJIT_PREFIX` | хост Linux/macOS: установка LuaJIT с `lib/libluajit-5.1.a` |
| `KATSA_GUI=1` | хост Windows без окна консоли |
| `ANDROID_NDK_HOME` | сборки Android |
| `MACOSX_DEPLOYMENT_TARGET` | самая старая версия macOS (по умолчанию 10.13) |

Последняя выведенная строка перечисляет фактически собранные библиотеки; пропущенный хост говорит, какой
переменной не хватает. Вывод: `native/build/<target>/` (Android: `native/build/android/<abi>/`).

Структура исходников: в `native/source/` по одной папке на библиотеку (`native/`, `box2d/`, `net/`, `threads/`,
`host/`) и `common/export.h`. Каждая папка начинается с заголовка или комментария файла, перечисляющего её
файлы и соглашения (единицы, владение, потоки). Сторонний код остаётся в `vendor/`.

</details>

## Устранение неполадок { #troubleshooting }

<details><summary>Сообщения и исправления</summary><br>

| Сообщение или симптом | Причина и исправление |
| --- | --- |
| `Cannot load Katsa; tried: ...` | `katsa_native` отсутствует для этой платформы: соберите её (шаг 2) и положите в `lib/` |
| `Cannot load SDL2; tried: ...` | `SDL2.dll` / `libSDL2` отсутствует рядом с исполняемым файлом или в `lib/` |
| PowerShell: `The term 'dist\katsa.exe' is not recognized` или `module 'dist' could not be loaded` | запустите как `.\dist\katsa.exe` |
| `No game to run` | передайте игру: `katsa .` (папка), `katsa Game.katsa` или используйте слитый исполняемый файл |
| Сцены Actor показывают «main thread» | отсутствует `katsa_threads` либо `katsa.exe` собран до v108.7 (не экспортировал C API Lua): пересоберите оба |
| `Blender was not found` | модели `.blend` нужен Blender 3.6+ (или `KATSA_BLENDER=<path>`); поставляемые игры используют `--convert-blend` |
| `make: command not found` при сборке LuaJIT на Windows | см. [Windows, шаг 5](#5-optional-build-katsaexe): используйте WSL или установите `make` |
| Звука нет, но всё остальное работает | отсутствует OpenAL Soft; движок молча отключает звук вместо сбоя |
| Отчёты о сбоях | экран ошибки сохраняет `last-error.txt` и историю сбоев в папке сохранений (`%APPDATA%\Katsa\katsa-engine` на Windows); см. [консоль и логи](../development/console.md) |

</details>

## Состояние

Рантайм предоставляет весь API `katsa.*`, который использует движок: окно, ввод, файловая система (папки,
ZIP/`.katsa`, TAR, TAR.GZ, 7z), таймер, данные, математика, utf8, события, графика (OpenGL 3.3 / GLES 3.0
через SDL2), изображения, звук (WAV и Ogg Vorbis), аудио (OpenAL, тихий запасной вариант), физика и потоки.
Проверено сопровождающими: Linux (библиотеки, хост, упакованные исполняемые файлы, наборы тестов) и Windows
(библиотеки и `katsa.exe` на ПК владельца). Пока не проверено на реальном железе: macOS и сборка APK для Android.



### Имя, значок и свойства файла .exe

Блок `app` в `conf.lua` (см. `docs/book/conf.md`) определяет, что показывают Проводник, панель задач и
Диспетчер задач. После сборки `katsa.exe` слейте его с проектом; упаковщик сначала записывает значок и сведения
о версии в исполняемый файл (чистый Python, без Windows SDK):

```powershell
python tools\build\packageProject.py --output dist --host build\host\windows\katsa.exe --platform windows
```

Файл называется по `app.assemblyName` (иначе `identity`; `--name` переопределяет), значок — `app.icon` (иначе
значок движка; `--icon` переопределяет), а `dist\<name>.ico` записывается рядом. Те же флаги с
`--platform linux` или `--platform macos` пишут файл `.desktop` или бандл `.app`. Свойства внутри исполняемого
файла фиксируются при его сборке; работающая игра по-прежнему может менять значок и заголовок окна
(`katsa.app.setIcon`, `katsa.app.setTitle`).
