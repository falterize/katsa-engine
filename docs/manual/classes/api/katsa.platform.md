# katsa.platform

*API module*

Information about the platform: name, architecture and capabilities.

<!-- generated:begin -->
Low-level API `katsa.platform`.

## `aimed`

Source: source/katsa/platform/sdl2/windows.lua:367

    function Platform:aimed(raw, fn, ...)

Runs `fn(...)` with the window calls aimed at `raw`, then aims them back, also when `fn`
fails. The one place that does this (the methods of a window object and katsa.window.with
use it).

## `bind`

Source: source/katsa/platform/sdl2/windows.lua:547

    function Platform:bind(raw)

Makes `raw` the window every other platform call refers to, and its drawable current.

## `cancelFlash`

Source: source/katsa/platform/sdl2/init.lua:514

    function Platform:cancelFlash()

NO COMMENT

## `center`

Source: source/katsa/platform/sdl2/windows.lua:230

    function Platform:center()

NO COMMENT

## `close`

Source: source/katsa/platform/sdl2/init.lua:565

    function Platform:close()

NO COMMENT

## `createWindow`

Source: source/katsa/platform/sdl2/windows.lua:487

    function Platform:createWindow(width, height, flags)

Creates another window on the main OpenGL context. flags: title, x, y, resizable,
borderless, alwaysontop, hidden. Returns a record { raw, id, listener } or nil, message.

## `deltaToContent`

Source: source/katsa/platform/sdl2/contentMethods.lua:85

    function Platform:deltaToContent(dx, dy)

NO COMMENT

## `destroyWindow`

Source: source/katsa/platform/sdl2/windows.lua:600

    function Platform:destroyWindow(record)

NO COMMENT

## `flashWindow`

Source: source/katsa/platform/sdl2/init.lua:507

    function Platform:flashWindow(untilFocused)

Asks the system to draw attention to the window (taskbar button flashes, dock icon bounces).
`untilFocused` keeps it up until the window is focused; otherwise it flashes briefly. Needs
SDL 2.0.16; returns false where the call is missing or the system has no such thing.

## `flushClosedWindows`

Source: source/katsa/platform/sdl2/windows.lua:622

    function Platform:flushClosedWindows()

Destroys the windows whose closing was deferred; run at the start of every event poll, never
from inside a watch.

## `forgetContentScale`

Source: source/katsa/platform/sdl2/contentMethods.lua:39

    function Platform:forgetContentScale()

NO COMMENT

## `fromContent`

Source: source/katsa/platform/sdl2/contentMethods.lua:94

    function Platform:fromContent(x, y)

A position in game units back to window units (warping the pointer).

## `gamepadAxis`

Source: source/katsa/platform/sdl2/gamepad.lua:184

    function Platform:gamepadAxis(id, axis)

Sticks read -1..1 (up and left are negative), triggers 0..1.

## `gamepadConnected`

Source: source/katsa/platform/sdl2/gamepad.lua:173

    function Platform:gamepadConnected(id)

NO COMMENT

## `gamepadDown`

Source: source/katsa/platform/sdl2/gamepad.lua:177

    function Platform:gamepadDown(id, button)

NO COMMENT

## `gamepadHasSensor`

Source: source/katsa/platform/sdl2/gamepad.lua:212

    function Platform:gamepadHasSensor(id, kind)

NO COMMENT

## `gamepadIds`

Source: source/katsa/platform/sdl2/gamepad.lua:96

    function Platform:gamepadIds()

The live, ordered id list (do not modify); the first pad is the one scenes follow.

## `gamepadName`

Source: source/katsa/platform/sdl2/gamepad.lua:161

    function Platform:gamepadName(id)

NO COMMENT

## `gamepadPlayerIndex`

Source: source/katsa/platform/sdl2/gamepad.lua:167

    function Platform:gamepadPlayerIndex(id)

NO COMMENT

## `gamepadRumble`

Source: source/katsa/platform/sdl2/gamepad.lua:196

    function Platform:gamepadRumble(id, low, high, seconds, triggers)

