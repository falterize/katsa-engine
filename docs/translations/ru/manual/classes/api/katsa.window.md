# katsa.window

*Модуль API*

Окно: размер, режим, заголовок, прозрачность, диалоги.

<!-- generated:begin -->
Low-level API `katsa.window`.

## `broadcast`

Source: source/katsa/core/window/registry.lua:131

    function Window.broadcast(name, ...)

Sends a message to every window except the current one (see window:send).

## `cancelAttention`

Source: source/katsa/core/window/init.lua:250

    function Window.cancelAttention()

Stops a taskbar or dock attention flash started by requestAttention. Returns false when the
window system cannot flash.

## `center`

Source: source/katsa/core/window/init.lua:521

    function Window.center()

Centres the window on its display.

## `close`

Source: source/katsa/core/window/init.lua:531

    function Window.close()

Closes the window. Closing the main window ends the program unless the scene refuses to quit.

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

Source: source/katsa/core/window/dialogs.lua:58

    function Window.dialogShow(...)

Shows a dialog described by a table (message box, file or folder picker, colour or input
dialog) and returns what the user chose. Prefer the helpers in katsa.dialog for the common
cases.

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

Source: source/katsa/core/window/init.lua:151

    function Window.focus()

Brings the window to the front and gives it the keyboard focus.

## `fromPixels`

Source: source/katsa/core/window/init.lua:321

    function Window.fromPixels(x, y)

Converts drawable pixels back to logical window units: divides by the DPI scale. A nil y is
returned as nil.

## `get`

Source: source/katsa/core/window/registry.lua:75

    function Window.get(id)

