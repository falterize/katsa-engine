# engine.cameras.controller

*Модуль API*

Готовые контроллеры камеры, например свободного полёта или орбитальной.

<!-- generated:begin -->
Engine module `source.engine.cameras.controller`.

## `constrain`

Source: source/engine/cameras/controller.lua:147

    function Controller:constrain(position, origin)

NO COMMENT

## `look`

Source: source/engine/cameras/controller.lua:75

    function Controller:look(dx, dy, sensitivity)

Turns the wanted view: dx changes yaw, dy pitch, by `sensitivity` degrees per unit (default the
camera's followSensitivity). The camera reaches it over the next frames (rotationSmooth).

## `new`

Source: source/engine/cameras/controller.lua:32

    function Controller.new(camera, options)

NO COMMENT

## `transitionTo`

Source: source/engine/cameras/controller.lua:189

    function Controller:transitionTo(position, rotation, seconds)

NO COMMENT

## `update`

Source: source/engine/cameras/controller.lua:89

    function Controller:update(dt, snap)

NO COMMENT

## `updateTransition`

Source: source/engine/cameras/controller.lua:202

    function Controller:updateTransition(dt)

NO COMMENT
<!-- generated:end -->
