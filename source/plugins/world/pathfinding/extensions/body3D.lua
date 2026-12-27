-- Settings the pathfinding plugin adds to every Body3D, read by NavMap3D baking.
return {
    properties = {
        navWalkable = { type = 'boolean', default = true },
        navFloor = { type = 'number', default = 0, min = 0, integer = true },
    },
}
