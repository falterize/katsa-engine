# katsa

*Модуль API*

Таблица `katsa`: API среды выполнения, на которой висят все остальные модули `katsa.*`.

<!-- generated:begin -->
The `katsa` table itself.

## `attachPlatform`

Source: ./source/katsa/init.lua:143

    function katsa.attachPlatform(platform)

Wires the core modules to a platform backend.

## `draw`

Source: source/engine/scenes/startup/bootstrap.lua:258

    function katsa.draw()

NO COMMENT

## `errorhandler`

Source: validation/tests/versions/v107/physics2D.lua:10

    katsa.errorhandler = function(message)

NO COMMENT

## `filedropped`

Source: source/engine/scenes/startup/bootstrap.lua:230

    function katsa.filedropped(file)

NO COMMENT

## `focus`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `gamepadadded`

Source: source/engine/scenes/startup/bootstrap.lua:344

    katsa[name] = function(...)

NO COMMENT

## `gamepadaxis`

Source: source/engine/scenes/startup/bootstrap.lua:344

    katsa[name] = function(...)

NO COMMENT

## `gamepadpressed`

Source: source/engine/scenes/startup/bootstrap.lua:344

    katsa[name] = function(...)

NO COMMENT

## `gamepadreleased`

Source: source/engine/scenes/startup/bootstrap.lua:344

    katsa[name] = function(...)

NO COMMENT

## `gamepadremoved`

Source: source/engine/scenes/startup/bootstrap.lua:344

    katsa[name] = function(...)

NO COMMENT

## `getVersion`

Source: ./source/katsa/init.lua:51

    function katsa.getVersion()

Runtime version: major, minor, revision, codename.

## `keypressed`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `keyreleased`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `load`

Source: source/engine/scenes/startup/bootstrap.lua:71

    function katsa.load(arguments)

NO COMMENT

## `mousemoved`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `mousepressed`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `mousereleased`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `quit`

Source: source/engine/scenes/startup/bootstrap.lua:352

    function katsa.quit()

A scene may refuse to quit by returning true from its `quit` method (the top scene is
asked; ask the player in it, with katsa.window.showMessageBox for instance). Windows, the
profile and the scenes are released only once nobody refuses.

## `resize`

Source: source/engine/scenes/startup/bootstrap.lua:294

    function katsa.resize(w, h)

NO COMMENT

## `run`

Source: source/engine/core/loop/frameLoop.lua:10

    function FrameLoop.run()

NO COMMENT

## `textinput`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `touchmoved`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `touchpressed`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `touchreleased`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `update`

Source: source/engine/scenes/startup/bootstrap.lua:243

    function katsa.update(dt)

NO COMMENT

## `visible`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT

## `wheelmoved`

Source: source/engine/scenes/startup/bootstrap.lua:331

    katsa[name] = function(...)

NO COMMENT
<!-- generated:end -->
