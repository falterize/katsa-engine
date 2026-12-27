# engine.scenes.runtime.systems

*Модуль API*

Обнаружение и упорядочение систем, которыми владеет сцена.

<!-- generated:begin -->
Engine module `source.engine.scenes.runtime.systems`.

## `add`

Source: source/engine/scenes/runtime/systems.lua:9

    function Systems:add(name, system, enabled)

NO COMMENT

## `discover`

Source: source/engine/scenes/runtime/systems.lua:43

    function Systems:discover(context, state, settings)

Registers every module in `<scene root>/systems` once, at creation: `settings` maps a system name to
{ order, enabled } (default order 100, enabled), the rest is alphabetical. A system module exports
create(state, scene, context, settings) returning the system. `context` is the scene's package
(the second argument of `create`): it gives the folder and loads the modules.

## `isEnabled`

Source: source/engine/scenes/runtime/systems.lua:102

    function Systems:isEnabled(name)

NO COMMENT

## `new`

Source: source/engine/scenes/runtime/systems.lua:5

    function Systems.new(scene)

NO COMMENT

## `release`

Source: source/engine/scenes/runtime/systems.lua:141

    function Systems:release()

NO COMMENT

## `setEnabled`

Source: source/engine/scenes/runtime/systems.lua:85

    function Systems:setEnabled(name, enabled)

NO COMMENT

## `update`

Source: source/engine/scenes/runtime/systems.lua:129

    function Systems:update(first, second)

NO COMMENT

## `update2D`

Source: source/engine/scenes/runtime/systems.lua:137

    function Systems:update2D(first, second)

NO COMMENT

## `update3D`

Source: source/engine/scenes/runtime/systems.lua:133

    function Systems:update3D(first, second)

NO COMMENT
<!-- generated:end -->
