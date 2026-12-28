# katsa.window

Window creation, size, mode and display information.

window creation and queries.

## Functions

| Function | Description |
| --- | --- |
| `katsa.window.broadcast(name, ...)` | Sends a message to every window except the current one (see window:send). |
| `katsa.window.cancelAttention()` | Stops a taskbar or dock attention flash started by requestAttention. Returns false when the window system cannot flash. |
| `katsa.window.center()` | Centres the window on its display. |
| `katsa.window.close()` | Closes the window. Closing the main window ends the program unless the scene refuses to quit. |
| `katsa.window.create(width, height, flags)` | Creates another window on the same graphics context. flags: title, x, y, resizable, borderless, alwaysontop, hidden, opacity, fullscreen, minwidth/minheight, owner (default true: the window stays above the main window without being topmost), id (see `get`), parent (a window or id: the window stays above it and closes with it), modal (blocks input to the parent), quitonclose (the program quits when the user closes it). Returns the window, which has every method of the main window, or nil and a message. |
| `katsa.window.current()` | The window the calls are aimed at: the one whose callback is running, the one `with` or `window:call` named, otherwise the main window. |
| `katsa.window.deliver(id, event)` | Hands an event of another window (see Platform:translateFor) to that window: its listener gets `listener(name, ...)` with the platform aimed at the window. Called by the frame loop. |
| `katsa.window.dialogInputText(title, description, existingText, callback, password)` | Godot's DisplayServer.dialog_input_text: asks for a line of text in a system dialog. Answers through `callback(text)` and returns the text; nil when cancelled or unavailable. |
| `katsa.window.dialogShow(title, description, buttons, callback)` | Shows a dialog described by a table (message box, file or folder picker, colour or input dialog) and returns what the user chose. Prefer the helpers in katsa.dialog for the common cases. |
| `katsa.window.fileDialogShow(title, directory, filename, showHidden, mode, filters, callback)` | Godot's DisplayServer.file_dialog_show: a native file dialog that answers through `callback(ok, paths, filterIndex)`. `mode` is 'openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile'; `filters` are Godot strings such as '*.png, *.jpg ; Images'. The call blocks until the dialog closes; the callback is optional, the paths (a list, empty when cancelled) are also returned. |
| `katsa.window.flushMessages()` | Delivers the queued window messages; the frame loop calls it before the scenes update. |
| `katsa.window.focus()` | Brings the window to the front and gives it the keyboard focus. |
| `katsa.window.fromPixels(x, y)` | Converts drawable pixels back to logical window units: divides by the DPI scale. A nil y is returned as nil. |
| `katsa.window.get(id)` | The window with this id: the id given in `create` flags (a string, number or any other value), or 'main' (the default) for the main window. The returned object has the same methods for both (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Returns nil for an unknown or closed window. |
| `katsa.window.getBounds()` | Returns the position and size of the window on the desktop in OS pixels: x, y, width, height. |
| `katsa.window.getCapabilities()` | What this system can do with windows, so a program can choose another way instead of failing: multipleWindows (false on phones), positioning (false on Wayland, which does not let a program place windows), alwaysOnTop, transparency. |
| `katsa.window.getContentLayout()` | The geometry of the scaled content (see contentScale.lua `layout`), nil when it is not scaled. |
| `katsa.window.getContentScale()` | Returns the content scale configuration of this window (how the game area is scaled to the window). |
| `katsa.window.getContentSize()` | The size the game sees (the window size when the content is not scaled). |
| `katsa.window.getDPIScale()` | Returns the number of drawable pixels per logical window unit (2 on a high-density display, 1 on a standard one). |
| `katsa.window.getDesktopSize()` | Returns the width and height of the primary desktop in OS pixels. |
| `katsa.window.getDimensions()` | Returns the logical window size: width, height. This is the size scenes lay their UI out in (the window size divided by the UI scale). |
| `katsa.window.getDisplay()` | Index (0 based) of the display the window is on; see getDisplayBounds. |
| `katsa.window.getDisplayBounds(index)` | Returns x, y, width, height of a display in OS pixels. Index 0 is the primary display. |
| `katsa.window.getDisplayCount()` | Displays: raw-pixel bounds of display `index` (0 based, the primary by default) as x, y, width, height, or nil for an unknown display. getDesktopSize() is the primary display's width, height. |
| `katsa.window.getFullscreen()` | The current mode: false, 'desktop' or 'exclusive' (truthy whenever fullscreen is on). |
| `katsa.window.getHeight()` | Returns the logical window height (see getDimensions). |
| `katsa.window.getIcon()` | Returns the window icon image set by setIcon (or the default icon). |
| `katsa.window.getIds()` | The ids of the open windows, 'main' first. |
| `katsa.window.getMinimumSize()` | Returns the smallest size the user can resize the window to: width, height. |
| `katsa.window.getMode()` | Returns width, height and the flags table the window was opened with (fullscreen, resizable, vsync, msaa, borderless ...). |
| `katsa.window.getNativeHandle()` | The native handle of the window on Windows (an HWND pointer), nil elsewhere. |
| `katsa.window.getOpacity()` | Returns the window opacity, 0 (invisible) to 1 (opaque). |
| `katsa.window.getOrientation()` | Returns the orientation the game asked for: 'Any', 'Landscape' or 'Portrait'. |
| `katsa.window.getOverscan()` | Returns the overscan in pixels that setOverscan applied to this window (0 when off). |
| `katsa.window.getPosition()` | Returns the window position on the desktop in OS pixels: x, y. |
| `katsa.window.getSafeArea()` | Returns the area of the window that is free of notches and system bars: x, y, width, height in logical units. The whole window on desktop platforms. |
| `katsa.window.getSize()` | Returns the real window size in OS pixels: width, height. Unlike getDimensions it ignores the UI scale. |
| `katsa.window.getTitle()` | Returns the window title. |
| `katsa.window.getVSync()` | Returns the vertical sync interval: 0 off, 1 on, -1 adaptive. |
| `katsa.window.getWidth()` | Returns the logical window width (see getDimensions). |
| `katsa.window.getWindows()` | The window objects that are open, the main window first. |
| `katsa.window.hasFocus()` | Returns true while the window has keyboard focus. |
| `katsa.window.install(p)` | Connects the window layer to a platform backend and starts logging per window. Called once by the host at start; games do not call it. |
| `katsa.window.isBorderless()` | Returns true when the window has no border or title bar. |
| `katsa.window.isFullscreen()` | Returns true while the window is fullscreen. |
| `katsa.window.isOpen()` | Returns true while the window is open (until close is called). |
| `katsa.window.isResizable()` | Returns true when the user may resize the window by dragging its edge. |
| `katsa.window.isVisible()` | Returns true while the window is shown on the desktop. |
| `katsa.window.maximize()` | Maximises the window to fill the desktop. |
| `katsa.window.minimize()` | Minimises the window to the taskbar or dock. |
| `katsa.window.moveToDisplay(index)` | Centers the window on display `index` (0 based, see getDisplayBounds); false for an unknown one. |
| `katsa.window.moveWindows(moves)` | Moves several windows at once: `moves` is a list of { window, x, y } where `window` is a window from `Window.create`. Cheaper than separate setPosition calls on Windows. Returns whether the OS batch was used. |
| `katsa.window.onModeSet(fn)` | Called after a window (re)creation so graphics can rebuild its default framebuffer state. |
| `katsa.window.requestAttention(continuous)` | Draws the player's attention to the window while it is in the background (Godot: DisplayServer.window_request_attention). `continuous` (default true) lasts until the window is focused, false flashes briefly. Returns whether the system accepted it. |
| `katsa.window.restore()` | Restores a minimised or maximised window to its normal size. |
| `katsa.window.setAlwaysOnTop(onTop)` | Keeps the window above all others (true) or lets it stack normally (false). |
| `katsa.window.setBorderless(borderless)` | The title bar and frame; false gives a borderless window. |
| `katsa.window.setBounds(x, y, width, height)` | Moves and resizes the window in one operation (position of the client area, size in pixels). Prefer it to setPosition + setSize when both change every frame: two calls leave the window half-changed in between, and on Windows each one re-applies the z-order. |
| `katsa.window.setContentScale(options)` | Content scaling, after Godot's Window.content_scale_*: the game is laid out and drawn at its own size and shown in a window of any size. `options`: width, height (the base size; 0 = none), mode ('Disabled' / 'CanvasItems' / 'Viewport'), aspect ('Ignore' / 'Keep' / 'KeepWidth' / 'KeepHeight' / 'Expand'), scaleMode ('Fractional' / 'Integer'), factor (zoom, default 1), filter ('Nearest' / 'Linear'). Only the given options change. katsa.graphics.getDimensions, the pointer and the canvases follow the content size; `getDimensions`/`getSize` stay the real window size. See contentScale.lua for what each option does. |
| `katsa.window.setFullscreen(mode)` | mode: false/true or 'desktop' (borderless at desktop size) / 'exclusive'. |
| `katsa.window.setIcon(source)` | Sets the window icon from an ImageData or an image path (any size; the OS scales it). |
| `katsa.window.setMinimumSize(width, height)` | Sets the smallest size the user can resize the window to. Does not change the current size. |
| `katsa.window.setMode(width, height, flags)` | Opens or changes the window: width, height and a flags table (fullscreen, resizable, borderless, vsync, msaa, minwidth, minheight ...). Returns true, or false and a message. |
| `katsa.window.setOpacity(opacity)` | Opacity of the main window (0..1); with the `transparent` window flag the framebuffer also keeps alpha, so a background cleared with alpha 0 shows the desktop where the compositor allows. |
| `katsa.window.setOrientation(orientation)` | Fixes which way a phone may turn the game, or frees it: 'Landscape' (both landscape sides), 'Portrait' (both portrait sides) or 'Any' (every side, following the person's rotation lock). Starts as conf.lua `app.orientation`. Returns true when the screen follows it now (Android); on the desktop nothing turns and this returns false, keeping the setting for getOrientation. |
| `katsa.window.setOverscan(pixels)` | Overscan, after Godot's fullscreen window: a window that covers its display is made `pixels` wider (half on each side, 2 when true) and clipped back to the display, so Windows does not treat it as an exclusive fullscreen window (the black frame when it starts to change size). The game does not feel it: the content size stays the display's (the picture is centred in the wider window at scale 1 and the rim is clipped away by setRegion), so layout, pointer and sizes are those of the display. Call it on a window that has the size of its display; setOverscan(0) (or false) takes it away and restores the window and its content settings. It replaces the content settings while it is on. Returns the overscan in pixels. |
| `katsa.window.setOwned(owned)` | Owned (the default of created windows): stays above the main window and minimises with it. Free: an independent top-level window. The main window has no owner. |
| `katsa.window.setPlatform(p)` | Connects the window layer to a platform backend. Called once by the host at start; games do not call it. |
| `katsa.window.setPosition(x, y)` | Moves the window to x, y on the desktop, in OS pixels. |
| `katsa.window.setResizable(resizable)` | Lets the user resize the window by dragging its edge (true) or not (false). |
| `katsa.window.setSize(width, height)` | Window state of the main window, named after Godot's DisplayServer. Sizes are raw pixels. |
| `katsa.window.setTitle(title)` | Sets the window title. |
| `katsa.window.setTransparent(enabled)` | Lets the desktop show through where the frame is cleared with alpha 0 (see docs/manual/platforms/02-windows.md). |
| `katsa.window.setVSync(interval)` | Sets vertical sync: true or 1 on, false or 0 off, -1 adaptive. |
| `katsa.window.setVisible(visible)` | Window state calls, shared by the main window and every other one (see object.lua). |
| `katsa.window.showMessageBox(...)` | A system message box; see messageBox.lua for both forms. Attached to the main window unless `attach` is false (the button-list form passes it fifth). |
| `katsa.window.toPixels(x, y)` | Converts logical window units to drawable pixels: multiplies by the DPI scale. A nil y is returned as nil. |
| `katsa.window.toggleFullscreen()` | Switches between fullscreen and windowed and returns the new state. |
| `katsa.window.with(id, fn)` | Runs `fn` with the plain `katsa.window.*` calls (setBounds, getSize, setTitle...) aimed at the window with this id, then aims them back. `with` returns what `fn` returns (up to four values): katsa.window.with('tools', function() katsa.window.setBounds(300, 200, 260, 170) katsa.window.setTitle('Tools') end) The same aiming is in place inside `window:draw(fn)` and the callbacks of a window's scene, so such a scene calls katsa.window.* for its own window. |

## WindowObject

| Function | Description |
| --- | --- |
| `windowObject:call(fn)` | Runs `call(platform)` with window calls aimed at this window (no GL switch). |
| `windowObject:deliverMessages()` | Delivers the queued messages; the frame loop does it before the scenes update. |
| `windowObject:draw(fn)` | Renders `fn` into this window and presents it; clear it yourself with graphics.clear(). |
| `windowObject:getChildren()` | Returns the children. |
| `windowObject:getId()` | The id given in the `create` flags ('main' for the main window, nil without one). |
| `windowObject:getKey()` | A stable name for the window: its id, or 'main', or 'window-<number>' without one. Log entries carry it (`entry.window`). |
| `windowObject:getParent()` | Returns the parent. |
| `windowObject:getQuitOnClose()` | Returns the quit on close. |
| `windowObject:install(Window, p)` | Copies the per-window functions of katsa.window onto the class. Called once the module is built. |
| `windowObject:isBlocked()` | Whether a modal window sits above this one, and which one. |
| `windowObject:isCloseRequested()` | True once the user asked to close it (the window stays open until close() is called). |
| `windowObject:isFocused()` | Returns a boolean: focused. |
| `windowObject:isMain()` | Returns a boolean: main. |
| `windowObject:isModal()` | Returns a boolean: modal. |
| `windowObject:new(record, id, title)` | Creates a new instance. |
| `windowObject:on(name, handler)` | Returns a function that removes the handler again. |
| `windowObject:send(name, ...)` | Sends a value. |
| `windowObject:setListener(listener)` | `listener(name, ...)` receives the events of this window under the names of the katsa callbacks ('mousepressed', 'keypressed', 'textinput', 'resize', 'focus', 'close'...). A window that runs a scene (`runScene`) gives them to the scene instead. |
| `windowObject:setModal(modal)` | Sets the modal. |
| `windowObject:setParent(parent)` | `parent` is a window or an id; nil goes back to the main window. |
| `windowObject:setQuitOnClose(quit)` | Closing this window by the user's hand ends the program too. The default is true for the main window and false for the others; any window can be switched (nil restores the default). When the main window is switched off, closing it only hides it and the program runs on until a window that quits on close is closed, or no window is left. |
