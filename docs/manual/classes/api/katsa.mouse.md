# katsa.mouse

*API module*

Mouse position and buttons.

<!-- generated:begin -->
Low-level API `katsa.mouse`.

## `checkLanding`

Source: source/katsa/core/input/mouse.lua:72

    function Mouse.checkLanding(x, y)

Host check that a warped cursor really arrived at x, y (logical pixels); reports once when the
system moved it elsewhere. Games do not call it.

## `click`

Source: source/katsa/core/input/mouse.lua:115

    function Mouse.click(x, y, button)

A full click: moves to x, y, presses now and releases at the start of the next frame.

## `getCursor`

Source: source/katsa/core/input/mouse.lua:180

    function Mouse.getCursor()

Returns the active cursor object, the one last given to setCursor (an arrow by default).

## `getPosition`

Source: source/katsa/core/input/mouse.lua:14

    function Mouse.getPosition()

Returns the pointer position in logical window pixels, x then y.

## `getRealPosition`

Source: source/katsa/core/input/mouse.lua:36

    function Mouse.getRealPosition()

The same pointer in window units, measured from this window's corner: it can be negative or
beyond the window size while the pointer is outside. getPosition only knows what the window saw.

## `getRelativeMode`

Source: source/katsa/core/input/mouse.lua:129

    function Mouse.getRelativeMode()

Returns true while relative mode is on (the cursor is hidden and only movement deltas arrive).

## `getScreenPosition`

Source: source/katsa/core/input/mouse.lua:30

    function Mouse.getScreenPosition()

The pointer as the operating system has it, on the desktop in raw pixels.

## `getSystemCursor`

Source: source/katsa/core/input/mouse.lua:170

    function Mouse.getSystemCursor(name)

System cursors by name: arrow, ibeam, wait, crosshair, waitarrow, sizenwse, sizenesw, sizewe,
sizens, sizeall, no, hand. Returns nil for an unknown name.

## `getX`

Source: source/katsa/core/input/mouse.lua:19

    function Mouse.getX()

Returns the horizontal pointer position in logical window pixels.

## `getY`

Source: source/katsa/core/input/mouse.lua:24

    function Mouse.getY()

Returns the vertical pointer position in logical window pixels.

## `isCursorSupported`

Source: source/katsa/core/input/mouse.lua:185

    function Mouse.isCursorSupported()

Returns true: system cursors are available on every platform this runtime targets.

## `isDown`

Source: source/katsa/core/input/mouse.lua:45

    function Mouse.isDown(...)

Returns true when any of the given buttons is held (1 left, 2 right, 3 middle), a real one or one
pressed through katsa.mouse.press.

## `isGrabbed`

Source: source/katsa/core/input/mouse.lua:164

    function Mouse.isGrabbed()

Returns true while the mouse is confined to the window (see setGrabbed).

## `isVisible`

Source: source/katsa/core/input/mouse.lua:139

    function Mouse.isVisible()

Returns true while the cursor is shown.

## `move`

Source: source/katsa/core/input/mouse.lua:58

    function Mouse.move(x, y)

Programmatic input, like katsa.keyboard.press: the same events and isDown state as the real
thing. Positions are window units, as in getPosition. The pointer really moves there (so the
cursor is seen at the point), and the event carries that point, wherever the user's pointer is.

## `press`

Source: source/katsa/core/input/mouse.lua:92

    function Mouse.press(button, x, y)

Presses `button` (1 left, 2 right, 3 middle) at x, y (default: where the pointer is).

## `release`

Source: source/katsa/core/input/mouse.lua:105

    function Mouse.release(button, x, y)

Programmatic input: releases a button that press held and pushes the mousereleased event. The
button defaults to 1 and the position to the current pointer.

## `setCursor`

Source: source/katsa/core/input/mouse.lua:175

    function Mouse.setCursor(cursor)

Sets the cursor shape from a cursor object (katsa.mouse.getSystemCursor); nil restores the arrow.

## `setGrabbed`

Source: source/katsa/core/input/mouse.lua:159

    function Mouse.setGrabbed(grabbed)

Confines the pointer to the window.

## `setPlatform`

Source: source/katsa/core/input/mouse.lua:9

    function Mouse.setPlatform(p)

Connects the window layer that reads the real mouse. Called once by the host at start; games do
not call it.

## `setPosition`

Source: source/katsa/core/input/mouse.lua:144

    function Mouse.setPosition(x, y)

Moves the pointer (window units, like getPosition).

## `setRelativeMode`

Source: source/katsa/core/input/mouse.lua:124

    function Mouse.setRelativeMode(enabled)

Turns relative mode on or off. On hides the cursor and keeps it centred while mousemoved delivers
raw deltas, the mode of first-person cameras.

## `setVisible`

Source: source/katsa/core/input/mouse.lua:134

    function Mouse.setVisible(visible)

Shows or hides the cursor.

## `setX`

Source: source/katsa/core/input/mouse.lua:149

    function Mouse.setX(x)

Moves the cursor horizontally to x (logical window pixels), keeping y.

## `setY`

Source: source/katsa/core/input/mouse.lua:154

    function Mouse.setY(y)

Moves the cursor vertically to y (logical window pixels), keeping x.
<!-- generated:end -->
