-- Inspector descriptions of Node, world and environment properties.
-- Editor text only: the classes carry no hint of their own.
-- Shape: { ClassName = { property = 'text' } }; a subclass inherits its base class entries.
return {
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
        target = 'Node3D that receives the pose. It stays where it is in the '
            .. 'hierarchy; it must not be this node or one of its ancestors.',
        updatePosition = 'Copy the position to the target.',
        updateRotation = 'Copy the rotation to the target.',
        updateScale = 'Copy the scale to the target. Body3D scale cannot change after creation.',
        useGlobal = 'On: the world pose is copied (the target ends up at the same place in '
            .. 'the world). Off: the local pose is copied.',
    },
}
