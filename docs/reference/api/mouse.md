# katsa.mouse

Mouse position, buttons and cursor.

pointer state.

## Functions

| Function | Description |
| --- | --- |
| `katsa.mouse.checkLanding(x, y)` | Host check that a warped cursor really arrived at x, y (logical pixels); reports once when the system moved it elsewhere. Games do not call it. |
| `katsa.mouse.click(x, y, button)` | A full click: moves to x, y, presses now and releases at the start of the next frame. |
| `katsa.mouse.getCursor()` | Returns the active cursor object, the one last given to setCursor (an arrow by default). |
| `katsa.mouse.getPosition()` | Returns the pointer position in logical window pixels, x then y. |
| `katsa.mouse.getRealPosition()` | The same pointer in window units, measured from this window's corner: it can be negative or beyond the window size while the pointer is outside. getPosition only knows what the window saw. |
| `katsa.mouse.getRelativeMode()` | Returns true while relative mode is on (the cursor is hidden and only movement deltas arrive). |
| `katsa.mouse.getScreenPosition()` | The pointer as the operating system has it, on the desktop in raw pixels. |
| `katsa.mouse.getSystemCursor(name)` | System cursors by name: arrow, ibeam, wait, crosshair, waitarrow, sizenwse, sizenesw, sizewe, sizens, sizeall, no, hand. Returns nil for an unknown name. |
| `katsa.mouse.getX()` | Returns the horizontal pointer position in logical window pixels. |
| `katsa.mouse.getY()` | Returns the vertical pointer position in logical window pixels. |
| `katsa.mouse.isCursorSupported()` | Returns true: system cursors are available on every platform this runtime targets. |
| `katsa.mouse.isDown(...)` | Returns true when any of the given buttons is held (1 left, 2 right, 3 middle), a real one or one pressed through katsa.mouse.press. |
| `katsa.mouse.isGrabbed()` | Returns true while the mouse is confined to the window (see setGrabbed). |
| `katsa.mouse.isVisible()` | Returns true while the cursor is shown. |
| `katsa.mouse.move(x, y)` | Programmatic input, like katsa.keyboard.press: the same events and isDown state as the real thing. Positions are window units, as in getPosition. The pointer really moves there (so the cursor is seen at the point), and the event carries that point, wherever the user's pointer is. |
| `katsa.mouse.press(button, x, y)` | Presses `button` (1 left, 2 right, 3 middle) at x, y (default: where the pointer is). |
| `katsa.mouse.release(button, x, y)` | Programmatic input: releases a button that press held and pushes the mousereleased event. The button defaults to 1 and the position to the current pointer. |
| `katsa.mouse.setCursor(cursor)` | Sets the cursor shape from a cursor object (katsa.mouse.getSystemCursor); nil restores the arrow. |
| `katsa.mouse.setGrabbed(grabbed)` | Confines the pointer to the window. |
| `katsa.mouse.setPlatform(p)` | Connects the window layer that reads the real mouse. Called once by the host at start; games do not call it. |
| `katsa.mouse.setPosition(x, y)` | Moves the pointer (window units, like getPosition). |
| `katsa.mouse.setRelativeMode(enabled)` | Turns relative mode on or off. On hides the cursor and keeps it centred while mousemoved delivers raw deltas, the mode of first-person cameras. |
| `katsa.mouse.setVisible(visible)` | Shows or hides the cursor. |
| `katsa.mouse.setX(x)` | Moves the cursor horizontally to x (logical window pixels), keeping y. |
| `katsa.mouse.setY(y)` | Moves the cursor vertically to y (logical window pixels), keeping x. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 15 of 25

[← katsa.math](math.md) · [Contents](../../book/README.md) · [katsa.net →](net.md)
<!-- /book:nav -->
