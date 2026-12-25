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

Source: source/engine/scenes/runtime/host.lua:253

    function Host:canReuseWindowFrame()

A scene whose state has `canReuseWindowFrame()` (a static menu) lets the loop present the last
image again while nothing changed; `_paintRevision` is the UI revision that image was drawn at.
The Stats overlay animates by itself, so it always repaints.

## `capture`

Source: source/engine/scenes/runtime/capture.lua:132

    local function capture(host, options)

Screenshot of the next drawn frame. options: file (a PNG in the save directory) or
done(imageData), plus layers, camera, size (see the top of this file).

## `consume`

Source: source/engine/scenes/runtime/modules.lua:85

    function Methods:consume(hook, ...)

Calls the hook until one module returns true; true when a module took the event.

## `createPhysics2D`

Source: source/engine/scenes/runtime/host.lua:161

    function Host:createPhysics2D(options, ui)

NO COMMENT

## `createPhysics3D`

Source: source/engine/scenes/runtime/host.lua:165

    function Host:createPhysics3D(options)

NO COMMENT

## `draw`

Source: source/engine/scenes/runtime/host.lua:213

    function Host:draw()

NO COMMENT

## `drawCaptures`

Source: source/engine/scenes/runtime/capture.lua:275

    function Host:drawCaptures()

After the scene drew its frame: pending screenshots and the recording's share.

## `emit`

Source: source/engine/scenes/runtime/modules.lua:75

    function Methods:emit(hook, ...)

Calls the hook on every module.

## `enter`

Source: source/engine/scenes/runtime/host.lua:261

    function Host:enter()

NO COMMENT

## `exit`

Source: source/engine/scenes/runtime/host.lua:389

    function Host:exit()

Leaving the scene: modules close their panels, input and audio stop, application time resets.

## `gamepadpressed`

Source: source/engine/scenes/runtime/host.lua:345

    function Host:gamepadpressed(pad, button)

NO COMMENT

## `gamepadreleased`

Source: source/engine/scenes/runtime/host.lua:351

    function Host:gamepadreleased(pad, button)

NO COMMENT

## `getRecording`

Source: source/engine/scenes/runtime/capture.lua:270

    function Host:getRecording()

The recording in progress, or nil.

## `keypressed`

Source: source/engine/scenes/runtime/host.lua:311

    function Host:keypressed(key)

NO COMMENT

## `keyreleased`

Source: source/engine/scenes/runtime/host.lua:335

    function Host:keyreleased(key)

NO COMMENT

## `lazyField`

Source: source/engine/scenes/runtime/host.lua:42

    function Host:lazyField(key, build)

NO COMMENT

## `load`

Source: source/engine/scenes/runtime/host.lua:79

    function Host:load()

options.prefab: the scene is loaded only to be packed (source/engine/scenes/package/packed): nothing is
drawn, so it gets no renderer or overlays, and `baseline` remembers what the host itself put into
the world before the scene's create script ran.

## `module`

Source: source/engine/scenes/runtime/modules.lua:48

    function Methods:module(name)

The installed module with this name, or nil when it is not installed.

## `mousebutton`

Source: source/engine/scenes/runtime/host.lua:340

    function Host:mousebutton(button, down)

NO COMMENT

## `new`

Source: source/engine/scenes/runtime/host.lua:58

    function Host.new(manager, package, options)

NO COMMENT

## `onResize`

Source: source/engine/scenes/runtime/modules.lua:55

    function Methods:onResize(callback)

Runs `callback(width, height)` whenever the scene is resized (the 2D layer is fitted by then).
It is a small module of its own, so it goes away with the scene; the returned function takes it
out earlier.

## `pause`

Source: source/engine/scenes/runtime/host.lua:372

    function Host:pause()

NO COMMENT

## `pointercancelled`

Source: source/engine/scenes/runtime/host.lua:306

    function Host:pointercancelled(id)

NO COMMENT

## `pointermoved`

Source: source/engine/scenes/runtime/host.lua:292

    function Host:pointermoved(id, x, y, dx, dy)

NO COMMENT

## `pointerpressed`

Source: source/engine/scenes/runtime/host.lua:284

    function Host:pointerpressed(id, x, y)

NO COMMENT

## `pointerreleased`

Source: source/engine/scenes/runtime/host.lua:300

    function Host:pointerreleased(id, x, y)

NO COMMENT

## `preparePresentation`

Source: source/engine/scenes/runtime/host.lua:154

    function Host:preparePresentation()

Announces that the scene's content is built so modules can attach their UI ('presentation').
The host does it after `create`; a scene whose private UI must come first calls it from `create`
itself. Only the first call counts.

## `record`

Source: source/engine/scenes/runtime/capture.lua:155

    local function record(host, options)

Starts a recording. options: file (required; its extension picks the format), fps (30),
quality (0..1, 0.75), bitrate (bits per second, instead of quality), audio (true or
{ volume, rate, channels }), layers, camera, size, done(ok, message) when the file is written.

## `release`

Source: source/engine/scenes/runtime/host.lua:396

    function Host:release()

NO COMMENT

## `releaseCaptures`

Source: source/engine/scenes/runtime/capture.lua:289

    function Host:releaseCaptures()

Scene release: a recording still running is written out, capture objects are freed.

## `resize`

Source: source/engine/scenes/runtime/host.lua:267

    function Host:resize(width, height)

NO COMMENT

## `resume`

Source: source/engine/scenes/runtime/host.lua:378

    function Host:resume()

NO COMMENT

## `suspend`

Source: source/engine/scenes/runtime/host.lua:384

    function Host:suspend()

The scene is frozen under a key (manager:freeze): its services pause until it is thawed.

## `textinput`

Source: source/engine/scenes/runtime/host.lua:329

    function Host:textinput(text)

NO COMMENT

## `update`

Source: source/engine/scenes/runtime/host.lua:178

    function Host:update(dt, realDt)

The scene's lifecycle: the first frames of every scene go through the same stages, timed by the
profiler (`Input`, `Node/gameplay/physics update`, `Audio`, `Scene update`).

## `updateWallTime`

Source: source/engine/scenes/runtime/frame.lua:20

    function class:updateWallTime(wallDt, dt)

Focused frames: what moves in wall time and so must not slow with TimeScale. The scene's
own World2D (scrolling, video) and the UI of billboards, which has no scene to step it.

## `wheelmoved`

Source: source/engine/scenes/runtime/host.lua:355

    function Host:wheelmoved(x, y)

NO COMMENT
<!-- generated:end -->
