# Windows: transparency and extra OS windows

## Transparent main window

The framebuffer always has destination alpha (set `transparent = false` in the first window flags
to drop it). Turn transparency on at any time and clear the frame with alpha 0:

```lua
katsa.window.setTransparent(true)               -- Windows: DWM blends with the desktop
katsa.window.setBorderless(true)                -- overlay look, no title bar
katsa.window.setAlwaysOnTop(true)
katsa.window.setOpacity(0.8)                    -- the whole window, 0..1, independent of the above
-- in a scene: scene.clearColor = { 0, 0, 0, 0 } on a camera-free scene, or
-- katsa.graphics.setBackgroundColor(0, 0, 0, 0) in a plain katsa program
```

`setTransparent` is the GLFW technique on Windows (`DwmEnableBlurBehindWindow` with an empty blur
region); macOS and Linux compositors use the framebuffer alpha without help. It needs a compositor
and cannot be verified in the development sandbox: confirm on the target system. If nothing shows,
`setOpacity` (the whole window) always works.

## Size, borders, fullscreen (Godot's DisplayServer names)

| Call | Meaning |
| --- | --- |
| `setSize(w, h)`, `getSize()` | Window size in **pixels** |
| `getMinimumSize()`, `setMode(w, h, { minwidth, minheight })` | Minimum size |
| `setBorderless(b)`, `isBorderless()` | Hide / show the title bar and frame |
| `setResizable(b)`, `isResizable()` | Resizing by the user |
| `setFullscreen(false / true / 'exclusive')`, `isFullscreen()`, `getFullscreen()` (false / 'desktop' / 'exclusive'), `toggleFullscreen()` | Fullscreen |
| `setAlwaysOnTop(b)`, `center()`, `setPosition(x, y)`, `getPosition()` | Placement |
| `setBounds(x, y, w, h)`, `getBounds()` | Position and size in one operation. Use it instead of `setPosition` + `setSize` when both change every frame: on Windows each of those calls re-applies the z-order and leaves the window half-changed in between, which flickers and makes the taskbar come and go |

**F11** (and Alt+Enter) toggles fullscreen in every scene; remove the check in
`source/engine/scenes/startup/bootstrap.lua` (`katsa.keypressed`) to disable it, or call
`katsa.window.toggleFullscreen()` from your own key handler.

While the user holds the title bar or an edge, Windows and macOS stop the normal frame loop. The
engine keeps updating and drawing from SDL's event watch during that time (at most one frame
per 8 ms, and only while the OS loop is running), so the game does not freeze. Extra windows made
by `window:draw` are redrawn in those frames too.

## One kind of window

The main window and every window made by `katsa.window.create` are the same kind of object:
`katsa.window.get('main')` and `katsa.window.get(id)` have the same methods, so nothing a window can
do is reserved for the main one. A function of `katsa.window` that is about one window (`setBounds`,
`setTitle`, `setIcon`, `setFullscreen`, `hasFocus`, `showMessageBox`, `fileDialogShow`,
`requestAttention`, `minimize`, `focus`, `setOwned`, `setVisible`...) is a method of every window
automatically; the plain call acts on the **current** window.

- `katsa.window.current()` is the window the calls are aimed at: the main window by default, a
  window while its events, its scene or `window:call(fn)` / `katsa.window.with(id, fn)` run. A scene
  in another window therefore calls `katsa.window.setTitle(...)` and means its own window.
