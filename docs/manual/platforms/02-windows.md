# Windows and windows

Running on Windows and controlling the game window.

**You will learn**

- starting a build on Windows,
- the window API,
- the `Window` node.

## On Windows

Run the packaged game from PowerShell with `.\dist\katsa.exe` or double-click the fused executable. The native libraries are built with llvm-mingw (`python tools/native/build.py windows`). The save folder is under `%APPDATA%\Katsa\katsa-engine`. F11 or Alt+Enter toggles fullscreen.

## The window API

```lua
-- fragment
katsa.window.setTitle('My game')
katsa.window.setSize(1280, 720)
katsa.window.setFullscreen(true)
katsa.window.setBorderless(true)
katsa.window.setAlwaysOnTop(true)
katsa.window.setTransparent(true)     -- needs a borderless window created transparent
katsa.window.setOpacity(0.9)
```

Transparency and borderless windows work on desktop platforms and are what overlays and widgets use. Message boxes and file dialogs are in `katsa.window` too (`showMessageBox`, `openFileDialog`).

## The Window node

A scene can open more windows. A `Window` node has `title`, `size`, `position`, `resizable`, `borderless` and `visible`; its signals are `opened`, `closed`, `resized`, `focusChanged`, `visibilityChanged`, `closeRequested` and `draw`. Children of the node are drawn into that window. Each window has its own console (F1) and Stats.

!!! info "Real hardware"
    Window, DPI and fullscreen behaviour differ by operating system and monitor, so check them on the machines you target.

**Next:** [Android](03-android.md).
