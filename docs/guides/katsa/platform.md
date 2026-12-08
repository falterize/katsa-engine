# katsa runtime layer

`source/katsa` is the engine's platform layer. The engine only talks to the global `katsa.*` API.

| Module | Folder | Content |
| --- | --- | --- |
| `katsa.filesystem`, `data`, `timer`, `math`, `window`, `keyboard`, `mouse`, `event`, `system` | `core/` | Virtual filesystem over directories and archives, hashing/encoding, clock, input |
| archives | `core/archive.lua`, `inflate.lua`, `sevenZip.lua`, `lzma.lua` | ZIP/`.katsa` (DEFLATE), TAR, 7z (stored, LZMA, LZMA2) |
| `katsa.graphics` | `graphics/` | State, transforms, canvases, shaders, meshes, fonts, sprite batches; one category per file |
| `katsa.audio`, `katsa.sound` | `audio/`, `sound.lua` | Sources, listener, effects; OpenAL driver with a silent fallback (`KATSA_AUDIO=null`) |
| `katsa.physics` | `physics/` | Box2D bindings: world, body, fixture, shape, joint, contact |
| platform | `platform/` | SDL2 window and GL context, headless EGL for tests and servers |
| host | `host/` | Program start for `katsa game.katsa` and for fused executables |

Platform notes: LuaJIT cannot run an FFI callback from compiled code, so the physics
methods that enter native code which may call Lua back (`World:update`, destroying bodies, fixtures
and joints) are excluded from the JIT. Box2D is built with `NDEBUG`; degenerate polygons become
Box2D's unit box instead of aborting the process.

## Targets

| Target | API | Used for |
| --- | --- | --- |
| `desktop` | OpenGL 3.3 core | Windows, Linux |
| `es` | OpenGL ES 3.0 | Android |

Both targets are validated in CI-style runs through Mesa llvmpipe: `luajit validation/tests/katsa/run.lua`.

## Headless platform

`source.katsa.platform.headlessEgl` creates an offscreen EGL context (surfaceless display, no window, no
config required) for dedicated servers, tests and tools.

```lua
local Headless = require('source.katsa.platform.headlessEgl')
local platform, reason = Headless.new('desktop') -- or 'es'
assert(platform, reason)
local address = platform:getProcAddress('glCreateShader')
platform:close()
```

A platform object exposes `target`, `getProcAddress(name)` and `close()`. Window backends (GLFW on
desktop, EGL on Android) implement the same three members plus presentation and input.

## Starting programs

`katsa.process` starts another program and watches it; the engine uses it to run the game again as a
dedicated server.

```lua
local child = katsa.process.spawn({
    command = katsa.process.getLaunchCommand({ '--scene', 'myGame', '--server', '7777' }),
    console = true, -- Windows: the child gets its own console window
    log = 'server.log', -- POSIX: file that receives its output
})
if child and child:isRunning() then child:kill() end
```

To open another scene in a window of its own, start it as a program:

```lua
local child = katsa.process.openScene('myTool', {
    width = 480, height = 270,      -- the child's window, raw pixels
    x = 100, y = 80,                -- optional position
    title = 'Tools', borderless = true,
    args = { '--connect', '127.0.0.1:7777' },   -- more game arguments, if any
})
if child then print(child:isRunning()); child:kill() end
```

`source` is a scene id, folder or archive, as for `--scene`. The child is a program of its own: its
own window, scene manager, debug menu, clock and pause, with nothing shared with the parent (no
OpenGL context, no memory), so it cannot take the parent down and runs on another core. Talk to it
through `katsa.net` or a file. The window options are plain command line arguments
(`--window-size 480x270`, `--window-position 100,80`, `--window-title Tools`,
`--window-borderless`) that any program started with `katsa <game>` understands. Not available on
phones. For a window that lives inside the program (shared GL context, closes with it, stays above
the main window) use `katsa.window.create` and `window:runScene`
([Windows](windows.md)).

`getLaunchCommand(extra)` is the command that started this process (executable, dev launcher script,
game path) plus `extra` arguments. `katsa.process.isSupported()` is false on phones. Windows uses
`CreateProcessW`, Linux and macOS `posix_spawnp`, both through ffi. `katsa.process.attachConsole()`
gives a runtime built without a console (`KATSA_GUI`) one. The Windows paths are not tested in the
Linux sandbox.

## Shader translation

`source.katsa.graphics.shaderTranslator.translate(source, { target = 'desktop' | 'es', renderTargets = n })`
turns a shader-dialect shader into separate vertex and pixel GLSL:

* One source holds both stages behind `#ifdef STAGE_VERTEX` / `#ifdef STAGE_PIXEL`, as in katsa. User code goes to the stage
  whose entry point (`vec4 position(...)`, `vec4 effect(...)`) it defines; the other stage uses the default.
* `varying`, `attribute`, `extern`, `Image`, `ArrayImage`, `CubeImage`, `VolumeImage`, `Texel` and `number`
  are supported. `#pragma language glsl1` additionally maps `texture2D`/`texture3D`/`textureCube`.