- `window:runScene(source, options)` runs a scene in any window, the main one included (there it
  switches the program's scene). It returns the window's host (`getScene()`, `isOpen()`, `close()`,
  `handle(name, ...)`); `window:getHost()` returns it later.
- Events of every window reach its scenes through one table (`source/engine/scenes/startup/windowHost.lua`):
  pointer, touch, wheel, keyboard (F11 and Alt+Enter toggle that window's fullscreen), text, resize,
  focus, visibility, dropped files and close requests. Controller events go to the window that has
  the focus.
- Closing a window is a request: the scene's `quit` may return `true` to refuse, exactly as for
  the main window. `mainWindow:close()` quits the program.
- Real differences remain only where the system has them: one window waits for vertical sync (the
  others present at once), and a phone has one window.

## More windows

```lua
local window = katsa.window.create(260, 170, { title = 'Tool', x = 100, y = 100, alwaysontop = true })
window:setPosition(300, 200)
window:draw(function()
    katsa.graphics.clear(0.1, 0.1, 0.15, 1)
    katsa.graphics.print('Hello', 10, 10)
end)
if window:isCloseRequested() then window:close() end
```

By default a new window is **owned by the main window**: it stays above it and minimises with it,
but never fights the other windows for the top of the z-order (several `alwaysontop` windows that
overlap flicker over each other). Pass `alwaysontop = true` for a topmost window, or
`owner = false` for a completely independent one. Every window shares the main window's OpenGL
context (so textures, canvases and shaders work everywhere) and its pixel format. `window:draw(fn)`
makes the window current, runs `fn`, presents it and returns to the main window; graphics state is
saved and restored, and an error inside `fn` is rethrown after the main window is restored. Call it
from `update` or `draw` of the main scene, never while a Canvas is active. Secondary windows present
without waiting for vertical sync; the main loop paces the frame.

**Cost.** Moving, resizing and presenting an OS window is a few milliseconds on Windows. Refresh
several windows in turns (one per frame, round robin, as `windowsLab` does), skip `setPosition`
when the position did not change, and prefer `runScene` below, which already limits itself to
`fps` frames per second.

| Call | Meaning |
| --- | --- |
| `katsa.window.create(w, h, flags)` | flags: `id title x y resizable borderless alwaysontop owner hidden opacity fullscreen minwidth minheight` |
| `katsa.window.get(id)`, `katsa.window.getIds()`, `window:getId()`, `katsa.window.with(id, fn)` | Windows by id (below) |
| `setBounds(x, y, w, h)`, `getBounds()` | Position and size in one operation, as for the main window |
| `window:draw(fn)` | Render into the window and present |
| `setPosition(x, y)`, `getPosition()`, `center()` | Raw pixel position on the desktop |
| `setSize(w, h)`, `getSize()`, `setMinimumSize`, `getMinimumSize` | Raw pixel size |
| `setBorderless(b)`, `isBorderless()` | Title bar and frame |
| `setResizable(b)`, `isResizable()` | User resizing |
| `setFullscreen(false/true/'exclusive')`, `isFullscreen()`, `getFullscreen()`, `toggleFullscreen()` | Per-window fullscreen |
| `setAlwaysOnTop(b)`, `minimize()`, `maximize()`, `restore()`, `focus()`, `isFocused()`, `getDisplay()` | Window state |
| `setTitle`, `setOpacity`, `getOpacity`, `setVisible` | Window properties |
| `setListener(fn)` | `fn(name, ...)` gets the events of that window under the names of the katsa callbacks (`close`, `focus`, `visible`, `resize`, `mousemoved`, `mousepressed`, `touchpressed`, `wheelmoved`, `keypressed`, `textinput`, `filedropped`...), with the platform aimed at it |
| `isCloseRequested()`, `close()`, `isOpen()` | Closing the button only requests; call `close()` |
| `window:runScene(source, options)`, `window:getHost()` | A whole scene in the window (below); every window has it |

Desktop geometry for placing windows anywhere on the screen: `katsa.window.getDesktopSize()`,
`getDisplayCount()` and `getDisplayBounds(index)` (x, y, width, height). Windows may be resized
and moved at any time; a program that imitates a pop-up or a "virus" window that follows the
player, jumps around the desktop or grows can simply call `setPosition` / `setSize` every frame
(see the cost note above).

## A scene in a program of its own

`katsa.process.openScene(source, { width, height, x, y, title, borderless })` starts another copy
of the program on a scene (see [Starting programs](platform.md#starting-programs)). Choose it when
the second window is a tool or a separate game: it shares nothing with the main program, so it
cannot slow or crash it. Choose `window:runScene` when the scene must live inside the program
(shared GL context and resources, the window closes with the main one, it stays above it).

## Windows by id

Give a window an `id` (a string, a number or any other value) and control it from anywhere
without keeping the object:

```lua
katsa.window.create(260, 170, { id = 'tools', title = 'Tools' })
katsa.window.create(180, 120, { id = 7 })

katsa.window.get('tools'):setBounds(300, 200, 260, 170)   -- move and resize in one call
katsa.window.get(7):setTitle('Seven')
katsa.window.get('main'):setBounds(0, 0, 1280, 720)       -- the main window answers the same calls
local x, y, w, h = katsa.window.get():getBounds()          -- no id is the main window
```

Changing calls return the window, so they chain, and a getter can end the chain:

```lua
print(katsa.window.get('tools')
    :setBounds(300, 200, 260, 170)
    :setTitle('Seven')
    :getBounds())          --> 300  200  260  170
```

This holds for every `set...` method, `center`, `minimize`, `maximize`, `restore` and `focus`, on
extra windows and on `get('main')`. A method that reports a result (`setFullscreen`,
`setAlwaysOnTop`, `setOwned`) returns the window first and the result second.

To work with one window for a while without repeating `get`, aim the plain `katsa.window.*`
calls at it for the length of a function:

```lua
katsa.window.with('tools', function()
    katsa.window.setBounds(300, 200, 260, 170)
    katsa.window.setTitle('Tools')
end)
```

The calls are aimed back afterwards (also when `fn` fails), so engine code that expects the main
window never sees the switch. The same aiming already happens inside `window:draw(fn)` and in a
scene that runs in its own window.

`get` returns nil for an unknown or closed id; an id that is already used is refused by `create`
(it returns nil and a message), and `'main'` is the main window's id. A closed window frees its
id. `katsa.window.getIds()` lists the open ones, `'main'` first. `setBounds` sends nothing to the
system when the rectangle is already the current one.

## A scene in its own window

```lua
local window = katsa.window.create(640, 400, { title = 'Mini game', resizable = true })
local second = window:runScene('platformer', { fps = 60 })
-- second:getScene(), second:isOpen(), second:close()
```

`runScene` gives the window its own scene manager, world, renderer, UI and input, so a full second
scene (any scene id, folder or package that works as the main scene) runs beside the main one:
every node type works, the window's pointer, touch, wheel, keyboard, text and controller events
reach that scene exactly as in the main window, it is re-fitted when the window is resized, told
when the window loses focus or is hidden, and closing the window (or `second:close()`) releases the
scene. Options: `fps` (refresh ceiling, default 60), `clearColor`, `onClose(host)` (return `false`
to keep the window open when the user presses its close button; a scene's own `quit` may refuse too). All scenes share the GL context,
so assets are loaded once per scene manager but textures and shaders are compatible. Closing the
main scene's window quits the application and closes every window scene.

The example scene `windowsLab` flies three windows around the main one (`T` toggles main window
opacity, `B` the title bar, `R` resizes the windows, `M` opens a mini game in a window, `Space`
pauses).


## Talking between windows, parents, modal windows

```lua
local tools = katsa.window.create(300, 400, { id = 'tools', title = 'Tools', parent = 'main', modal = false })
tools:on('color', function(r, g, b) print('picked', r, g, b) end) -- runs inside `tools`
katsa.window.get('main'):send('color', 1, 0, 0)  -- queued, delivered at the start of the next update
katsa.window.broadcast('theme', 'dark')           -- every window's handlers
```

- **Messages** (`window:send(name, ...)`, `window:on(name, fn)`, `katsa.window.broadcast(name, ...)`): queued per window and delivered from `katsa.update` (`katsa.window.flushMessages()`), in order, with `katsa.window.current()` aimed at the receiver. A message nobody listens for is dropped. Handlers get plain Lua values; nothing is copied, so send small values or tables you own.
- **Parent and children**: `create(..., { parent = idOrWindow })`, `window:setParent(window)`, `getParent()`, `getChildren()`. A window without a parent belongs to the main window. Closing a parent closes its children; a window cannot take its own descendant as parent.
- **Modal**: `{ modal = true }` or `window:setModal(true)` blocks input of the parent (and its other ancestors) until the modal window closes. `isBlocked()` tells; blocked windows still draw and update, they only stop receiving pointer, keyboard, touch and text events.
- **quitOnClose**: `{ quitonclose = true }` / `setQuitOnClose(true)` ends the program when that window closes (the close request still goes through the scene's `quit` veto). It is on by default for `main` and can be switched off there: closing the main window then only hides it, and the program ends when a window with the flag closes or the last visible window goes away. `setQuitOnClose(nil)` restores the default.
- `katsa.window.getCapabilities()` reports `multipleWindows`, `positioning`, `alwaysOnTop`, `transparency` and `videoDriver` (false on phones or Wayland where a system cannot do it). `window:moveToDisplay(index)` puts a window on another display, centred.
- `katsa.scene.open(source, { width, height, title, id, parent, modal })` creates a window and runs a scene in it in one call (a second name of `create` + `runScene`).

- **Scene errors**: a scene that throws in another window leaves the window open with its report (Ctrl+C or a click copies it; close the window to dismiss). Pass `onError = function(host, message) return false end` to `runScene` to close it instead. A scene that answers `canReuseWindowFrame()` true is not redrawn until the window changes.

## The Window node

`Window` (`source/engine/nodes/core/windowNode.lua`) is an OS window as a node, for scenes that author their windows in the scene tree and the inspector instead of calling `katsa.window.create` in code.

```lua
local tools = world:create('Window', { title = 'Tools', width = 320, height = 480, scene = 'toolsPanel', parentWindow = main })
tools.closed:connect(function() print('tools closed') end)
tools.title = 'Tools (2)'          -- applied on the next update
tools.open = false                 -- closes the window; true opens it again
```

| Property | Meaning |
| --- | --- |
| `open` | The window exists while this is true; closing it with its title bar turns it off. |
| `enabled` | As for UI elements: off **freezes** the window. Its scene is not updated or drawn and gets no input, it keeps its last frame and costs nothing (a close request still works). |
| `visible` | Off **hides** the window; its scene keeps running (and is not drawn while hidden). |
| `title`, `width`, `height` | Title bar text; client size in window units (follows the window when the player resizes it). |
| `centered`, `x`, `y`, `display` | Placement: middle of the display, or `x`/`y` in desktop pixels (shown only when not centered); which display. |
| `resizable`, `borderless`, `alwaysOnTop`, `fullscreen`, `opacity`, `minWidth`, `minHeight`, `visible` | The matching window settings. |
| `parentWindow` (a `Window` node), `modal`, `quitOnClose` | Window nesting, as in the window system. |
| `windowId` | Id for `katsa.window.get(id)` and messages; empty = the node name (a duplicate name gets no id). |
| `contentWidth`, `contentHeight`, `contentMode`, `contentAspect`, `contentScaleMode`, `contentFactor`, `contentFilter`, `contentLayoutScale`, `contentDisplayScale` | Content scaling (below). |
| `uiScale` | Extra scale of the UI inside the window, on top of the scale of the display it is on (each window follows its own display, also after it moves to another one). |
| `scene`, `fps`, `console` | A scene id or package to run in the window (changing it reopens the window), the most frames per second the window draws, a system console for it. |
| `clearColor` | Background of a window without `scene`. |
| `focused` (read only) | Whether the window has input focus. |

Signals: `opened(window)`, `closed`, `resized(w, h)`, `focusChanged`, `visibilityChanged`, `closeRequested` (when connected, the close button only raises it; set `open = false` to close), `draw(window)` for a window without `scene` (the window is the render target: use `katsa.graphics`), and every window event under the katsa callback's name (`mousepressed`, `keypressed`, `textinput`, ...). Methods: `getWindow()` (the `katsa.window` object, nil while closed), `getHost()` (the scene host).

**Why a node.** A window then behaves like everything else in the scene: it is authored once in the scene file and shows its properties in the inspector with hints; it is created and closed with its scene (destroying the node closes the window and its scene, so no window is left behind when a scene is switched or released); its properties can be scripted or animated and are read back when the player changes them (resize, close), so what the node says is what the window is; a nested `parentWindow` reference is a normal node reference that the editor checks and resolves; and several windows are several siblings with ordinary names and clones instead of ids kept in a script. The runtime API (`katsa.window`, `runScene`, `katsa.scene.open`) stays the way for windows made from code; the node drives the same calls, so both can be mixed. Properties are applied from the node's update, so a node in a world that is not updated opens no window. Code can change the window too (`katsa.window` calls, the player moving or resizing it): the node reads those changes back, so what it says is what the window is.

### A UI inside the window

A Window node without `scene` has a UI of its own, so a window can be built from widgets in the scene tree, no separate scene needed:

```lua
local tools = world:create('Window', { title = 'Tools', width = 260, height = 320 })
local panel = world:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.1, 0.12, 0.16 } }, tools)
local button = world:create('Frame', { position = { 0, 12, 0, 12 }, size = { 0, 120, 0, 36 } }, panel)
button.click:connect(function() print('clicked in the Tools window') end)
```

- The node owns a `World2D` child named `UI` (`tools.ui`, its `content` is the HUD group). Widgets created with the **node as parent** go into it (`world:create(widget, props, tools)` works like `world:create(widget, props, tools.ui.content)`), so in the Explorer they sit below the window: `Window > UI > HUD > ...`.
- The UI is drawn into this window only (never into the main window), at scale 1 with the window's size as its layout size. It is redrawn only when something changed (or when a `draw` signal is connected), so an idle window costs no drawing.
- Pointer, touch, wheel and text input reach the widgets as in a scene's UI (press captures until release, scroll frames take drags, hover enters and leaves, TextBox focus works). A modal window above blocks the input as for any window.
- `enabled = false` freezes the UI with the window (not updated, not drawn, no input); `visible = false` hides it.
- A node with `scene` has no UI: the scene fills the window.

### Windows in the Explorer

The Workspace's Explorer shows the windows above the scene, nested by parent window, so the main window is no different from the others:

```
▾ Main window          Window
  ▾ windowsLab         Scene
    ▾ Root ...
  ▾ Tools              Window
    ▾ toolsPanel       Scene
    ▾ Color picker     Window   (child of Tools)
      ▾ picker         Scene
```

The rows are only a view made from the window registry (`editor/tree/windowRows.lua`; a window's row is a Window node made by `Window.view(window)`, which shows and edits an existing window and never opens or closes it). Selecting a window opens the Window node's properties; the main window hides `open`, `enabled`, `parentWindow`, `modal` and the scene settings. A window made by a Window node in a world appears in this tree once, under its parent.

## Messages between programs

```lua
-- host
local child = katsa.process.openScene('viewer', { channel = 'viewer' })
child.channel:on('ready', function() child.channel:send('load', 'level1.xml') end)
-- child (the started program)
local channel = katsa.process.getChannel()
channel:on('load', function(path) openLevel(path) end)
channel:send('ready')
```

`send(name, ...)` takes numbers, strings, booleans and plain tables; `on(name, fn)` handlers run from `katsa.update` (at most 50 ms late). It needs only the save directory (JSON lines in `ipc/<name>.host` and `.child`), so it works the same on Windows, Linux and macOS and survives the other side starting later. Window-to-window messages inside one program use `window:send/on`.

## One console per window

With `console = true` in the project's `conf.lua` (or the scene's), every window that runs a scene gets a system console of its own: a terminal titled `Console - <window title>` (PowerShell on Windows, a terminal emulator on Linux) that follows only that window's log and closes with the window. The main window uses the process's console (the engine asks Windows for one when the program started without it). Log entries remember their window (`entry.window`); the F1 console inside a window shows only that window's entries, with a `Window` / `All win.` button to switch. Phones, tests, smoke runs and `--server` never open them. Code: `source/engine/debug/console/windowConsole.lua`.

## Message boxes and quit blocking

```lua
katsa.window.showMessageBox('Saved', 'The level was saved.')                  -- info, returns true
katsa.window.showMessageBox('Oops', 'Disk is full.', 'error')
local choice = katsa.window.showMessageBox('Quit', 'Save before leaving?',
    { 'Save', 'Discard', 'Cancel' }, 'warning', true, 1, 3)                    -- 1, 2 or 3 (nil if closed)
```

`type` is `'info'` (default), `'warning'` or `'error'`; `attach` (default true) ties the box to the main window; `enter` and `escape` are the button indexes Return and Escape press. The program waits while the box is open and the wait is not counted as a frame.

To stop the program from closing (the close button, `katsa.event.quit()`), return `true` from the scene's `quit`:

```lua
function scene:quit()
    local choice = katsa.window.showMessageBox('Quit', 'Really leave?', { 'Yes', 'No' }, 'warning', true, 2, 2)
    return choice ~= 1 -- true keeps the program running
end
```

Nothing is released while a scene refuses. Only the top scene is asked.

## File dialogs, text prompts, attention, notifications

Names and parameters follow Godot's DisplayServer; indexes are 1-based like the rest of Lua. All calls wait for the player.

```lua
-- Godot: file_dialog_show. Modes: 'openFile', 'openFiles', 'openDir', 'openAny' (a file here), 'saveFile'.
katsa.window.fileDialogShow('Open image', '', '', false, 'openFiles', { '*.png, *.jpg ; Images' },
    function(ok, paths, filterIndex) if ok then print(paths[1]) end end)

-- Godot: dialog_input_text. Returns the text too; nil when cancelled.
local name = katsa.window.dialogInputText('Name', 'Name your save', 'Slot 1')

-- Godot: dialog_show. The callback gets the number of the pressed button.
katsa.window.dialogShow('Quit', 'Save first?', { 'Save', 'Discard', 'Cancel' }, function(index) end)

katsa.window.requestAttention()   -- the taskbar button flashes until the window is focused
katsa.window.cancelAttention()
```

Without a native dialog (a phone; Linux without zenity or kdialog) the calls return nil and a reason.  On failure the second result is the reason (`paths, reason`).

```lua
if katsa.notification.requestPermission() then      -- Android 13+ asks once; true elsewhere
    katsa.notification.show('Done', 'Export finished', { type = 'info', id = 1 })
end
```

Windows shows a balloon in the notification area (its icon is removed when the program quits or the next notification replaces it), Linux needs `notify-send`, macOS uses the notification centre. Android posts to the status bar; the player has to allow it in the system dialog the first time (`requestPermission`, then ask `hasPermission` later).

## Content size and scaling

Every window, the main one included, can draw its game in a size of its own and show it in a window of any size, with the settings of Godot's `Window.content_scale_*`:

```lua
katsa.window.get('main'):setContentScale({
    width = 256, height = 320,   -- the base size the game is made for
    mode = 'Viewport',           -- 'Disabled' | 'CanvasItems' | 'Viewport'
    aspect = 'Keep',             -- 'Ignore' | 'Keep' | 'KeepWidth' | 'KeepHeight' | 'Expand'
    scaleMode = 'Integer',       -- 'Fractional' | 'Integer'
    factor = 1,                  -- zoom
    filter = 'Nearest',          -- 'Nearest' | 'Linear'
})
```

In `conf.lua`: `t.window.content = { width = 256, height = 320, mode = 'Viewport', aspect = 'Keep', scaleMode = 'Integer' }`. The `Window` node has the same settings as properties.

| Setting | Meaning |
| --- | --- |
| `mode = 'Disabled'` | No stretching. `factor = 2` makes every unit 2x2 pixels. |
| `mode = 'CanvasItems'` | The base size is stretched over the window and drawn at the window's own resolution (sharp text and 2D). |
| `mode = 'Viewport'` | The game is drawn at the base size and that picture is scaled into the window; pixel art keeps its pixels (use `Integer` and `Nearest`). |
| `aspect` | `Ignore` fills the window and may distort, `Keep` keeps the base size with black bars, `KeepWidth`/`KeepHeight` keep one side and show more of the other, `Expand` grows both. |
| `scaleMode` | `Integer` rounds the scale down (never below 1 unless the window is smaller than the base size) so every pixel has one size. |
| `factor` | Zooms the content: the game sees a size divided by it. |
| `displayScale` | `true` keeps the display's UI scale (Windows display scaling) for the game's layout, as in an ordinary window; `false` (default) makes the game's units its own. `setOverscan` sets it. |
| `layoutScale` | Multiplies the scale of the game's UI layout (default 1): the UI is laid out in size / `layoutScale` units, so a coarse picture of a full-size layout uses 1 / pixelation. It is not the Window node's `uiScale`, which makes the UI of a window larger or smaller on screen. |

What the game sees is the content size: `katsa.graphics.getDimensions()`, canvases created at the window's density, the pointer, touch and motion, `katsa.mouse.getPosition/setPosition`, resize events and screenshots-of-the-canvas all use it (a 1920x1080 window with a 256x320 `keep` content: the game sees 256x320 and a click on the picture arrives in those coordinates). `window:getSize()` stays the real window size and `window:getContentSize()` is the game's. `window:getContentLayout()` returns the geometry (`lw, lh` game size, `rx, ry, rw, rh` where the picture is, `sx, sy` pixels per unit) or nil when nothing is scaled; `katsa.graphics.getRootCanvas()` is the canvas a scaled window draws into.

The geometry lives in `source/katsa/platform/contentScale.lua` (no GL), the drawing in `graphics/gl/frame.lua` (`presentRoot`) and `graphics/canvas.lua` (the root framebuffer). The UI scale of the display (`Display.uiScale`) is 1 in a window with scaled content.

<!-- book:nav -->
---
**Katsa book** · chapter 13, Notes and limits · page 2 of 7

[← katsa runtime layer](platform.md) · [Contents](../../book/README.md) · [Public libraries →](../development/libraries.md)
<!-- /book:nav -->
