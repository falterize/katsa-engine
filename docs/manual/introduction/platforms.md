# Platforms

Where Katsa runs and how much of it has been checked.

**You will learn**

- the supported platforms,
- which parts are verified automatically and which by hand.

## Supported

| Platform | How you run a game | Notes |
| --- | --- | --- |
| Windows | `katsa.exe` or `luajit tools/dev/katsa.lua` | Native libraries built with llvm-mingw; SDL2 and OpenAL Soft DLLs in `lib\` |
| Linux | the same | SDL2 and OpenAL Soft from the package manager |
| macOS | the same | Xcode command line tools for the native libraries |
| Android | an APK built from the host | Touch input is built in (touch and pointer events, touch scrolling); on-screen controls with a movable joystick come with the example project |

Steps for each platform are in [Running and building Katsa](../platforms/01-running-and-packaging.md).

## What is checked, and how

- The automated test suites run on **Linux with software OpenGL** (Mesa llvmpipe, no graphics card). They check the logic, the shaders, and rendered images.
- They do **not** measure real graphics-card speed, window and display-scaling behaviour, audio output, the Windows `.exe` or Android. The maintainers check these by hand.
- If a page of this manual says "Real hardware", the statement can only be confirmed on a device.

The 3D physics backend is chosen at start: Jolt when its library is present, otherwise Oimo; force one with `--physics-jolt` or `--physics-oimo`.

**Next:** [Words used in this manual](glossary.md).
