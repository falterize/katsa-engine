# katsa.mouse

Low-level API `katsa.mouse`.

## `checkLanding`

Source: source/katsa/core/input/mouse.lua:63

    function Mouse.checkLanding(x, y)

NO COMMENT

## `click`

Source: source/katsa/core/input/mouse.lua:104

    function Mouse.click(x, y, button)

A full click: moves to x, y, presses now and releases at the start of the next frame.

## `getCursor`

Source: source/katsa/core/input/mouse.lua:159

    function Mouse.getCursor()

NO COMMENT

## `getPosition`

Source: source/katsa/core/input/mouse.lua:11

    function Mouse.getPosition()

NO COMMENT

## `getRealPosition`

Source: source/katsa/core/input/mouse.lua:31

    function Mouse.getRealPosition()

The same pointer in window units, measured from this window's corner: it can be negative or
beyond the window size while the pointer is outside. getPosition only knows what the window saw.

## `getRelativeMode`

Source: source/katsa/core/input/mouse.lua:115

    function Mouse.getRelativeMode()

NO COMMENT

## `getScreenPosition`

Source: source/katsa/core/input/mouse.lua:25

    function Mouse.getScreenPosition()

The pointer as the operating system has it, on the desktop in raw pixels.

## `getSystemCursor`

Source: source/katsa/core/input/mouse.lua:151

    function Mouse.getSystemCursor(name)

System cursors by name: arrow, ibeam, wait, crosshair, waitarrow, sizenwse, sizenesw, sizewe,
sizens, sizeall, no, hand. Returns nil for an unknown name.

## `getX`

Source: source/katsa/core/input/mouse.lua:15

    function Mouse.getX()

NO COMMENT

## `getY`

Source: source/katsa/core/input/mouse.lua:19

    function Mouse.getY()

NO COMMENT

## `isCursorSupported`

Source: source/katsa/core/input/mouse.lua:163

    function Mouse.isCursorSupported()

NO COMMENT

## `isDown`

Source: source/katsa/core/input/mouse.lua:38

    function Mouse.isDown(...)

NO COMMENT

## `isGrabbed`

Source: source/katsa/core/input/mouse.lua:145

    function Mouse.isGrabbed()

NO COMMENT

## `isVisible`

Source: source/katsa/core/input/mouse.lua:123

    function Mouse.isVisible()

NO COMMENT

## `move`

Source: source/katsa/core/input/mouse.lua:51

    function Mouse.move(x, y)

Programmatic input, like katsa.keyboard.press: the same events and isDown state as the real
thing. Positions are window units, as in getPosition. The pointer really moves there (so the
cursor is seen at the point), and the event carries that point, wherever the user's pointer is.

## `press`

Source: source/katsa/core/input/mouse.lua:83

    function Mouse.press(button, x, y)

Presses `button` (1 left, 2 right, 3 middle) at x, y (default: where the pointer is).

## `release`

Source: source/katsa/core/input/mouse.lua:94

    function Mouse.release(button, x, y)

NO COMMENT

## `setCursor`

Source: source/katsa/core/input/mouse.lua:155

    function Mouse.setCursor(cursor)

NO COMMENT

## `setGrabbed`

Source: source/katsa/core/input/mouse.lua:141

    function Mouse.setGrabbed(grabbed)

Confines the pointer to the window.

## `setPlatform`

Source: source/katsa/core/input/mouse.lua:7

    function Mouse.setPlatform(p)

NO COMMENT

## `setPosition`

Source: source/katsa/core/input/mouse.lua:128

    function Mouse.setPosition(x, y)

Moves the pointer (window units, like getPosition).

## `setRelativeMode`

Source: source/katsa/core/input/mouse.lua:111

    function Mouse.setRelativeMode(enabled)

NO COMMENT

## `setVisible`

Source: source/katsa/core/input/mouse.lua:119

    function Mouse.setVisible(visible)

NO COMMENT

## `setX`

Source: source/katsa/core/input/mouse.lua:132

    function Mouse.setX(x)

NO COMMENT

## `setY`

Source: source/katsa/core/input/mouse.lua:136

    function Mouse.setY(y)

NO COMMENT
