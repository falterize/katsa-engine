-- One filter for node queries (`find`, `findAll`, `findAncestor`) and `Node:create` chaining.
local World = require('source.engine.world.world')

local Module = {}

function Module.run(self)
    local world = World.new(self.manager.resources:scope())
    local root = world._node
    local actors = root:create('Folder', { name = 'Actors' })
    local enemy = actors:create('Node3D', { name = 'Enemy' })
    local socket = enemy:create('Attachment3D', { name = 'Socket' })
    enemy:addTag('enemy')

    self:check(
        socket.parent == enemy and enemy.parent == actors,
        'Node:create returns the child and parents it to the node'
    )
    self:check(
        root:find({ className = 'Folder' }) == actors and root:find({ className = 'Node3D' }) == nil,
        'find with a filter table searches direct children only by default'
    )
    self:check(
        root:find({ className = 'Node3D' }, true) == enemy
            and root:find({ tag = 'enemy' }, true) == enemy
            and root:find({ name = 'Socket', className = 'Attachment3D' }, true) == socket,
        'find with a filter table matches name, class and tag, recursively on request'
    )
    self:check(
        socket:findAncestor({ className = 'World3D' }) == root
            and root:find('Actors/Enemy') == enemy,
        'findAncestor and path find use the same filter vocabulary'
    )
    self:check(
        rawget(root, 'findByType') == nil and root.findByType == nil and root.findByTag == nil,
        'findByType and findByTag are gone'
    )
end

return Module