Motors run `seconds` (a new call replaces the old one); strengths are 0..1. Returns false
when the pad or the SDL build has no rumble.

## `gamepadSensor`

Source: source/katsa/platform/sdl2/gamepad.lua:230

    function Platform:gamepadSensor(id, kind)

Gyro: angular speed in rad/s around x, y, z. Accel: m/s^2 including gravity.
Returns nil until the sensor is enabled.

## `gamepadSetSensor`

Source: source/katsa/platform/sdl2/gamepad.lua:219

    function Platform:gamepadSetSensor(id, kind, enabled)

NO COMMENT

## `getBounds`

Source: source/katsa/platform/sdl2/windows.lua:89

    function Platform:getBounds()

NO COMMENT

## `getClipboard`

Source: source/katsa/platform/sdl2/input.lua:141

    function Platform:getClipboard()

NO COMMENT

## `getContentLayout`

Source: source/katsa/platform/sdl2/contentMethods.lua:48

    function Platform:getContentLayout()

The layout of the aimed window, nil when its content is not scaled. `revision` changes with the
settings, so the graphics layer knows when to rebuild its canvas.

## `getContentScale`

Source: source/katsa/platform/sdl2/contentMethods.lua:34

    function Platform:getContentScale()

NO COMMENT

## `getContentSize`

Source: source/katsa/platform/sdl2/contentMethods.lua:67

    function Platform:getContentSize()

The size the game sees: the content size when the content is scaled, else the window size.

## `getDPIScale`

Source: source/katsa/platform/sdl2/init.lua:446

    function Platform:getDPIScale()

Drawable pixels per game unit: the content canvas's own density when the content is scaled.

## `getDisplayBounds`

Source: source/katsa/platform/sdl2/windows.lua:383

    function Platform:getDisplayBounds(index)

NO COMMENT

## `getDisplayCount`

Source: source/katsa/platform/sdl2/windows.lua:379

    function Platform:getDisplayCount()

Displays: bounds of display `index` (0 based) in raw pixels, the primary one by default.

## `getDisplayIndex`

Source: source/katsa/platform/sdl2/windows.lua:391

    function Platform:getDisplayIndex()

NO COMMENT

## `getDrawableSize`

Source: source/katsa/platform/sdl2/init.lua:432

    function Platform:getDrawableSize()

NO COMMENT

## `getFullscreen`

Source: source/katsa/platform/sdl2/windows.lua:189

    function Platform:getFullscreen()

false, 'desktop' or 'exclusive'. SDL's desktop flag includes the exclusive bit.

## `getMinimumSize`

Source: source/katsa/platform/sdl2/windows.lua:158

    function Platform:getMinimumSize()

NO COMMENT

## `getMode`

Source: source/katsa/platform/sdl2/init.lua:426

    function Platform:getMode()

NO COMMENT

## `getMouseGrab`

Source: source/katsa/platform/sdl2/input.lua:89

    function Platform:getMouseGrab()

NO COMMENT

## `getMousePosition`

Source: source/katsa/platform/sdl2/input.lua:33

    function Platform:getMousePosition()

NO COMMENT

## `getName`

Source: source/katsa/platform/sdl2/init.lua:264

    function Platform:getName()

NO COMMENT

## `getNativeWindow`

Source: source/katsa/platform/sdl2/windows.lua:288

    function Platform:getNativeWindow()

Native handle of the current window (Windows only; nil elsewhere).

## `getOpacity`

Source: source/katsa/platform/sdl2/windows.lua:17

    function Platform:getOpacity()

NO COMMENT

## `getOrientation`

Source: source/katsa/platform/sdl2/orientationMethods.lua:19

    function Platform:getOrientation()

NO COMMENT

## `getPosition`

Source: source/katsa/platform/sdl2/windows.lua:145

    function Platform:getPosition()

NO COMMENT

## `getPrefPath`

Source: source/katsa/platform/sdl2/input.lua:159

    function Platform:getPrefPath(organization, application)

NO COMMENT

## `getProcAddress`

