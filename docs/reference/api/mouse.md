# katsa.mouse

Mouse position, buttons and cursor.

pointer state.

## Functions

| Function | Description |
| --- | --- |
| `katsa.mouse.checkLanding(x, y)` | Warns once when the system placed the pointer somewhere other than the requested position. |
| `katsa.mouse.click(x, y, button)` | A full click: moves to x, y, presses now and releases at the start of the next frame. |
| `katsa.mouse.getCursor()` | Returns the cursor. |
| `katsa.mouse.getPosition()` | Returns the position. |
| `katsa.mouse.getRealPosition()` | The same pointer in window units, measured from this window's corner: it can be negative or beyond the window size while the pointer is outside. getPosition only knows what the window saw. |
| `katsa.mouse.getRelativeMode()` | Returns the relative mode. |
| `katsa.mouse.getScreenPosition()` | The pointer as the operating system has it, on the desktop in raw pixels. |
| `katsa.mouse.getSystemCursor(name)` | System cursors by name: arrow, ibeam, wait, crosshair, waitarrow, sizenwse, sizenesw, sizewe, sizens, sizeall, no, hand. Returns nil for an unknown name. |
| `katsa.mouse.getX()` | Returns the x. |
| `katsa.mouse.getY()` | Returns the y. |
| `katsa.mouse.isCursorSupported()` | Returns a boolean: cursor supported. |
| `katsa.mouse.isDown(...)` | Returns a boolean: down. |
| `katsa.mouse.isGrabbed()` | Returns a boolean: grabbed. |
| `katsa.mouse.isVisible()` | Returns a boolean: visible. |
| `katsa.mouse.move(x, y)` | Programmatic input, like katsa.keyboard.press: the same events and isDown state as the real thing. Positions are window units, as in getPosition. The pointer really moves there (so the cursor is seen at the point), and the event carries that point, wherever the user's pointer is. |
| `katsa.mouse.press(button, x, y)` | Presses `button` (1 left, 2 right, 3 middle) at x, y (default: where the pointer is). |
| `katsa.mouse.release(button, x, y)` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `katsa.mouse.setCursor(cursor)` | Sets the cursor. |
| `katsa.mouse.setGrabbed(grabbed)` | Confines the pointer to the window. |
| `katsa.mouse.setPlatform(p)` | Sets the platform. |
| `katsa.mouse.setPosition(x, y)` | Moves the pointer (window units, like getPosition). |
| `katsa.mouse.setRelativeMode(enabled)` | Sets the relative mode. |
| `katsa.mouse.setVisible(visible)` | Sets the visible. |
| `katsa.mouse.setX(x)` | Sets the x. |
| `katsa.mouse.setY(y)` | Sets the y. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 15 of 25

[← katsa.math](math.md) · [Contents](../../book/README.md) · [katsa.net →](net.md)
<!-- /book:nav -->