The window with this id: the id given in `create` flags (a string, number or any other
value), or 'main' (the default) for the main window. The returned object has the same methods
for both (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Returns
nil for an unknown or closed window.

## `getBounds`

Source: source/katsa/core/window/init.lua:511

    function Window.getBounds()

Returns the position and size of the window on the desktop in OS pixels: x, y, width, height.

## `getCapabilities`

Source: source/katsa/core/window/init.lua:329

    function Window.getCapabilities()

What this system can do with windows, so a program can choose another way instead of failing:
multipleWindows (false on phones), positioning (false on Wayland, which does not let a program
place windows), alwaysOnTop, transparency.

## `getContentLayout`

Source: source/katsa/core/window/init.lua:308

    function Window.getContentLayout()

The geometry of the scaled content (see contentScale.lua `layout`), nil when it is not scaled.

## `getContentScale`

Source: source/katsa/core/window/init.lua:298

    function Window.getContentScale()

Returns the content scale configuration of this window (how the game area is scaled to the
window).

## `getContentSize`

Source: source/katsa/core/window/init.lua:303

    function Window.getContentSize()

The size the game sees (the window size when the content is not scaled).

## `getDPIScale`

Source: source/katsa/core/window/init.lua:274

    function Window.getDPIScale()

Returns the number of drawable pixels per logical window unit (2 on a high-density display, 1 on
a standard one).

## `getDesktopSize`

Source: source/katsa/core/window/init.lua:354

    function Window.getDesktopSize()

Returns the width and height of the primary desktop in OS pixels.

## `getDimensions`

Source: source/katsa/core/window/init.lua:103

    function Window.getDimensions()

Returns the logical window size: width, height. This is the size scenes lay their UI out in (the
window size divided by the UI scale).

## `getDisplay`

Source: source/katsa/core/window/init.lua:161

    function Window.getDisplay()

Index (0 based) of the display the window is on; see getDisplayBounds.

## `getDisplayBounds`

Source: source/katsa/core/window/init.lua:349

    function Window.getDisplayBounds(index)

Returns x, y, width, height of a display in OS pixels. Index 0 is the primary display.

## `getDisplayCount`

Source: source/katsa/core/window/init.lua:344

    function Window.getDisplayCount()

Displays: raw-pixel bounds of display `index` (0 based, the primary by default) as x, y, width,
height, or nil for an unknown display. getDesktopSize() is the primary display's width, height.

## `getFullscreen`

Source: source/katsa/core/window/init.lua:493

    function Window.getFullscreen()

The current mode: false, 'desktop' or 'exclusive' (truthy whenever fullscreen is on).

## `getHeight`

Source: source/katsa/core/window/init.lua:114

    function Window.getHeight()

Returns the logical window height (see getDimensions).

## `getIcon`

Source: source/katsa/core/window/init.lua:226

    function Window.getIcon()

Returns the window icon image set by setIcon (or the default icon).

## `getIds`

Source: source/katsa/core/window/registry.lua:109

    function Window.getIds()

The ids of the open windows, 'main' first.

## `getMinimumSize`

Source: source/katsa/core/window/init.lua:405

    function Window.getMinimumSize()

Returns the smallest size the user can resize the window to: width, height.

## `getMode`

Source: source/katsa/core/window/init.lua:69

    function Window.getMode()

Returns width, height and the flags table the window was opened with (fullscreen, resizable,
vsync, msaa, borderless ...).

## `getNativeHandle`

Source: source/katsa/core/window/init.lua:237

    function Window.getNativeHandle()

The native handle of the window on Windows (an HWND pointer), nil elsewhere.

## `getOpacity`

Source: source/katsa/core/window/init.lua:366

    function Window.getOpacity()

Returns the window opacity, 0 (invisible) to 1 (opaque).

## `getOrientation`

Source: source/katsa/core/window/init.lua:263

    function Window.getOrientation()

Returns the orientation the game asked for: 'Any', 'Landscape' or 'Portrait'.

## `getOverscan`

Source: source/katsa/core/window/init.lua:455

    function Window.getOverscan()

Returns the overscan in pixels that setOverscan applied to this window (0 when off).

## `getPosition`

Source: source/katsa/core/window/init.lua:389

    function Window.getPosition()

Returns the window position on the desktop in OS pixels: x, y.

## `getSafeArea`

Source: source/katsa/core/window/init.lua:121

    function Window.getSafeArea()

Returns the area of the window that is free of notches and system bars: x, y, width, height in
logical units. The whole window on desktop platforms.

## `getSize`

Source: source/katsa/core/window/init.lua:400

    function Window.getSize()

Returns the real window size in OS pixels: width, height. Unlike getDimensions it ignores the UI
scale.

## `getTitle`

Source: source/katsa/core/window/init.lua:268

    function Window.getTitle()

Returns the window title.

## `getVSync`

Source: source/katsa/core/window/init.lua:202

    function Window.getVSync()

Returns the vertical sync interval: 0 off, 1 on, -1 adaptive.

## `getWidth`

Source: source/katsa/core/window/init.lua:109

    function Window.getWidth()

Returns the logical window width (see getDimensions).

## `getWindows`

Source: source/katsa/core/window/registry.lua:120

    function Window.getWindows()

The window objects that are open, the main window first.

## `hasFocus`

Source: source/katsa/core/window/init.lua:126

    function Window.hasFocus()

Returns true while the window has keyboard focus.

## `install`

Source: source/katsa/core/window/init.lua:570

    function Window.install(p)

Connects the window layer to a platform backend and starts logging per window. Called once by the
host at start; games do not call it.

## `isBorderless`

Source: source/katsa/core/window/init.lua:461

    function Window.isBorderless()

Returns true when the window has no border or title bar.

## `isFullscreen`

Source: source/katsa/core/window/init.lua:488

    function Window.isFullscreen()

Returns true while the window is fullscreen.

## `isOpen`

Source: source/katsa/core/window/init.lua:63

    function Window.isOpen()

Returns true while the window is open (until close is called).

## `isResizable`

Source: source/katsa/core/window/init.lua:471

    function Window.isResizable()

Returns true when the user may resize the window by dragging its edge.

## `isVisible`

Source: source/katsa/core/window/init.lua:189

    function Window.isVisible()

Returns true while the window is shown on the desktop.

## `maximize`

Source: source/katsa/core/window/init.lua:141

    function Window.maximize()

Maximises the window to fill the desktop.

## `minimize`

Source: source/katsa/core/window/init.lua:136

    function Window.minimize()

Minimises the window to the taskbar or dock.

## `moveToDisplay`

Source: source/katsa/core/window/init.lua:166

    function Window.moveToDisplay(index)

Centers the window on display `index` (0 based, see getDisplayBounds); false for an unknown one.

## `moveWindows`

Source: source/katsa/core/window/init.lua:373

    function Window.moveWindows(moves)

Moves several windows at once: `moves` is a list of { window, x, y } where `window` is a window
from `Window.create`. Cheaper than separate setPosition calls on Windows. Returns whether the
OS batch was used.

## `onModeSet`

Source: source/katsa/core/window/init.lua:21

    function Window.onModeSet(fn)

Called after a window (re)creation so graphics can rebuild its default framebuffer state.

## `requestAttention`

Source: source/katsa/core/window/init.lua:244

    function Window.requestAttention(continuous)

Draws the player's attention to the window while it is in the background (Godot:
DisplayServer.window_request_attention). `continuous` (default true) lasts until the window is
focused, false flashes briefly. Returns whether the system accepted it.

## `restore`

Source: source/katsa/core/window/init.lua:146

    function Window.restore()

Restores a minimised or maximised window to its normal size.

## `setAlwaysOnTop`

Source: source/katsa/core/window/init.lua:516

    function Window.setAlwaysOnTop(onTop)

Keeps the window above all others (true) or lets it stack normally (false).

## `setBorderless`

Source: source/katsa/core/window/init.lua:410

    function Window.setBorderless(borderless)

The title bar and frame; false gives a borderless window.

## `setBounds`

Source: source/katsa/core/window/init.lua:506

    function Window.setBounds(x, y, width, height)

Moves and resizes the window in one operation (position of the client area, size in pixels).
Prefer it to setPosition + setSize when both change every frame: two calls leave the window
half-changed in between, and on Windows each one re-applies the z-order.

## `setContentScale`

Source: source/katsa/core/window/init.lua:285

    function Window.setContentScale(options)

