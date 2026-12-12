# katsa.window

Low-level API `katsa.window`.

## `broadcast`

Source: source/katsa/core/window/registry.lua:131

    function Window.broadcast(name, ...)

Sends a message to every window except the current one (see window:send).

## `cancelAttention`

Source: source/katsa/core/window/init.lua:225

    function Window.cancelAttention()

NO COMMENT

## `center`

Source: source/katsa/core/window/init.lua:457

    function Window.center()

NO COMMENT

## `close`

Source: source/katsa/core/window/init.lua:466

    function Window.close()

NO COMMENT

## `create`

Source: source/katsa/core/window/registry.lua:44

    function Window.create(width, height, flags)

Creates another window on the same graphics context. flags: title, x, y, resizable,
borderless, alwaysontop, hidden, opacity, fullscreen, minwidth/minheight, owner (default
true: the window stays above the main window without being topmost), id (see `get`), parent
(a window or id: the window stays above it and closes with it), modal (blocks input to the
parent), quitonclose (the program quits when the user closes it). Returns the window, which
has every method of the main window, or nil and a message.

## `current`

Source: source/katsa/core/window/registry.lua:89

    function Window.current()

The window the calls are aimed at: the one whose callback is running, the one `with` or
`window:call` named, otherwise the main window.

## `deliver`

Source: source/katsa/core/window/registry.lua:149

    function Window.deliver(id, event)

Hands an event of another window (see Platform:translateFor) to that window: its listener
gets `listener(name, ...)` with the platform aimed at the window. Called by the frame loop.

## `dialogInputText`

Source: source/katsa/core/window/dialogs.lua:27

    local function dialogInputText(title, description, existingText, callback, password)

Godot's DisplayServer.dialog_input_text: asks for a line of text in a system dialog. Answers
through `callback(text)` and returns the text; nil when cancelled or unavailable.

## `dialogShow`

Source: source/katsa/core/window/dialogs.lua:55

    function Window.dialogShow(...)

NO COMMENT

## `fileDialogShow`

Source: source/katsa/core/window/dialogs.lua:9

    local function fileDialogShow(title, directory, filename, showHidden, mode, filters, callback)

