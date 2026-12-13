# katsa (root)

The root table: the engine's own runtime API (graphics, audio, physics, filesystem, ...). Modules load lazily on first access (`katsa.graphics`, `katsa.audio`, ...); heavy ones are only required when first touched. Version and argument helpers live here.

## Functions

| Function | Description |
| --- | --- |
| `katsa.attachPlatform(platform)` | Wires the core modules to a platform backend. |
| `katsa.errorhandler(message)` | Last-resort error handler: reports to stderr and exits with status 1. The engine installs a richer one. |
| `katsa.getVersion()` | Runtime version: major, minor, revision, codename. |
| `katsa.run()` | Default frame loop (games may replace katsa.run, as the engine does). |

## Game callbacks

`katsa.run()` calls these when the game defines them (assign a function to `katsa.<name>`). The engine's own host defines `load`, `update`, `draw`, `resize`, `filedropped` and `quit` and forwards them to the active scene; a plain game script can define any of them.

| Callback | Arguments | When |
| --- | --- | --- |
| `katsa.load(arguments, rawArguments)` | game arguments, raw `arg` table | Once, before the first frame. |
| `katsa.update(dt)` | seconds since the last frame | Every frame, before drawing. |
| `katsa.draw()` | — | Every frame while the window is active. |
| `katsa.quit()` | A scene may refuse to quit by returning true from its `quit` method (the top scene is asked; ask the player in it, with katsa.window.showMessageBox for instance). Windows, the profile and the scenes are released only once nobody refuses. |
| `katsa.resize(width, height)` | new size in content units | The window or content size changed. |
| `katsa.focus(focused)` | boolean | The window gained or lost focus. |
| `katsa.visible(visible)` | boolean | The window was shown or hidden (minimized). |
| `katsa.lowmemory()` | — | The OS reports low memory (mobile). |
| `katsa.filedropped(path)` | file path | A file was dropped on the window. |
| `katsa.keypressed(key, scancode, isRepeat)` | key names | A key went down; repeats arrive only while `katsa.keyboard` accepts them. |
| `katsa.keyreleased(key, scancode)` | key names | A key went up. |
| `katsa.textinput(text)` | UTF-8 text | Typed text. |
| `katsa.mousepressed(x, y, button, isTouch, clicks)` | content position, button index | A mouse button went down. |
| `katsa.mousereleased(x, y, button, isTouch, clicks)` | same | A mouse button went up. |
| `katsa.mousemoved(x, y, dx, dy, isTouch)` | position and movement | The mouse moved. |
| `katsa.wheelmoved(dx, dy)` | wheel movement | The wheel turned. |
| `katsa.touchpressed(id, x, y, dx, dy, pressure)` | finger id, content position | A finger touched down. |
| `katsa.touchmoved(id, x, y, dx, dy, pressure)` | same | A finger moved. |
| `katsa.touchreleased(id, x, y, dx, dy, pressure)` | same | A finger lifted. |
| `katsa.gamepadadded(id)` | gamepad id | A gamepad was connected. |
| `katsa.gamepadremoved(id)` | gamepad id | A gamepad was disconnected. |
| `katsa.gamepadpressed(id, button)` | gamepad id, button name | A gamepad button went down. |
| `katsa.gamepadreleased(id, button)` | same | A gamepad button went up. |
| `katsa.gamepadaxis(id, axis, value)` | gamepad id, axis name, value | A gamepad axis moved. |

### katsa.handlers

`katsa.handlers[name](...)` is the table the frame loop uses to deliver each event; it looks up `katsa[name]` and calls it when present. Replace one entry to intercept an event before the game sees it. Events of other windows arrive through `katsa.handlers.window(id, event)`.

### katsa.arg.parseGameArguments(argv)

Returns the game arguments of `argv`: everything after the game path (`katsa <game> --flag` gives `--flag`), and everything after a lone `--`. Options before the game path belong to the runtime.

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 11 of 25

[← katsa.image](image.md) · [Contents](../../book/README.md) · [katsa.keyboard →](keyboard.md)
<!-- /book:nav -->