Source: source/katsa/platform/sdl2/init.lua:468

    function Platform:getProcAddress(name)

NO COMMENT

## `getProcessorCount`

Source: source/katsa/platform/sdl2/input.lua:169

    function Platform:getProcessorCount()

NO COMMENT

## `getRawMode`

Source: source/katsa/platform/sdl2/init.lua:413

    function Platform:getRawMode()

The size is asked for many times per frame (pointer conversion, layout, drawing) and every
call crosses into SDL, which on Android takes a lock shared with the UI thread (9% of a scene's
Lua time in a profile). It only changes through setMode or an OS event, so it is read once per
frame: the cache is dropped when events are polled, a frame is presented, or the mode is set.

## `getRelativeMouse`

Source: source/katsa/platform/sdl2/input.lua:29

    function Platform:getRelativeMouse()

NO COMMENT

## `getSafeArea`

Source: source/katsa/platform/sdl2/init.lua:456

    function Platform:getSafeArea()

NO COMMENT

## `getScreenMousePosition`

Source: source/katsa/platform/sdl2/input.lua:45

    function Platform:getScreenMousePosition()

Where the operating system's pointer is on the desktop, in raw pixels. Unlike
getMousePosition it is not what the window last saw: it is right when the pointer is outside
the window or was just moved by the program.

## `getShortSide`

Source: source/katsa/platform/sdl2/init.lua:404

    function Platform:getShortSide()

NO COMMENT

## `getSystemCursor`

Source: source/katsa/platform/sdl2/input.lua:111

    function Platform:getSystemCursor(name)

Returns an SDL cursor that is freed with the platform's other resources; nil for unknown
names.

## `getTicks`

Source: source/katsa/platform/sdl2/init.lua:521

    function Platform:getTicks()

NO COMMENT

## `getTitle`

Source: source/katsa/platform/sdl2/init.lua:535

    function Platform:getTitle()

The title of the window the calls are aimed at, as the system has it.

## `getUIScale`

Source: source/katsa/platform/sdl2/init.lua:393

    function Platform:getUIScale(shortSide)

NO COMMENT

## `getVideoDriver`

Source: source/katsa/platform/sdl2/windows.lua:245

    function Platform:getVideoDriver()

The name of the video driver ('windows', 'x11', 'wayland', 'cocoa', 'android'...).

## `getWindowId`

Source: source/katsa/platform/sdl2/windows.lua:251

    function Platform:getWindowId()

The system's id of the window the calls are aimed at.

## `getWindowKey`

Source: source/katsa/platform/sdl2/init.lua:441

    function Platform:getWindowKey()

Content scaling (see contentScale.lua) is kept per window: the settings, and the layout worked
out from them for the window's current size, which is cached until the size is read again.
A number that names the aimed window (its address); for tables kept per window.

## `hasFocus`

Source: source/katsa/platform/sdl2/input.lua:17

    function Platform:hasFocus()

NO COMMENT

## `initGamepads`

Source: source/katsa/platform/sdl2/gamepad.lua:81

    function Platform:initGamepads()

Called once after SDL_Init. SDL then reports the pads that are already plugged in as
ADDED events, so connection handling lives in one place.

## `isBordered`

Source: source/katsa/platform/sdl2/windows.lua:168

    function Platform:isBordered()

NO COMMENT

## `isCursorVisible`

Source: source/katsa/platform/sdl2/input.lua:70

    function Platform:isCursorVisible()

NO COMMENT

## `isFullscreen`

Source: source/katsa/platform/sdl2/windows.lua:184

    function Platform:isFullscreen()

NO COMMENT

## `isGamepadEvent`

Source: source/katsa/platform/sdl2/gamepad.lua:157

    function Platform:isGamepadEvent(type)

NO COMMENT

## `isMouseDown`

Source: source/katsa/platform/sdl2/input.lua:60

    function Platform:isMouseDown(button)

button: katsa numbering (1 left, 2 right, 3 middle, 4/5 extra).

## `isResizable`

