# Install and run

From nothing to a window on screen.

**You will learn**

- what to install,
- how to run the engine from source,
- how to check that it works.

## What you need

- **Git** and **Python 3.10 or newer**,
- **LuaJIT 2.1** (`luajit` on your `PATH`),
- a C compiler to build the native libraries: llvm-mingw on Windows, clang or gcc on Linux, the Xcode command line tools on macOS,
- SDL2 and OpenAL Soft (the package manager on Linux and macOS, two DLLs in `lib\` on Windows).

## Steps

```text
git clone https://github.com/falterize/katsa-engine
cd katsa-engine
python tools/native/build.py linux          # or windows, macos
luajit tools/dev/katsa.lua .
```

The last command opens a black window and prints a message: the engine ships no scenes, so there is nothing to run yet. That is the expected result and it proves the runtime starts.

Every platform has its own details (where the DLLs go, how to build the Windows host, Android): they are in [Running and building Katsa](../platforms/01-running-and-packaging.md).

## Check it with a project

Create a project and open it:

```text
python tools/project/createProject.py ../my-game --name my-game
luajit tools/dev/katsa.lua ../my-game
```

You see a capsule you can walk and jump with: WASD or the left stick moves, the mouse or the right stick looks, Space or A jumps, and on a phone a stick and a Jump button appear. This is what the first tutorial starts from.

## If something fails

- **"luajit not found"**: install LuaJIT 2.1 and open a new terminal.
- **A native library is missing**: run the build step again and check that the files are in `lib/` (or `native/build/<platform>/` when you run from the engine folder).
- **"The native library ... is older than this engine needs"** (or "cannot resolve symbol" in an older engine): the engine code was updated but the native libraries were not. Build them again after every update that changes `native/`, or take the `katsa-native-<platform>` artifact of the `native` workflow run of the same commit.
- **A black window and nothing else**: correct for `.`; give it a project or scene folder.

!!! info "Real hardware"
    A window needs a graphics driver with OpenGL 3.3 (OpenGL ES 3.0 on mobile). The engine's tests run on software OpenGL; your graphics card is the part only you can check.

**Next:** [Your project's files](project-layout.md).
