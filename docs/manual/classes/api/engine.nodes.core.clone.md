# engine.nodes.core.clone

*API module*

Deep cloning of a node and its children.

<!-- generated:begin -->
Engine module `source.engine.nodes.core.clone`.

## `collect`

Source: source/engine/nodes/core/clone.lua:38

    function Clone.collect(node)

NO COMMENT

## `node`

Source: source/engine/nodes/core/clone.lua:107

    function Clone.node(node, overrides, parent)

NO COMMENT

## `uniqueName`

Source: source/engine/nodes/core/clone.lua:60

    function Clone.uniqueName(world, name)

A free name for tools that want unique names (editors): 'Wheel' becomes 'Wheel_2', 'Wheel_3'...
while `world.byName` has the name. Cloning itself keeps the name: names may repeat.
<!-- generated:end -->