Source: source/katsa/platform/sdl2/windows.lua:176

    function Platform:isResizable()

NO COMMENT

## `isScancodeDown`

Source: source/katsa/platform/sdl2/input.lua:51

    function Platform:isScancodeDown(name)

NO COMMENT

## `isVisible`

Source: source/katsa/platform/sdl2/input.lua:21

    function Platform:isVisible()

NO COMMENT

## `maximize`

Source: source/katsa/platform/sdl2/windows.lua:269

    function Platform:maximize()

NO COMMENT

## `minimize`

Source: source/katsa/platform/sdl2/windows.lua:265

    function Platform:minimize()

NO COMMENT

## `moveWindows`

Source: source/katsa/platform/sdl2/windows.lua:98

    function Platform:moveWindows(moves)

Moves several windows in one call: `moves` is a list of { raw, x, y } (x, y as for
setPosition). Windows moves them in a single batch (BeginDeferWindowPos), which the desktop
compositor handles as one change; every other platform moves them one by one.

## `new`

Source: source/katsa/platform/sdl2/init.lua:217

    function Platform.new(config)

NO COMMENT

## `onLiveResize`

Source: source/katsa/platform/sdl2/events.lua:326

    function Platform:onLiveResize(handler)

While the user drags a window edge or its title bar, Windows (and macOS) run a modal loop
inside SDL_PollEvent that keeps the frame loop from running: the UI would keep the old size
and the game would freeze until the button is released. SDL still reports the window events
to an event watch on the main thread, so `handler(width, height, resized)` is called there to
run and draw a frame. A poll call that has lasted longer than a normal one (see
MODAL_AFTER_MS) is such a loop. Only where such a modal loop exists. An event watch is a Lua
callback that SDL runs on whichever thread pushes the event: on Android that is the Java UI
thread (touch, window events), and a callback entering the Lua state from a second thread
corrupts it (garbled errors, crashes on the first touch).

## `openURL`

Source: source/katsa/platform/sdl2/input.lua:155

    function Platform:openURL(url)

NO COMMENT

## `poll`

Source: source/katsa/platform/sdl2/events.lua:211

    function Platform:poll()

Iterator over translated events currently queued by the OS.

## `raise`

Source: source/katsa/platform/sdl2/windows.lua:278

    function Platform:raise()

Brings the window to the front and gives it the keyboard focus.

## `remember`

Source: source/katsa/platform/sdl2/windows.lua:25

    function Platform:remember(kind, a, b)

What the game itself asked for, per window id: SDL reports these moves and resizes with
the same numbers, which is how the live-resize watch tells them from a drag by the user.

## `restore`

Source: source/katsa/platform/sdl2/windows.lua:273

    function Platform:restore()

NO COMMENT

## `setAlwaysOnTop`

Source: source/katsa/platform/sdl2/windows.lua:223

    function Platform:setAlwaysOnTop(onTop)

SDL_SetWindowAlwaysOnTop needs SDL 2.0.16; older libraries keep the creation-time flag only.

## `setBordered`

Source: source/katsa/platform/sdl2/windows.lua:172

    function Platform:setBordered(bordered)

NO COMMENT

## `setBounds`

Source: source/katsa/platform/sdl2/windows.lua:42

    function Platform:setBounds(x, y, width, height)

Places the window (main, or the one a window object aimed the platform at) by its client
area in one operation. SDL's setSize and setPosition
each call SetWindowPos on Windows without SWP_NOZORDER (the z-order is applied again each
time) and leave the window half-changed in between, which the shell and the compositor
both see: a window animated through two calls per frame flickers and makes the taskbar
come and go. Here it is one call that keeps the z-order and does not activate. Other
platforms, and any failure, use the two SDL calls.

## `setClipboard`

Source: source/katsa/platform/sdl2/input.lua:151

    function Platform:setClipboard(text)

NO COMMENT

## `setContentScale`

Source: source/katsa/platform/sdl2/contentMethods.lua:26

    function Platform:setContentScale(options)

NO COMMENT

## `setCursor`

