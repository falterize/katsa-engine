# engine.world.simulation.picking

*Модуль API*

Выбор: какой узел находится под точкой экрана или лучом.

<!-- generated:begin -->
Engine module `source.engine.world.simulation.picking`.

## `before`

Source: source/engine/world/simulation/picking.lua:65

    function Picking.before(a, b)

Detector order: higher `priority` first, then creation order.

## `detectors`

Source: source/engine/world/simulation/picking.lua:43

    function Picking.detectors(world, camera, x, y)

Every Button3D whose target contains the nearest mesh under the point (the mesh itself
or a descendant of it) and that may activate, by priority and then creation order. Nil when nothing is hit.

## `each`

Source: source/engine/world/simulation/picking.lua:74

    function Picking.each(detectors, method, id)

Calls one pointer verb (`pointerDown`, `pointerUp`, `pointerCancel`) on every detector of a list.

## `raycast`

Source: source/engine/world/simulation/picking.lua:9

    function Picking.raycast(world, camera, x, y)

NO COMMENT
<!-- generated:end -->
