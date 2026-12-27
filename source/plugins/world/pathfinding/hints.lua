-- Inspector descriptions of the properties of this plugin's nodes. Read by the editor through
-- the propertyHints extension (manifest: extensions = { propertyHints = './hints' }); never
-- loaded by the plugin itself.
return {
    classes = {
        Body3D = {
            navWalkable = 'NavMap3D baking takes this collider into account. Turn off to ignore it '
                .. '(a trigger volume, a decoration, a moving platform).',
            navFloor = 'The NavMap3D floor this collider is the ground of. 0 or 1 = the first floor; '
                .. 'ramps, decks and other upper storeys use 2, 3...',
        },
        NavAgent3D = {
            navMap = 'NavMap3D to walk on. Empty = the first baked NavMap3D of the world.',
            targetNode = 'Node to walk to. The route is renewed when it moves.',
            speed = 'Top walking speed the avoidance plans with, units per second.',
            radius = 'Body radius: space taken when avoiding others, checked against the baked clearance.',
            feetOffset = 'How far below the parent node the agent stands (half the body height for a centred body).',
            height = 'Body height, checked against the NavMap3D agentHeight.',
            pathDesiredDistance = 'A route corner counts as reached this close.',
            targetDesiredDistance = 'The target counts as reached this close.',
            pathMaxDistance = 'Farthest the body may stray from the route before a new route is planned.',
            avoidance = 'Steer around other agents of the same map.',
            areaCosts = "Cost of walking in areas, e.g. 'water = 50, mud = 3'. Empty = every area costs 1; 'off' forbids.",
            actionCosts = "Cost of link actions, e.g. 'jump = 3, climb = off'. Defaults: jump 2, others 1; 'off' forbids.",
            state = 'idle, moving, arrived or failed.',
            action = 'Action ahead on the route (jump, climb ...), empty otherwise.',
            fits = 'False when the baked mesh is too tight for radius / height.',
            fitProblem = 'What to change when the agent does not fit.',
        },
        NavArea3D = {
            navMap = 'NavMap3D this area belongs to. Empty = every NavMap3D of the world.',
            area = 'Name of the area. Agents price it with areaCosts; unset areas cost 1.',
            size = 'Width, height and depth (X, Y, Z) of the box, centered on the node.',
            active = 'Turn the area on and off without removing the node.',
        },
        NavLink3D = {
            navMap = 'NavMap3D to join. Empty = the first baked NavMap3D of the world.',
            action = 'Name of the action that crosses the link. Agents price it with actionCosts.',
            endNode = 'Node at the far end. Empty = the node position plus endOffset.',
            endOffset = 'Far end relative to this node (world axes), used when endNode is empty.',
            bidirectional = 'Agents may cross both ways. Off: from this node to the far end only.',
            active = 'Turn the link on and off (a door, a bridge). Routes are renewed.',
            arcHeight = 'Height of the arc a jump script draws (the plugin only stores it).',
            duration = 'Seconds the action should take for scripts that honour it (0 = their choice).',
            state = 'linked once a NavMap3D has accepted the link.',
        },
        NavMap3D = {
            areaSize = 'Width and depth (X, Z) of the baked region, centered on the node.',
            cellSize = 'Edge of one navigation cell, in world units. Smaller is more exact and slower to bake.',
            floors = 'Number of storeys (car park, bridge). A collider belongs to a floor through its navFloor setting.',
            castTop = 'Height above the node where baking rays start.',
            castBottom = 'Height below the node where baking rays stop.',
            agentRadius = 'Blocked cells grow by whole cells of this radius (radius / cellSize, rounded down) so routes keep clear of walls.',
            agentHeight = 'Free height a cell needs above its surface.',
            maxSlope = 'Steepest walkable surface, in degrees.',
            maxStep = 'Largest height jump between neighboring cells before the edge counts as a cliff; also joins floors.',
            meshTile = 'Cells per side of one NavMesh tile. Obstacles rebuild whole tiles, so smaller tiles update faster but make more polygons.',
            meshFlatness = 'Largest height difference inside one NavMesh polygon. Lower values follow slopes more closely with more polygons.',
        },
        NavObstacle3D = {
            navMap = 'NavMap3D to block. Empty = the first baked NavMap3D of the world.',
            shape = 'Footprint on the ground.',
            radius = 'Radius of the circle.',
            size = 'Width and depth (X, Z) of the box; it turns with the node around Y.',
            height = 'Only block floors whose surface is within this height of the node (0 = every floor).',
            blocking = 'Turn the obstacle on and off without removing the node.',
        },
    },
}