Source: source/katsa/platform/sdl2/input.lua:127

    function Platform:setCursor(cursor)

NO COMMENT

## `setCursorVisible`

Source: source/katsa/platform/sdl2/input.lua:66

    function Platform:setCursorVisible(visible)

NO COMMENT

## `setFullscreen`

Source: source/katsa/platform/sdl2/windows.lua:199

    function Platform:setFullscreen(mode)

mode: false (windowed), true or 'desktop' (borderless at desktop size), 'exclusive'.

## `setIcon`

Source: source/katsa/platform/sdl2/init.lua:541

    function Platform:setIcon(pixels, width, height)

Sets the window icon from straight RGBA8 pixels (`width * height * 4` bytes). SDL copies them,
so the caller keeps ownership of `pixels`.

## `setMinimumSize`

Source: source/katsa/platform/sdl2/windows.lua:283

    function Platform:setMinimumSize(width, height)

NO COMMENT

## `setMode`

Source: source/katsa/platform/sdl2/init.lua:270

    function Platform:setMode(width, height, flags)

flags: resizable, borderless, fullscreen ('desktop' | 'exclusive'), minwidth, minheight, vsync,
msaa, depth, stencil, highdpi, x, y, centered, title, srgb

## `setMouseGrab`

Source: source/katsa/platform/sdl2/input.lua:85

    function Platform:setMouseGrab(grabbed)

NO COMMENT

## `setMousePosition`

Source: source/katsa/platform/sdl2/input.lua:75

    function Platform:setMousePosition(x, y)

Moves the pointer; x, y are in the same units getMousePosition returns.

## `setOpacity`

Source: source/katsa/platform/sdl2/windows.lua:13

    function Platform:setOpacity(opacity)

Window opacity (0..1, the whole window) of the main window.

## `setOrientation`

Source: source/katsa/platform/sdl2/orientationMethods.lua:11

    function Platform:setOrientation(name, what)

`name`: 'Any', 'Landscape' or 'Portrait' (see Orientations); `what` names the caller in the error
for an unknown one. Returns true when the screen follows it now (Android); false where nothing
turns the window (desktop), with the setting kept for getOrientation.

## `setOwner`

Source: source/katsa/platform/sdl2/windows.lua:298

    function Platform:setOwner(raw, owner)

Makes `owner` the owner of `raw`: it stays above it, minimises with it and never fights the
other windows for the top of the z-order (unlike always-on-top, which lets every such window
flicker over the next one). Windows uses an owned window; X11 and Wayland a transient one.

## `setPosition`

Source: source/katsa/platform/sdl2/windows.lua:30

    function Platform:setPosition(x, y)

NO COMMENT

## `setRegion`

Source: source/katsa/platform/sdl2/windows.lua:463

    function Platform:setRegion(x, y, width, height)

Clips the window to a rectangle of its own client area (x, y, width, height in raw pixels);
without arguments the clip is removed. What lies outside is neither drawn nor hit. This is
how Godot hides the two extra pixels it adds to a fullscreen window so Windows does not
treat it as an exclusive fullscreen window (SetWindowRgn). Windows only; elsewhere it does
nothing and returns false. The system owns the region once it is set.

## `setRelativeMouse`

Source: source/katsa/platform/sdl2/input.lua:25

    function Platform:setRelativeMouse(enabled)

NO COMMENT

## `setResizable`

Source: source/katsa/platform/sdl2/windows.lua:180

    function Platform:setResizable(resizable)

NO COMMENT

## `setSize`

Source: source/katsa/platform/sdl2/windows.lua:152

    function Platform:setSize(width, height)

Window state of the main window, in raw pixels, with the names of Godot's DisplayServer.

## `setTaskbar`

Source: source/katsa/platform/sdl2/windows.lua:338

    function Platform:setTaskbar(raw, enabled)

