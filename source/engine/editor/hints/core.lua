-- Inspector descriptions of Node, world and environment properties.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
    Camera2D = {
        offset = 'Added to the followed position, in world units {x, y}: the camera looks this '
            .. 'far from its target (or from its own position without a target).',
    },
    Button2D = {
        enabled = 'Off: the button ignores pointer input.',
        includeDescendants = 'Descendants of the parent that overflow its rectangle also count '
            .. 'as part of the button.',
    },
    Button3D = {
        enabled = 'Off: the button ignores pointer input.',
        includeDescendants = 'The whole model below the target is clickable, not only the target '
            .. 'node.',
        radius = "Largest distance, in world units, from the interaction source to the target's "
            .. 'origin for a click to count.',
    },
    Actor = {
        autoStart = 'Start the workers when the node is created.',
        messagesPerFrame = 'Largest number of results delivered per worker per frame.',
        script = 'Lua file the worker threads run. It registers handlers with Actor.on(topic, fn).',
        workers = 'Worker threads running the script. Requests go to the least busy one.',
    },
    RemoteTransform3D = {
        enabled = 'Off: the target keeps its own pose.',
        source = 'Node3D whose pose is copied. Empty: this node itself, so the node can sit '
            .. 'under the source or anywhere else.',
        target = 'Node3D that receives the pose. It stays where it is in the hierarchy; it must '
            .. 'not be this node or one of its ancestors.',
        updatePosition = 'Copy the position to the target.',
        updateRotation = 'Copy the rotation to the target.',
        updateScale = 'Copy the scale to the target. Body3D scale cannot change after creation.',
        useGlobal = 'On: the world pose is copied (the target ends up at the same place in the '
            .. 'world). Off: the local pose is copied.',
    },
    Node = {
        name = 'Name of the node. Used by `FindFirstChild`-style lookups and paths; need not be '
            .. 'unique.',
        replicated = 'Whether the node is sent to clients by `katsa.net` replication.',
    },
    Window = {
        focused = 'Whether the window has keyboard focus.',
    },
    World2D = {
        currentCamera = 'The camera that renders this world.',
        timeScale = 'Speed of this world clock, 1 is real time, 0 pauses (range 0..100).',
        transparency = '0 is opaque, 1 is invisible.',
    },
}
