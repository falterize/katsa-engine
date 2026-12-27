local Snapshot = require('source.engine.ui.layout.valueSnapshot')

local scalarFields = { 'shape', 'enabled' }
local vectorFields = { 'size', 'position', 'rotation' }
local readValue = require('source.engine.math.managedValue').read
local unpack = require('source.engine.math.array').unpack
local Node = require('../../core.baseNode')
local Level = require('source.engine.physics.3d.collisionLevel')
local Decomposition = require('source.engine.physics.3d.decomposition')
local PrimitiveShape = require('source.engine.physics.3d.primitiveShape')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local Class = Node.define('Collider3D', 'Node')
Properties.define(Class, {
    {
        'shape',
        type = 'string',
        options = { 'Box', 'Sphere', 'Capsule', 'Cylinder', 'Cone', 'Geometry', 'Points' },
    },
    { 'size', type = 'table' },
    { 'position', type = 'table' },
    { 'rotation', type = 'table' },
    { 'canCollide', type = 'boolean' },
    { 'canQuery', type = 'boolean' },
    { 'isTrigger', type = 'boolean' },
    { 'collisionGroup', type = 'string', options = GroupOptions.collision },
    { 'points', type = 'table', visibleWhen = { key = 'shape', equals = 'Points' } },
    { 'indices', type = 'table', visibleWhen = { key = 'shape', equals = 'Points' } },
    { 'status', type = 'string', readOnly = true },
    {
        'geometrySource',
        type = 'node',
        kind = 'node',
        visibleWhen = { key = 'shape', equals = 'Geometry' },
    },
    {
        'collisionLevel',
        type = 'string',
        options = Level.names,
        visibleWhen = { key = 'shape', oneOf = { 'Geometry', 'Points' } },
    },
    {
        'maxTriangles',
        type = 'number',
        min = 1,
        max = 100000,
        visibleWhen = { key = 'shape', oneOf = { 'Geometry', 'Points' } },
    },
    {
        'hullPoints',
        type = 'number',
        min = 4,
        max = 128,
        visibleWhen = {
            { key = 'shape', oneOf = { 'Geometry', 'Points' } },
            { key = 'collisionLevel', oneOf = { 'Simplified Convex', 'Multiple Convex' } },
        },
    },
    {
        'maxHulls',
        type = 'number',
        min = 1,
        max = 64,
        visibleWhen = {
            { key = 'shape', oneOf = { 'Geometry', 'Points' } },
            { key = 'collisionLevel', oneOf = { 'Multiple Convex' } },
        },
    },
    {
        'concavity',
        type = 'number',
        min = 0,
        max = 1,
        visibleWhen = {
            { key = 'shape', oneOf = { 'Geometry', 'Points' } },
            { key = 'collisionLevel', oneOf = { 'Multiple Convex' } },
        },
    },
    {
        'resolution',
        type = 'number',
        min = 8,
        max = 96,
        visibleWhen = {
            { key = 'shape', oneOf = { 'Geometry', 'Points' } },
            { key = 'collisionLevel', oneOf = { 'Multiple Convex' } },
        },
    },
})

function Class.initialize(self)
    self.shape = self.shape or 'Box'
    self.size = self.size or { 1, 1, 1 }
    self.position = self.position or { 0, 0, 0 }
    self.rotation = self.rotation or { 0, 0, 0 }
    self.enabled = self.enabled ~= false
    -- Collision behaviour lives on the collider; the Body3D only holds the physical data.
    self.canCollide = self.canCollide ~= false
    self.canQuery = self.canQuery ~= false
    self.isTrigger = self.isTrigger == true
    self.collisionGroup = self.collisionGroup or 'Default'
    self.collisionLevel = self.collisionLevel or 'Bounding Box'
    self.maxTriangles = self.maxTriangles or 4096
    local defaults = Decomposition.defaults
    self.hullPoints = self.hullPoints or defaults.hullPoints
    self.maxHulls = self.maxHulls or defaults.maxHulls
    self.concavity = self.concavity or defaults.concavity
    self.resolution = self.resolution or defaults.resolution
    self.status = 'Ready'
end

function Class.mount(world, properties, parent)
    assert(
        parent and parent:isA('Body3D'),
        'Collider3D requires a Body3D parent, but its parent is '
            .. (parent and (parent.className .. ' "' .. tostring(parent.name) .. '"') or 'nothing')
            .. ' (Body3D > Collider3D)'
    )
    local node = Node.new('Collider3D', properties, parent)
    node:onDestroy(function()
        if not parent.destroyed and not parent._destroying then
            parent._collidersDirty = true
        end
    end)
    parent._collidersDirty = true
    -- The body takes the shape now, so the collider works before the next node update.
    parent:refreshColliders()
    return node
end

-- Reports a size that was made round (see primitiveShape.lua) in the console, with the collider
-- and its body named, so a size set during play shows up too.
function Class:warnSize(message)
    local store = self._world and self._world.resources and self._world.resources.store
    local owner = self.parent and self.parent.name or '?'
    local text = 'Collider3D ' .. tostring(self.name) .. ' (body ' .. tostring(owner) .. '): '
    if store and store.journal then
        store.journal:warn('Physics', text .. message)
    else
        katsa.log.warn(text .. message, 'Physics')
    end
