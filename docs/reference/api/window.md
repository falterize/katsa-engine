# katsa.window

Window creation, size, mode and display information.

window creation and queries.

## Functions

| Function | Description |
| --- | --- |
| `katsa.window.broadcast(name, ...)` | Sends a message to every window except the current one (see window:send). |
| `katsa.window.cancelAttention()` | Stops the attention request made with `requestAttention`. |
| `katsa.window.center()` | Centers the window on its display. |
| `katsa.window.close()` | Closes it and releases its resources. |
| `katsa.window.create(width, height, flags)` | Creates it. |
| `katsa.window.current()` | The window the calls are aimed at: the one whose callback is running, the one `with` or `window:call` named, otherwise the main window. |
| `katsa.window.deliver(id, event)` | Hands an event of another window (see Platform:translateFor) to that window: its listener gets `listener(name, ...)` with the platform aimed at the window. Called by the frame loop. |
| `katsa.window.dialogInputText(title, description, existingText, callback, password)` | Godot's DisplayServer.dialog_input_text: asks for a line of text in a system dialog. Answers through `callback(text)` and returns the text; nil when cancelled or unavailable. |
| `katsa.window.dialogShow(title, description, buttons, callback)` | Godot's DisplayServer.dialog_show: a message box with your own buttons; `callback(index)` gets the 1-based number of the pressed button. Returns it too. |
| `katsa.window.fileDialogShow(title, directory, filename, showHidden, mode, filters, callback)` | Godot's DisplayServer.file_dialog_show: a native file dialog that answers through `callback(ok, paths, filterIndex)`. `mode` is 'openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile'; `filters` are Godot strings such as '*.png, *.jpg ; Images'. The call blocks until the dialog closes; the callback is optional, the paths (a list, empty when cancelled) are also returned. |
| `katsa.window.flushMessages()` | Delivers the queued window messages; the frame loop calls it before the scenes update. |
| `katsa.window.focus()` | Brings the window to the front and gives it the keyboard focus. |
| `katsa.window.fromPixels(x, y)` | Converts pixel coordinates to logical coordinates of the window. |
| `katsa.window.get(id)` | The window with this id: the id given in `create` flags (a string, number or any other value), or 'main' (the default) for the main window. The returned object has the same methods for both (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Returns nil for an unknown or closed window. |
| `katsa.window.getBounds()` | Returns the bounds. |
| `katsa.window.getCapabilities()` | What this system can do with windows, so a program can choose another way instead of failing: multipleWindows (false on phones), positioning (false on Wayland, which does not let a program place windows), alwaysOnTop, transparency. |
| `katsa.window.getContentLayout()` | The geometry of the scaled content (see contentScale.lua `layout`), nil when it is not scaled. |
| `katsa.window.getContentScale()` | Returns the content scale. |
| `katsa.window.getContentSize()` | The size the game sees (the window size when the content is not scaled). |
| `katsa.window.getDPIScale()` | Returns the dpiscale. |
| `katsa.window.getDesktopSize()` | Returns the desktop size. |
| `katsa.window.getDimensions()` | Returns the dimensions. |
| `katsa.window.getDisplay()` | Index (0 based) of the display the window is on; see getDisplayBounds. |
| `katsa.window.getDisplayBounds(index)` | Returns the display bounds. |
| `katsa.window.getDisplayCount()` | Displays: raw-pixel bounds of display `index` (0 based, the primary by default) as x, y, width, height, or nil for an unknown display. getDesktopSize() is the primary display's width, height. |
| `katsa.window.getFullscreen()` | The current mode: false, 'desktop' or 'exclusive' (truthy whenever fullscreen is on). |
| `katsa.window.getHeight()` | Returns the height. |
| `katsa.window.getIcon()` | Returns the icon. |
| `katsa.window.getIds()` | The ids of the open windows, 'main' first. |
| `katsa.window.getMinimumSize()` | Returns the minimum size. |
| `katsa.window.getMode()` | Returns the mode. |
| `katsa.window.getNativeHandle()` | The native handle of the window on Windows (an HWND pointer), nil elsewhere. |
| `katsa.window.getOpacity()` | Returns the opacity. |
| `katsa.window.getOverscan()` | Returns the overscan. |
| `katsa.window.getPosition()` | Returns the position. |
| `katsa.window.getSafeArea()` | Returns the safe area. |
| `katsa.window.getSize()` | Returns the size. |
| `katsa.window.getTitle()` | Returns the title. |
| `katsa.window.getVSync()` | Returns the vsync. |
| `katsa.window.getWidth()` | Returns the width. |
| `katsa.window.getWindows()` | The window objects that are open, the main window first. |
| `katsa.window.hasFocus()` | Returns a boolean: has focus. |
| `katsa.window.install(p)` | Internal: connects the window module to the platform layer. |
| `katsa.window.isBorderless()` | Returns a boolean: borderless. |
| `katsa.window.isFullscreen()` | Returns a boolean: fullscreen. |
| `katsa.window.isOpen()` | Returns a boolean: open. |
| `katsa.window.isResizable()` | Returns a boolean: resizable. |
| `katsa.window.isVisible()` | Returns a boolean: visible. |
| `katsa.window.maximize()` | Maximizes the window. |
| `katsa.window.minimize()` | Minimizes the window. |
| `katsa.window.moveToDisplay(index)` | Centers the window on display `index` (0 based, see getDisplayBounds); false for an unknown one. |
| `katsa.window.moveWindows(moves)` | Moves several windows at once: `moves` is a list of { window, x, y } where `window` is a window from `Window.create`. Cheaper than separate setPosition calls on Windows. Returns whether the OS batch was used. |
| `katsa.window.onModeSet(fn)` | Called after a window (re)creation so graphics can rebuild its default framebuffer state. |
| `katsa.window.requestAttention(continuous)` | Draws the player's attention to the window while it is in the background (Godot: DisplayServer.window_request_attention). `continuous` (default true) lasts until the window is focused, false flashes briefly. Returns whether the system accepted it. |
| `katsa.window.restore()` | Restores the window from minimized or maximized. |
| `katsa.window.setAlwaysOnTop(onTop)` | Sets the always on top. |
| `katsa.window.setBorderless(borderless)` | The title bar and frame; false gives a borderless window. |
| `katsa.window.setBounds(x, y, width, height)` | Moves and resizes the window in one operation (position of the client area, size in pixels). Prefer it to setPosition + setSize when both change every frame: two calls leave the window half-changed in between, and on Windows each one re-applies the z-order. |
| `katsa.window.setContentScale(options)` | Content scaling, after Godot's Window.content_scale_*: the game is laid out and drawn at its own size and shown in a window of any size. `options`: width, height (the base size; 0 = none), mode ('disabled' \| 'canvasItems' \| 'viewport'), aspect ('ignore' \| 'keep' \| 'keepWidth' \| 'keepHeight' \| 'expand'), scaleMode ('fractional' \| 'integer'), factor (zoom, default 1), filter ('nearest' \| 'linear'). Only the given options change. katsa.graphics.getDimensions, the pointer and the canvases follow the content size; `getDimensions`/`getSize` stay the real window size. See contentScale.lua for what each option does. |
| `katsa.window.setFullscreen(mode)` | mode: false/true or 'desktop' (borderless at desktop size) / 'exclusive'. |
| `katsa.window.setIcon(source)` | Sets the window icon from an ImageData or an image path (any size; the OS scales it). |
| `katsa.window.setMinimumSize(width, height)` | Sets the minimum size. |
| `katsa.window.setMode(width, height, flags)` | Sets the mode. |
| `katsa.window.setOpacity(opacity)` | Opacity of the main window (0..1); with the `transparent` window flag the framebuffer also keeps alpha, so a background cleared with alpha 0 shows the desktop where the compositor allows. |
| `katsa.window.setOverscan(pixels)` | Sets the overscan. |
| `katsa.window.setOwned(owned)` | Owned (the default of created windows): stays above the main window and minimises with it. Free: an independent top-level window. The main window has no owner. |
| `katsa.window.setPlatform(p)` | Sets the platform. |
| `katsa.window.setPosition(x, y)` | Sets the position. |
| `katsa.window.setResizable(resizable)` | Sets the resizable. |
| `katsa.window.setSize(width, height)` | Window state of the main window, named after Godot's DisplayServer. Sizes are raw pixels. |
| `katsa.window.setTitle(title)` | Sets the title. |
| `katsa.window.setTransparent(enabled)` | Lets the desktop show through where the frame is cleared with alpha 0 (see guides/katsa/windows). |
| `katsa.window.setVSync(interval)` | Sets the vsync. |
| `katsa.window.setVisible(visible)` | Window state calls, shared by the main window and every other one (see windowObject.lua). |
| `katsa.window.showMessageBox(...)` | A system message box; see source/katsa/core/messageBox.lua for both forms. Attached to the main window unless `attach` is false (the button-list form passes it fifth). |
| `katsa.window.toPixels(x, y)` | Converts logical coordinates of the window to pixel coordinates. |
| `katsa.window.toggleFullscreen()` | Switches between fullscreen and windowed mode. |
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

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 25 of 25

[← katsa.timer](timer.md) · [Contents](../../book/README.md) · [Scene data: folders and files →](../../guides/development/persistence.md)
<!-- /book:nav -->