Godot's DisplayServer.file_dialog_show: a native file dialog that answers through `callback(ok,
paths, filterIndex)`. `mode` is 'openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile';
`filters` are Godot strings such as '*.png, *.jpg ; Images'. The call blocks until the dialog
closes; the callback is optional, the paths (a list, empty when cancelled) are also returned.

## `flushMessages`

Source: source/katsa/core/window/registry.lua:141

    function Window.flushMessages()

Delivers the queued window messages; the frame loop calls it before the scenes update.

## `focus`

Source: source/katsa/core/window/init.lua:134

    function Window.focus()

Brings the window to the front and gives it the keyboard focus.

## `fromPixels`

Source: source/katsa/core/window/init.lua:274

    function Window.fromPixels(x, y)

NO COMMENT

## `get`

Source: source/katsa/core/window/registry.lua:75

    function Window.get(id)

The window with this id: the id given in `create` flags (a string, number or any other
value), or 'main' (the default) for the main window. The returned object has the same methods
for both (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Returns
nil for an unknown or closed window.

## `getBounds`

Source: source/katsa/core/window/init.lua:449

    function Window.getBounds()

NO COMMENT

## `getCapabilities`

Source: source/katsa/core/window/init.lua:282

    function Window.getCapabilities()

What this system can do with windows, so a program can choose another way instead of failing:
multipleWindows (false on phones), positioning (false on Wayland, which does not let a program
place windows), alwaysOnTop, transparency.

## `getContentLayout`

Source: source/katsa/core/window/init.lua:265

    function Window.getContentLayout()

The geometry of the scaled content (see contentScale.lua `layout`), nil when it is not scaled.

## `getContentScale`

Source: source/katsa/core/window/init.lua:255

    function Window.getContentScale()

NO COMMENT

## `getContentSize`

Source: source/katsa/core/window/init.lua:260

    function Window.getContentSize()

The size the game sees (the window size when the content is not scaled).

## `getDPIScale`

Source: source/katsa/core/window/init.lua:233

    function Window.getDPIScale()

NO COMMENT

## `getDesktopSize`

Source: source/katsa/core/window/init.lua:305

    function Window.getDesktopSize()

NO COMMENT

## `getDimensions`

Source: source/katsa/core/window/init.lua:94

    function Window.getDimensions()

NO COMMENT

## `getDisplay`

Source: source/katsa/core/window/init.lua:143

    function Window.getDisplay()

Index (0 based) of the display the window is on; see getDisplayBounds.

## `getDisplayBounds`

Source: source/katsa/core/window/init.lua:301

    function Window.getDisplayBounds(index)

NO COMMENT

## `getDisplayCount`

Source: source/katsa/core/window/init.lua:297

    function Window.getDisplayCount()

Displays: raw-pixel bounds of display `index` (0 based, the primary by default) as x, y, width,
height, or nil for an unknown display. getDesktopSize() is the primary display's width, height.

## `getFullscreen`

Source: source/katsa/core/window/init.lua:433

    function Window.getFullscreen()

The current mode: false, 'desktop' or 'exclusive' (truthy whenever fullscreen is on).

## `getHeight`

Source: source/katsa/core/window/init.lua:103

    function Window.getHeight()

NO COMMENT

## `getIcon`

Source: source/katsa/core/window/init.lua:203

    function Window.getIcon()

NO COMMENT

## `getIds`

Source: source/katsa/core/window/registry.lua:109

    function Window.getIds()

The ids of the open windows, 'main' first.

## `getMinimumSize`

Source: source/katsa/core/window/init.lua:350

    function Window.getMinimumSize()

NO COMMENT

## `getMode`

Source: source/katsa/core/window/init.lua:62

    function Window.getMode()

NO COMMENT

## `getNativeHandle`

Source: source/katsa/core/window/init.lua:214

    function Window.getNativeHandle()

The native handle of the window on Windows (an HWND pointer), nil elsewhere.

## `getOpacity`

Source: source/katsa/core/window/init.lua:316

    function Window.getOpacity()

NO COMMENT

## `getOverscan`

Source: source/katsa/core/window/init.lua:399

    function Window.getOverscan()

NO COMMENT

## `getPosition`

Source: source/katsa/core/window/init.lua:337

    function Window.getPosition()

NO COMMENT

## `getSafeArea`

Source: source/katsa/core/window/init.lua:108

    function Window.getSafeArea()

NO COMMENT

## `getSize`

Source: source/katsa/core/window/init.lua:346

    function Window.getSize()

NO COMMENT

## `getTitle`

Source: source/katsa/core/window/init.lua:229

    function Window.getTitle()

NO COMMENT

## `getVSync`

Source: source/katsa/core/window/init.lua:181

    function Window.getVSync()

NO COMMENT

## `getWidth`

Source: source/katsa/core/window/init.lua:99

    function Window.getWidth()

NO COMMENT

## `getWindows`

Source: source/katsa/core/window/registry.lua:120

    function Window.getWindows()

The window objects that are open, the main window first.

## `hasFocus`

Source: source/katsa/core/window/init.lua:112

    function Window.hasFocus()

NO COMMENT

## `install`

Source: source/katsa/core/window/init.lua:503

    function Window.install(p)

NO COMMENT

## `isBorderless`

Source: source/katsa/core/window/init.lua:404

    function Window.isBorderless()

NO COMMENT

## `isFullscreen`

Source: source/katsa/core/window/init.lua:428

    function Window.isFullscreen()

NO COMMENT

## `isOpen`

Source: source/katsa/core/window/init.lua:58

    function Window.isOpen()

NO COMMENT

## `isResizable`

Source: source/katsa/core/window/init.lua:412

    function Window.isResizable()

NO COMMENT

## `isVisible`

Source: source/katsa/core/window/init.lua:170

    function Window.isVisible()

NO COMMENT

## `maximize`

Source: source/katsa/core/window/init.lua:125

    function Window.maximize()

NO COMMENT

## `minimize`

Source: source/katsa/core/window/init.lua:121

    function Window.minimize()

NO COMMENT

## `moveToDisplay`

Source: source/katsa/core/window/init.lua:148

    function Window.moveToDisplay(index)

Centers the window on display `index` (0 based, see getDisplayBounds); false for an unknown one.

## `moveWindows`

Source: source/katsa/core/window/init.lua:323

    function Window.moveWindows(moves)

Moves several windows at once: `moves` is a list of { window, x, y } where `window` is a window
from `Window.create`. Cheaper than separate setPosition calls on Windows. Returns whether the
OS batch was used.

## `onModeSet`

Source: source/katsa/core/window/init.lua:19

    function Window.onModeSet(fn)

Called after a window (re)creation so graphics can rebuild its default framebuffer state.

## `requestAttention`

Source: source/katsa/core/window/init.lua:221

    function Window.requestAttention(continuous)

Draws the player's attention to the window while it is in the background (Godot:
DisplayServer.window_request_attention). `continuous` (default true) lasts until the window is
focused, false flashes briefly. Returns whether the system accepted it.

## `restore`

Source: source/katsa/core/window/init.lua:129

    function Window.restore()

NO COMMENT

## `setAlwaysOnTop`

Source: source/katsa/core/window/init.lua:453

    function Window.setAlwaysOnTop(onTop)

NO COMMENT

## `setBorderless`

Source: source/katsa/core/window/init.lua:355

    function Window.setBorderless(borderless)

The title bar and frame; false gives a borderless window.

## `setBounds`

Source: source/katsa/core/window/init.lua:445

    function Window.setBounds(x, y, width, height)

Moves and resizes the window in one operation (position of the client area, size in pixels).
Prefer it to setPosition + setSize when both change every frame: two calls leave the window
half-changed in between, and on Windows each one re-applies the z-order.

## `setContentScale`

Source: source/katsa/core/window/init.lua:244

    function Window.setContentScale(options)

Content scaling, after Godot's Window.content_scale_*: the game is laid out and drawn at its own
size and shown in a window of any size. `options`: width, height (the base size; 0 = none), mode
('Disabled' | 'CanvasItems' | 'Viewport'), aspect ('Ignore' | 'Keep' | 'KeepWidth' | 'KeepHeight'
| 'Expand'), scaleMode ('Fractional' | 'Integer'), factor (zoom, default 1), filter ('Nearest' |
'Linear'). Only the given options change. katsa.graphics.getDimensions, the pointer and the
canvases follow the content size; `getDimensions`/`getSize` stay the real window size.
See contentScale.lua for what each option does.

## `setFullscreen`

Source: source/katsa/core/window/init.lua:417

    function Window.setFullscreen(mode)

mode: false/true or 'desktop' (borderless at desktop size) / 'exclusive'.

## `setIcon`

Source: source/katsa/core/window/init.lua:190

    function Window.setIcon(source)

Sets the window icon from an ImageData or an image path (any size; the OS scales it).

## `setMinimumSize`

Source: source/katsa/core/window/init.lua:138

    function Window.setMinimumSize(width, height)

NO COMMENT

## `setMode`

Source: source/katsa/core/window/init.lua:43

    function Window.setMode(width, height, flags)

NO COMMENT

## `setOpacity`

Source: source/katsa/core/window/init.lua:312

    function Window.setOpacity(opacity)

Opacity of the main window (0..1); with the `transparent` window flag the framebuffer also
keeps alpha, so a background cleared with alpha 0 shows the desktop where the compositor allows.

## `setOverscan`

Source: source/katsa/core/window/init.lua:369

    function Window.setOverscan(pixels)

NO COMMENT

## `setOwned`

Source: source/katsa/core/window/init.lua:160

    function Window.setOwned(owned)

Owned (the default of created windows): stays above the main window and minimises with it. Free:
an independent top-level window. The main window has no owner.

## `setPlatform`

Source: source/katsa/core/window/init.lua:13

    function Window.setPlatform(p)

NO COMMENT

## `setPosition`

Source: source/katsa/core/window/init.lua:333

    function Window.setPosition(x, y)

NO COMMENT

## `setResizable`

Source: source/katsa/core/window/init.lua:408

    function Window.setResizable(resizable)

NO COMMENT

## `setSize`

Source: source/katsa/core/window/init.lua:342

    function Window.setSize(width, height)

Window state of the main window, named after Godot's DisplayServer. Sizes are raw pixels.

## `setTitle`

Source: source/katsa/core/window/init.lua:185

    function Window.setTitle(title)

NO COMMENT

## `setTransparent`

Source: source/katsa/core/window/init.lua:462

    function Window.setTransparent(enabled)

Lets the desktop show through where the frame is cleared with alpha 0 (see guides/katsa/windows).

## `setVSync`

Source: source/katsa/core/window/init.lua:174

    function Window.setVSync(interval)

NO COMMENT

## `setVisible`

Source: source/katsa/core/window/init.lua:117

    function Window.setVisible(visible)

Window state calls, shared by the main window and every other one (see object.lua).

## `showMessageBox`

Source: source/katsa/core/window/init.lua:209

    function Window.showMessageBox(...)

A system message box; see messageBox.lua for both forms. Attached to the
main window unless `attach` is false (the button-list form passes it fifth).

## `toPixels`

Source: source/katsa/core/window/init.lua:269

    function Window.toPixels(x, y)

NO COMMENT

## `toggleFullscreen`

Source: source/katsa/core/window/init.lua:437

    function Window.toggleFullscreen()

NO COMMENT

## `with`

Source: source/katsa/core/window/registry.lua:102

    function Window.with(id, fn)

Runs `fn` with the plain `katsa.window.*` calls (setBounds, getSize, setTitle...) aimed at
the window with this id, then aims them back. `with` returns what `fn` returns (up to four
values):
  katsa.window.with('tools', function()
      katsa.window.setBounds(300, 200, 260, 170)
      katsa.window.setTitle('Tools')
  end)
The same aiming is in place inside `window:draw(fn)` and the callbacks of a window's scene,
so such a scene calls katsa.window.* for its own window.
