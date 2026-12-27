local ipairs = require('source.engine.math.array').ipairs
local Node = require('../../core.baseNode')
local Snapshot = require('source.engine.ui.layout.valueSnapshot')
local Signals = require('../../core.signals')
local bodyOf = require('source.engine.physics.bodyOf')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('Body3D', 'Node3D')
Signals.declare(Class, { 'contactBegin', 'contactEnd', 'triggerEnter', 'triggerExit' })

-- Live solver state, read and written through `node.physics` (docs/manual/physics/01-bodies-and-colliders.md).
-- Before the body exists a written value is kept and handed to the body when it is created.
Class.computed = {
    velocity = {
        get = function(self)
            local body = rawget(self, 'physics')
            return body and body:getVelocity() or rawget(self, '_initialVelocity') or { 0, 0, 0 }
        end,
        set = function(self, value)
            local body = rawget(self, 'physics')
            if body then
                body:setVelocity(value)
            else
                rawset(self, '_initialVelocity', value)
            end
        end,
    },
    angularVelocity = {
        get = function(self)
            local body = rawget(self, 'physics')
            return body and body:getAngularVelocity()
                or rawget(self, '_initialAngularVelocity')
                or { 0, 0, 0 }
        end,
        set = function(self, value)
            local body = rawget(self, 'physics')
            if body then
                body:setAngularVelocity(value)
            else
                rawset(self, '_initialAngularVelocity', value)
            end
        end,
    },
    isSleeping = {
        get = function(self)
            local body = rawget(self, 'physics')
            return body ~= nil and body:isSleeping()
        end,
    },
}
Properties.define(Class, {
    { 'bodyType', type = 'string', options = { 'Static', 'Dynamic', 'Kinematic' } },
    { 'autoSleep', type = 'boolean', visibleWhen = { key = 'bodyType', equals = 'Dynamic' } },
    { 'bullet', type = 'boolean' },
    {
        'mass',
        type = 'number',
        min = 0.00001,
        get = function(node)
            return node.mass or bodyOf(node) and bodyOf(node):getMass()
        end,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    {
        'density',
        type = 'number',
        min = 0.00001,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    { 'friction', type = 'number' },
    { 'restitution', type = 'number', min = 0 },
    { 'gravityScale', type = 'number', visibleWhen = { key = 'bodyType', equals = 'Dynamic' } },
    {
        'linearDamping',
        type = 'number',
        min = 0,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    {
        'angularDamping',
        type = 'number',
        min = 0,
        visibleWhen = { key = 'bodyType', equals = 'Dynamic' },
    },
    { 'rotationFactor', type = 'vector3' },
    { 'velocity', type = 'vector3', readOnly = true, get = Class.computed.velocity.get },
    {
        'angularVelocity',
        type = 'vector3',
        readOnly = true,
        get = Class.computed.angularVelocity.get,
    },
    { 'isSleeping', type = 'boolean', readOnly = true, get = Class.computed.isSleeping.get },
})

function Class.initialize(self)
    self._independentBody = true
    self.bodyType = self.bodyType or 'Dynamic'
    self.friction = self.friction or 0.5
    self.restitution = self.restitution or 0
    self.density = self.density or 1
    self.gravityScale = self.gravityScale or 1
    self.linearDamping = self.linearDamping or 0.05
    self.angularDamping = self.angularDamping or 0.05
    self.autoSleep = self.autoSleep ~= false
    self.bullet = self.bullet == true
end

-- Collision behaviour is authored on Collider3D; the body takes the combined result.
local collisionKeys = { 'canCollide', 'canQuery', 'isTrigger', 'collisionGroup' }

function Class.mount(world, properties, parent)
    assert(
        world.physics,
        'This World3D has no physics: call world:createPhysics(settings) before creating Body3D nodes'
    )
    assert(
        properties.collider == nil,
        "Body3D has no collider property: add Collider3D children (world:create('Collider3D', { shape = 'Box' }, body))"
    )
    for _, key in ipairs(collisionKeys) do
        assert(
            properties[key] == nil,
            'Body3D has no ' .. key .. ' property: set it on its Collider3D children'
        )
    end
    local node = Node.new('Body3D', properties, parent)
    node._world = world
    if parent and parent:isA('Mesh3D') then
        -- The body is placed by the solver in world space; a mesh above it does not carry it.
        local store = world.resources and world.resources.store
        if store and store.journal then
            store.journal:warn(
                'Physics',
                'is a child of Mesh3D "'
                    .. tostring(parent.name)
                    .. '"; put the Mesh3D under the Body3D (Body3D > Mesh3D + Collider3D) so the '
                    .. 'mesh follows the body',
                node
            )
        end
    end
    local settings = {
        type = node.bodyType,
        -- Until Collider3D children say otherwise the body is a box of its `size`.
        collider = { shape = 'Box', size = node.size },
    }
    for _, key in ipairs({
        'mass',
        'autoSleep',
        'bullet',
        'density',
        'friction',
        'restitution',
        'gravityScale',
        'linearDamping',
        'angularDamping',
        'rotationFactor',
    }) do
        settings[key] = node[key]
    end
    settings.canCollide, settings.canQuery, settings.isTrigger = true, true, false
    settings.collisionGroup = 'Default'
    if node:isStored() then
        -- A template in storage: inert until a clone or a reparent brings it into the world.
        settings.type, settings.canCollide, settings.canQuery = 'Static', false, false
    end
    settings.velocity = rawget(node, '_initialVelocity')
    settings.angularVelocity = rawget(node, '_initialAngularVelocity')
    world.physics:addBody(node, settings)
    node:setProcess(true)
    return node
end
-- Adds a Collider3D child with `properties` and applies it now, so the body has its shape before
-- the next physics step. Returns the collider.
function Class:getCollider()
    for _, child in ipairs(self.children) do
        if child:isA('Collider3D') then
            return child
        end
    end
end

-- A body collides, is queried or triggers when any enabled collider does; the first enabled
-- collider names its collision group.
function Class:applyCollision(canCollide, canQuery, isTrigger, group)
    local snapshot = self._collisionSettings or {}
    self._collisionSettings = snapshot
    if
        snapshot.canCollide == canCollide
        and snapshot.canQuery == canQuery
        and snapshot.isTrigger == isTrigger
        and snapshot.collisionGroup == group
    then
        return
    end
    snapshot.canCollide, snapshot.canQuery = canCollide, canQuery
    snapshot.isTrigger, snapshot.collisionGroup = isTrigger, group
    self.physics:set({
        canCollide = canCollide,
        canQuery = canQuery,
        isTrigger = isTrigger,
        collisionGroup = group,
    })
end

local settingsKeys = {
    'autoSleep',
    'bullet',
    'density',
    'friction',
    'restitution',
    'gravityScale',
    'linearDamping',
    'angularDamping',
    'mass',
}

-- Keeps the physics body in step with the node: creates it from the colliders and settings, pushes
-- changed settings and reads the result back.
function Class:update(dt)
    if not self.physics or self.physics.destroyed or self:isStored() then
        return
    end
    local inputs = self._settingsInputs or {}
    self._settingsInputs = inputs
    if
        Snapshot.fields(inputs, self, settingsKeys)
        or self._settingsPending
        or self.physics.type ~= self.bodyType
    then
        self._settingsPending = true
        local changes = self._settingsDelta or {}
        self._settingsDelta = changes
        for key in pairs(changes) do
            changes[key] = nil
        end
        local snapshot = self._bodySettings or {}
        self._bodySettings = snapshot
        for _, key in ipairs(settingsKeys) do
            local value = self[key]
            if value ~= nil and snapshot[key] ~= value then
                changes[key] = value
            end
        end
        if self.physics.type ~= self.bodyType then
            changes.type = self.bodyType
        end
        if next(changes) then
            self.physics:set(changes)
            for key, value in pairs(changes) do
                snapshot[key] = value
            end
        end
        self._settingsPending = false
    end
    self:refreshColliders()
end

-- Gives the solver body the shapes of the Collider3D children as they are now. A Collider3D calls
-- it when it is created, so a collider collides at once, before the next node update; the update
-- calls it again for later changes (size, shape, enabled).
function Class:refreshColliders()
    if not self.physics or self.physics.destroyed or self:isStored() then
        return
    end
    -- Scratch belongs to this node; trim removed children to release descriptors.
    local descriptors, signature = self._colliderDescriptors or {}, self._colliderKeys or {}
    self._colliderDescriptors, self._colliderKeys = descriptors, signature
    local descriptorCount, keyCount = 0, 0
    local keysChanged = self._colliderKeysSignature == nil
    local explicit = false
    local canCollide, canQuery, isTrigger, group = false, false, false, nil
    for _, node in ipairs(self.children) do
        if node:isA('Collider3D') then
            explicit = true
            if node.enabled then
                canCollide = canCollide or node.canCollide
                canQuery = canQuery or node.canQuery
                isTrigger = isTrigger or node.isTrigger
                group = group or node.collisionGroup
                local descriptor, key = node:descriptor(self)
                if key then
                    keyCount = keyCount + 1
                    keysChanged = signature[keyCount] ~= key or keysChanged
                    signature[keyCount] = key
                end
                if descriptor then
                    descriptorCount = descriptorCount + 1
                    descriptors[descriptorCount] = descriptor
                end
            else
                keyCount = keyCount + 1
                local key = tostring(node) .. ':disabled'
                keysChanged = signature[keyCount] ~= key or keysChanged
                signature[keyCount] = key
            end
        end
    end
    if not explicit and not self._warnedNoCollider then
        -- The fallback box keeps such bodies working, but a body without a shape is usually a slip.
        self._warnedNoCollider = true
        local store = self._world.resources and self._world.resources.store
        if store and store.journal then
            store.journal:warn(
                'Physics',
                'has no Collider3D child, so it collides as a box of its size',
                self
            )
        end
    end
    if not explicit then
        canCollide, canQuery, isTrigger, group = true, true, false, 'Default'
    end
    self:applyCollision(canCollide, canQuery, isTrigger, group or 'Default')
    keysChanged = #signature ~= keyCount or keysChanged
    for i = #signature, keyCount + 1, -1 do
        signature[i] = nil
    end
    for i = #descriptors, descriptorCount + 1, -1 do
        descriptors[i] = nil
    end
    local key = keysChanged and table.concat(signature, '|') or self._colliderKeysSignature
    self._colliderKeysSignature = key
    if self._collidersDirty or key ~= self._colliderSignature then
        if #descriptors > 0 then
            -- Body3D settings retain a persistent descriptor, never alias scratch.
            local children = {}
            for i = 1, descriptorCount do
                children[i] = descriptors[i]
            end
            self.physics:setCollider({ shape = 'Compound', children = children })
            self.physics.colliderEnabled = true
            self.physics:refreshFilters()
        elseif explicit or self._hadExplicitColliders then
            self.physics.colliderEnabled = false
            self.physics:refreshFilters()
        end
        self._hadExplicitColliders = self._hadExplicitColliders or explicit
        self._colliderSignature = key
        self._collidersDirty = false
    end
end

return Class
