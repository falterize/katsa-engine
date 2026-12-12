local Node = require('source.engine.nodes')
local Resource = require('./resource')

-- What a prefab's per-copy scripts create through `scene.node:create(...)` (Node:create finds the
-- scope on the copy's Node3D): the prefab's resource names (`scene://`, `./scene://`, `../scene://`,
-- manifest aliases) are rewritten so the world finds the assets, and nodes created on the copy
-- itself go to the right parent: spatial nodes under the copy, UI and 2D nodes into the copy's own
-- World2D (made on first use).
local Scope = {}

-- Where a node created on the copy itself goes.
local function defaultParent(world, scope, className)
    local types = Node.getClass(className, world)._types
    if types.UINode then
        return scope.world2d().content
    elseif types.Node2D or types.Constraint2D then
        return scope.world2d()
    end
    return scope.node
end

-- scope: { world = the holding runtime world, node = the copy's Node3D, context = Resource
-- context, paths = the prefab scene's asset roots, world2d = function returning the copy's World2D }.
-- owner: the World3D/World2D node that creates the node; parent: the node it was called on.
function Scope.create(scope, owner, className, properties, parent)
    if parent == scope.node then
        parent = defaultParent(scope.world, scope, className)
    end
    properties = Resource.deep(properties or {}, scope.context)
    Resource.register(scope.world, scope.context.aliases)
    return owner:create(className, properties, parent)
end

-- `scene.prefabs` of the copy's scripts: paths are resolved against the prefab's own scene.
function Scope.prefabs(world, scope)
    local prefabs = world.prefabs
    return {
        load = function(_, source, options)
            return prefabs:load(source, { name = options and options.name, paths = scope.paths })
        end,
        instantiate = function(_, source, properties, parent, options)
            return prefabs
                :load(source, { name = options and options.name, paths = scope.paths })
                :instantiate(properties, parent or scope.node)
        end,
    }
end

return Scope
