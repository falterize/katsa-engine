# engine.scenes.runtime.host

*Модуль API*

Хост, запускающий сцену: окно, инструменты, тайминг и панель инструментов.

<!-- generated:begin -->
Engine module `source.engine.scenes.runtime.host`.

## `beginFrame`

Source: source/engine/scenes/runtime/frame.lua:10

    function class:beginFrame(dt, realDt)

Records the frame times; returns the wall-clock delta and whether the window is focused.
An unfocused frame runs only the scene's `update`: the HUD, input, camera and audio work
waits, and the scene decides what else to skip with `scene.focused`.

## `canReuseWindowFrame`

Source: source/engine/scenes/runtime/host.lua:218

    function Host:canReuseWindowFrame()

A scene whose state has `canReuseWindowFrame()` (a static menu) lets the loop present the last
image again while nothing changed; `_paintRevision` is the UI revision that image was drawn at.
The Stats overlay animates by itself, so it always repaints.

## `consume`

Source: source/engine/scenes/runtime/modules.lua:84

    function Methods:consume(hook, ...)

Calls the hook until one module returns true; true when a module took the event.

## `createPhysics2D`

Source: source/engine/scenes/runtime/host.lua:129

    function Host:createPhysics2D(options, ui)

NO COMMENT

## `createPhysics3D`

Source: source/engine/scenes/runtime/host.lua:133

    function Host:createPhysics3D(options)

NO COMMENT

## `draw`

Source: source/engine/scenes/runtime/host.lua:181

    function Host:draw()

NO COMMENT

## `emit`

Source: source/engine/scenes/runtime/modules.lua:74

    function Methods:emit(hook, ...)

Calls the hook on every module.

## `enter`

Source: source/engine/scenes/runtime/host.lua:226

    function Host:enter()

NO COMMENT

## `exit`

Source: source/engine/scenes/runtime/host.lua:348

    function Host:exit()

Leaving the scene: modules close their panels, input and audio stop, application time resets.

## `gamepadpressed`

Source: source/engine/scenes/runtime/host.lua:310

    function Host:gamepadpressed(pad, button)

NO COMMENT

## `gamepadreleased`

Source: source/engine/scenes/runtime/host.lua:316

    function Host:gamepadreleased(pad, button)

NO COMMENT

## `keypressed`

Source: source/engine/scenes/runtime/host.lua:276

    function Host:keypressed(key)

NO COMMENT

## `keyreleased`

Source: source/engine/scenes/runtime/host.lua:300

    function Host:keyreleased(key)

NO COMMENT

## `load`

Source: source/engine/scenes/runtime/host.lua:53

    function Host:load()

options.prefab: the scene is loaded only to be packed (source/engine/scenes/package/packed): nothing is
drawn, so it gets no renderer or overlays, and `baseline` remembers what the host itself put into
the world before the scene's create script ran.

## `module`

Source: source/engine/scenes/runtime/modules.lua:47

    function Methods:module(name)

The installed module with this name, or nil when it is not installed.

## `mousebutton`

Source: source/engine/scenes/runtime/host.lua:305

    function Host:mousebutton(button, down)

NO COMMENT

## `new`

Source: source/engine/scenes/runtime/host.lua:32

    function Host.new(manager, package, options)

NO COMMENT

## `onResize`

Source: source/engine/scenes/runtime/modules.lua:54

    function Methods:onResize(callback)

Runs `callback(width, height)` whenever the scene is resized (the 2D layer is fitted by then).
It is a small module of its own, so it goes away with the scene; the returned function takes it
out earlier.

## `pause`

Source: source/engine/scenes/runtime/host.lua:337

    function Host:pause()

NO COMMENT

## `pointercancelled`

Source: source/engine/scenes/runtime/host.lua:271

    function Host:pointercancelled(id)

NO COMMENT

## `pointermoved`

Source: source/engine/scenes/runtime/host.lua:257

    function Host:pointermoved(id, x, y, dx, dy)

NO COMMENT

## `pointerpressed`

Source: source/engine/scenes/runtime/host.lua:249

    function Host:pointerpressed(id, x, y)

NO COMMENT

## `pointerreleased`

Source: source/engine/scenes/runtime/host.lua:265

    function Host:pointerreleased(id, x, y)

NO COMMENT

## `preparePresentation`

Source: source/engine/scenes/runtime/host.lua:122

    function Host:preparePresentation()

Announces that the scene's content is built so modules can attach their UI ('presentation').
The host does it after `create`; a scene whose private UI must come first calls it from `create`
itself. Only the first call counts.

## `release`

Source: source/engine/scenes/runtime/host.lua:355

    function Host:release()

NO COMMENT

## `resize`

Source: source/engine/scenes/runtime/host.lua:232

    function Host:resize(width, height)

NO COMMENT

## `resume`

Source: source/engine/scenes/runtime/host.lua:343

    function Host:resume()

NO COMMENT

## `textinput`

Source: source/engine/scenes/runtime/host.lua:294

    function Host:textinput(text)

NO COMMENT

## `update`

Source: source/engine/scenes/runtime/host.lua:146

    function Host:update(dt, realDt)

The scene's lifecycle: the first frames of every scene go through the same stages, timed by the
profiler (`Input`, `Node/gameplay/physics update`, `Audio`, `Scene update`).

## `updateWallTime`

Source: source/engine/scenes/runtime/frame.lua:20

    function class:updateWallTime(wallDt, dt)

Focused frames: what moves in wall time and so must not slow with TimeScale. The scene's
own World2D (scrolling, video) and the UI of billboards, which has no scene to step it.

## `wheelmoved`

Source: source/engine/scenes/runtime/host.lua:320

    function Host:wheelmoved(x, y)

NO COMMENT
<!-- generated:end -->