end

-- Keeps the collider description up to date every frame.
function Class:update(dt) end

-- The settings that change the hulls a Simplified / Multiple Convex level builds.
function Class:decompositionKey()
    return table.concat({ self.hullPoints, self.maxHulls, self.concavity, self.resolution }, ',')
end

-- Returns the shape description of the collider for the body: shape, size, offset, filters and
-- points, rebuilt when its inputs change.
function Class:descriptor(body)
    if self.shape ~= 'Geometry' and self._geometrySourceCache then
        self._geometryStates, self._geometryOrder, self._geometrySourceCache = nil, nil, nil
    end
    self._primitiveSnapshot = self._primitiveSnapshot or {}
    local changed = Snapshot.fields(self._primitiveSnapshot, self, scalarFields, vectorFields)
    if not changed and self.shape ~= 'Geometry' and self.shape ~= 'Points' and self._descriptor then
        self.status = 'Ready'
        return self._descriptor, self._descriptorKey
    end
    local signature = self.shape
        .. tostring(self.enabled)
        .. table.concat(readValue(self.size), ':')
        .. table.concat(readValue(self.position), ':')
        .. table.concat(readValue(self.rotation), ':')
    if self.shape == 'Points' then
        local builder = require('source.engine.physics.3d.pointCollider')
        signature = signature
            .. ':'
            .. builder.changed(self)
            .. ':'
            .. self.collisionLevel
            .. ':'
            .. self.maxTriangles
            .. ':'
            .. self:decompositionKey()
            .. ':'
            .. body.bodyType
        if signature ~= self._descriptorKey then
            local success, descriptor = pcall(builder.build, self, body)
            if not success then
                self.status = tostring(descriptor)
                return self._descriptor, self._descriptorKey or signature .. ':invalid'
            end
            self._descriptor = descriptor
        end
    elseif self.shape == 'Geometry' then
        if Level.isTrimesh(self.collisionLevel) and body.bodyType ~= 'Static' then
            self.status = 'Trimesh requires a Static Body3D'
            return nil, signature .. ':nonstatic'
        end
        local builder = require('source.engine.physics.3d.modelCollider')
        if
            not self.geometrySource
            or self.geometrySource == ''
            or type(self.geometrySource) ~= 'string' and self.geometrySource.destroyed
        then
            self._geometryStates, self._geometryOrder, self._geometrySourceCache = nil, nil, nil
            self.status = 'Waiting for GeometrySource'
            return nil, signature .. ':missing'
        end
        local ok, parts, key = pcall(builder.collect, self, body)
        if not ok then
            self.status = tostring(parts)
            return self._descriptor, self._descriptorKey or signature .. ':invalid'
        end
        signature = signature
            .. key
            .. self.collisionLevel
            .. self.maxTriangles
            .. self:decompositionKey()
        if signature ~= self._descriptorKey then
            local success, descriptor = pcall(builder.build, self, body, parts)
            if not success then
                self.status = tostring(descriptor)
                return self._descriptor, self._descriptorKey or signature .. ':invalid'
            end
            self._descriptor = descriptor
        end
    else
        local size = { unpack(self.size) }
        if PrimitiveShape.round[self.shape] and PrimitiveShape.valid(size) then
            -- Round shapes cannot be stretched: say so, once for each size that was set.
            local message, fixed = PrimitiveShape.describe(self.shape, size)
            if message then
                self:warnSize(message)
            end
            size = fixed
        end
        self._descriptor = {
            shape = self.shape,
            size = size,
            position = { unpack(self.position) },
            rotation = { unpack(self.rotation) },
        }
    end
    self._descriptorKey = signature
    self.status = 'Ready'
    return self._descriptor, signature
end

-- Returns points and triangle indices copied from a mesh or model (default the geometrySource),
-- without changing the source.
function Class:getPointsFromMesh(source, options)
    source, options = source or self.geometrySource, options or {}
    return require('source.engine.physics.3d.pointCollider').extract(source, self.parent, {
        scale = options.scale or (type(source) == 'string' and self.size or nil),
        weldEpsilon = options.weldEpsilon,
        maxTriangles = options.maxTriangles or self.maxTriangles,
    })
end

-- Sets the points (and optional triangle indices) the collider is built from, in body-local
-- coordinates.
function Class:setPoints(points, indices)
    local builder = require('source.engine.physics.3d.pointCollider')
    self.points = builder.copy(points)
    self.indices = nil
    if indices then
        self.indices = {}
        for i = 1, #indices do
            self.indices[i] = indices[i]
        end
    end
    self.shape = 'Points'
    return self
end

-- Copies points from a mesh or model into the collider (getPointsFromMesh then setPoints).
function Class:setPointsFromMesh(source, options)
    local points, indices = self:getPointsFromMesh(source, options)
    return self:setPoints(points, indices)
end

return Class