* Built-ins: `VertexPosition`, `VertexTexCoord`, `VertexColor` (locations 0..2), `TransformMatrix`,
  `ProjectionMatrix`, `TransformProjectionMatrix`, `NormalMatrix`, `ConstantColor`, `katsa_ScreenSize`,
  `katsa_PixelCoord`, `katsa_PointSize`, `katsa_VertexID`, `katsa_InstanceID`.
* Custom `attribute` declarations get explicit locations from 3 in declaration order; the result carries
  `attributes[name] = { location, type }` and `attributeOrder`, so the vertex layout never depends on driver
  queries.
* On `es` every stage declares `highp` defaults, which avoids vertex/pixel precision mismatches on GLES drivers.
  This replaces the former Android shader fix.
* `katsa_Canvases[]` (multiple render targets) declares `renderTargets` outputs (default 4).
* Errors return `nil, message`; driver compile errors are reported by `glShaderCheck`.

Not translated: gamma correction of vertex colors (the window backend will decide the colour space) and the
raw `void position()` / `void effect()` style.

## Verification

`validation/tests/katsa/run.lua` runs 109 checks: translator unit tests, plus every project shader compiled and
linked on both targets (included libraries and material hooks are exempt). Fifty-one shader variants produced
by the engine during `katsa . --test` were also compiled once on both targets without errors.

## katsa.mouse

Pointer API (window units, the same as `getPosition`):

| Call | Meaning |
| --- | --- |
| `getPosition()`, `getX()`, `getY()` | Pointer position |
| `setPosition(x, y)`, `setX(x)`, `setY(y)` | Warp the pointer (needs pointer focus) |
| `getRealPosition()`, `getScreenPosition()` | Where the system's pointer really is: in window units from this window's corner (negative or beyond the size while outside), and on the desktop in raw pixels. `getPosition` is only what the window last saw, which is stale after the pointer was outside it or the window lost focus |
| `isDown(button, ...)` | Button state, 1 left, 2 right, 3 middle |
| `move(x, y)`, `press(button, x, y)`, `release(button, x, y)`, `click(x, y, button)` | Programmatic input, see below |
| `setRelativeMode(on)`, `getRelativeMode()` | Captured pointer; `mousemoved` carries `dx, dy` |
| `setVisible(on)`, `isVisible()` | Cursor visibility (really queried) |
| `setGrabbed(on)`, `isGrabbed()` | Confine the pointer to the window |
| `getSystemCursor(name)`, `setCursor(cursor)`, `getCursor()` | System cursors: `arrow ibeam wait crosshair waitarrow sizenwse sizenesw sizewe sizens sizeall no hand`; `setCursor(nil)` restores the arrow |

Callbacks `mousepressed`, `mousereleased`, `mousemoved(x, y, dx, dy, istouch)` and `wheelmoved`
carry window units. Custom image cursors (`newCursor`) are not implemented yet.

## Programmatic input

Code can press keys and click the mouse as if the user did. The calls queue the same events a real
device does (`keypressed`, `keyreleased`, `mousemoved`, `mousepressed`, `mousereleased`) and update
the state that `isDown` reads, so the game cannot tell the difference. They work the same on
every platform and need no OS permission.

| Call | Meaning |
| --- | --- |
| `katsa.keyboard.press(key)` / `release(key)` | Hold / let go of a key (`'space'`, `'return'`, `'a'`...) |
| `katsa.keyboard.tap(key)` | Press now, release at the start of the next frame |
| `katsa.mouse.move(x, y)` | Move the pointer to a point (it really moves there) and queue `mousemoved` |
| `katsa.mouse.press(button, x, y)` / `release(button, x, y)` | Button 1 left, 2 right, 3 middle; the point is optional (default: where the pointer is) |
| `katsa.mouse.click(x, y, button)` | Move, press now, release next frame (button defaults to 1) |
| `katsa.event.defer(fn)` | Run `fn` at the start of the next frame's pump |

Points are window units, the same as `getPosition`. The pointer is moved by the operating system, which can place it elsewhere than asked (display scaling, window frames); `move` checks with `getRealPosition` and logs a warning once with both points if it is off by more than 2 units. To click a UI node, aim at its middle:

```lua
local x, y = button:getPixelPosition()
local width, height = button:getPixelSize()
katsa.mouse.click(x + width / 2, y + height / 2)   -- the button gets a real press at its own position

katsa.keyboard.tap('escape')                       -- the same path as pressing Escape
```

The click lands on whatever is at the point, so a missed aim presses nothing. The scene
`appShowcase` uses it: its pointer is led to the close button and clicked, and the application
closes through the button's own handler.

<!-- book:nav -->
---
**Katsa book** · chapter 13, Notes and limits · page 4 of 10

[← Background execution and time scale](../development/backgroundExecution.md) · [Contents](../../book/README.md) · [Windows: transparency and extra OS windows →](windows.md)
<!-- /book:nav -->