An owned window has no taskbar button, and the taskbar's hover list shows only windows with
one. WS_EX_APPWINDOW gives it a button (grouped under the game's icon); the window is hidden
and shown once because Windows reads the style when a window becomes visible. Windows only:
other platforms list every window already.

## `setTextInput`

Source: source/katsa/platform/sdl2/input.lua:132

    function Platform:setTextInput(enabled)

NO COMMENT

## `setTitle`

Source: source/katsa/platform/sdl2/init.lua:525

    function Platform:setTitle(title)

NO COMMENT

## `setTransparent`

Source: source/katsa/platform/sdl2/windows.lua:414

    function Platform:setTransparent(enabled)

Per-pixel transparency of the main window. Linux and macOS compositors honour the alpha
channel of the framebuffer by themselves; on Windows the window must be told to blend with
the desktop (DWM), the way GLFW does it. Returns whether the call could be made.

## `setVSync`

Source: source/katsa/platform/sdl2/init.lua:377

    function Platform:setVSync(interval)

NO COMMENT

## `setVisible`

Source: source/katsa/platform/sdl2/windows.lua:255

    function Platform:setVisible(visible)

NO COMMENT

## `settle`

Source: source/katsa/platform/sdl2/windows.lua:565

    function Platform:settle()

Waits for the GL work queued on the shared context. Software rasterizers (llvmpipe) draw on
worker threads that still write to the window's surface; destroying the window before they
are done frees memory under them and crashes the process, sometimes only at exit.

## `showMessageBox`

Source: source/katsa/platform/sdl2/init.lua:482

    function Platform:showMessageBox(title, message, kind, buttons, attach, enter, escape)

Shows a system message box and waits for it. `kind` is the SDL icon flag (error 0x10, warning
0x20, information 0x40). Without buttons it returns whether the box was shown; with a list of
button labels it returns the 1-based index of the pressed one (nil when the box could not be
shown or was closed). `enter` and `escape` are button indexes answering those keys.

## `state`

Source: source/katsa/platform/sdl2/input.lua:10

    function Platform:state()

The table that keeps focus, visibility and pointer position of the window the calls are aimed
at: the platform itself for the main window, the window's record for any other.

## `swap`

Source: source/katsa/platform/sdl2/init.lua:473

    function Platform:swap()

NO COMMENT

## `target`

Source: source/katsa/platform/sdl2/windows.lua:359

    function Platform:target(raw)

Points the window calls (position, size, flags...) at `raw` without touching the GL context.
Callers restore the previous window with the same call.

## `toContent`

Source: source/katsa/platform/sdl2/contentMethods.lua:77

    function Platform:toContent(x, y)

A pointer position in window units to game units (unchanged when the content is not scaled).

## `translate`

Source: source/katsa/platform/sdl2/events.lua:50

    function Platform:translate(e)

NO COMMENT

## `translateEvent`

Source: source/katsa/platform/sdl2/events.lua:77

    function Platform:translateEvent(e, state)

One SDL event as { name, ... } for the window the calls are aimed at. `state` is the table
that keeps that window's focus, visibility and pointer position (the platform, or a window
record); a close request of the main window is a 'quit', of any other a 'close'.

## `translateFor`

Source: source/katsa/platform/sdl2/events.lua:39

    function Platform:translateFor(record, e)

Events of a window other than the main one are translated with the calls aimed at that window
(its size, its pointer scale) and wrapped: { 'window', id, { name, ... } }. The frame loop
hands them to katsa.window.deliver, which gives them to that window's scenes in the order
they came.

## `translateGamepad`

Source: source/katsa/platform/sdl2/gamepad.lua:106

    function Platform:translateGamepad(e)

Turns a controller event into a katsa event, or nil. Raw ids stay inside the platform;
katsa.gamepad wraps them in objects.

## `userStyles`

Source: source/katsa/platform/sdl2/windows.lua:323

    function Platform:userStyles()

user32's window style accessors (declared once; ffi.cdef raises on a repeated type).

## `windowIdOf`

Source: source/katsa/platform/sdl2/events.lua:13

    function Platform:windowIdOf(e)

Translates one SDL event to a katsa event table, or nil for events katsa ignores.
The id of the window an event was raised for, or nil for events that have none.
<!-- generated:end -->