Content scaling, after Godot's Window.content_scale_*: the game is laid out and drawn at its own
size and shown in a window of any size. `options`: width, height (the base size; 0 = none), mode
('Disabled' | 'CanvasItems' | 'Viewport'), aspect ('Ignore' | 'Keep' | 'KeepWidth' | 'KeepHeight'
| 'Expand'), scaleMode ('Fractional' | 'Integer'), factor (zoom, default 1), filter ('Nearest' |
'Linear'). Only the given options change. katsa.graphics.getDimensions, the pointer and the
canvases follow the content size; `getDimensions`/`getSize` stay the real window size.
See contentScale.lua for what each option does.

## `setFullscreen`

Source: source/katsa/core/window/init.lua:476

    function Window.setFullscreen(mode)

mode: false/true or 'desktop' (borderless at desktop size) / 'exclusive'.

## `setIcon`

Source: source/katsa/core/window/init.lua:212

    function Window.setIcon(source)

Sets the window icon from an ImageData or an image path (any size; the OS scales it).

## `setMinimumSize`

Source: source/katsa/core/window/init.lua:156

    function Window.setMinimumSize(width, height)

Sets the smallest size the user can resize the window to. Does not change the current size.

## `setMode`

Source: source/katsa/core/window/init.lua:47

    function Window.setMode(width, height, flags)

Opens or changes the window: width, height and a flags table (fullscreen, resizable, borderless,
vsync, msaa, minwidth, minheight ...). Returns true, or false and a message.

## `setOpacity`

Source: source/katsa/core/window/init.lua:361

    function Window.setOpacity(opacity)

Opacity of the main window (0..1); with the `transparent` window flag the framebuffer also
keeps alpha, so a background cleared with alpha 0 shows the desktop where the compositor allows.

## `setOrientation`

Source: source/katsa/core/window/init.lua:258

    function Window.setOrientation(orientation)

Fixes which way a phone may turn the game, or frees it: 'Landscape' (both landscape sides),
'Portrait' (both portrait sides) or 'Any' (every side, following the person's rotation lock).
Starts as conf.lua `app.orientation`. Returns true when the screen follows it now (Android); on
the desktop nothing turns and this returns false, keeping the setting for getOrientation.

## `setOverscan`

Source: source/katsa/core/window/init.lua:424

    function Window.setOverscan(pixels)

Overscan, after Godot's fullscreen window: a window that covers its display is made `pixels`
wider (half on each side, 2 when true) and clipped back to the display, so Windows does not
treat it as an exclusive fullscreen window (the black frame when it starts to change size). The
game does not feel it: the content size stays the display's (the picture is centred in the wider
window at scale 1 and the rim is clipped away by setRegion), so layout, pointer and sizes are
those of the display. Call it on a window that has the size of its display; setOverscan(0) (or
false) takes it away and restores the window and its content settings. It replaces the content
settings while it is on. Returns the overscan in pixels.

## `setOwned`

Source: source/katsa/core/window/init.lua:178

    function Window.setOwned(owned)

Owned (the default of created windows): stays above the main window and minimises with it. Free:
an independent top-level window. The main window has no owner.

## `setPlatform`

Source: source/katsa/core/window/init.lua:15

    function Window.setPlatform(p)

Connects the window layer to a platform backend. Called once by the host at start; games do not
call it.

## `setPosition`

Source: source/katsa/core/window/init.lua:384

    function Window.setPosition(x, y)

Moves the window to x, y on the desktop, in OS pixels.

## `setResizable`

Source: source/katsa/core/window/init.lua:466

    function Window.setResizable(resizable)

Lets the user resize the window by dragging its edge (true) or not (false).

## `setSize`

Source: source/katsa/core/window/init.lua:394

    function Window.setSize(width, height)

Window state of the main window, named after Godot's DisplayServer. Sizes are raw pixels.

## `setTitle`

Source: source/katsa/core/window/init.lua:207

    function Window.setTitle(title)

Sets the window title.

## `setTransparent`

Source: source/katsa/core/window/init.lua:526

    function Window.setTransparent(enabled)

Lets the desktop show through where the frame is cleared with alpha 0 (see docs/manual/platforms/02-windows.md).

## `setVSync`

Source: source/katsa/core/window/init.lua:194

    function Window.setVSync(interval)

Sets vertical sync: true or 1 on, false or 0 off, -1 adaptive.

## `setVisible`

Source: source/katsa/core/window/init.lua:131

    function Window.setVisible(visible)

Window state calls, shared by the main window and every other one (see object.lua).

## `showMessageBox`

Source: source/katsa/core/window/init.lua:232

    function Window.showMessageBox(...)

A system message box; see messageBox.lua for both forms. Attached to the
main window unless `attach` is false (the button-list form passes it fifth).

## `toPixels`

Source: source/katsa/core/window/init.lua:314

    function Window.toPixels(x, y)

Converts logical window units to drawable pixels: multiplies by the DPI scale. A nil y is
returned as nil.

## `toggleFullscreen`

Source: source/katsa/core/window/init.lua:498

    function Window.toggleFullscreen()

Switches between fullscreen and windowed and returns the new state.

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
<!-- generated:end -->
