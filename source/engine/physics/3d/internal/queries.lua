local O = require('../valueTypes')
local QueryPolicy = require('./queryPolicy')
local Describe = require('../../../core.util.describe')

local Queries = {}

-- Overlap queries share one broad phase (the backend's AABB tree) and the exact narrow phase that
-- triggers use, so they answer the same on Oimo and Jolt. Each body is reported once, as its node.
local function overlapState(physics)
    local state = physics._overlapState
    if state then
        return state
    end
    state = {
        matrix = O.CollisionMatrix.new(),
        result = O.DetectorResult.new(),
        callback = O.AabbTestCallback.new(),
        transform = O.Transform.new(),
        aabb = O.Aabb.new(),
        vector = O.Vec3.new(),
        candidates = {},
        seen = {},
    }
    state.callback.process = function(_, shape)
        local body = shape.userData
        if body and not state.seen[body] then
            state.seen[body] = true
            state.candidates[#state.candidates + 1] = body
        end
    end
    physics._overlapState = state
    return state
end

local function touches(state, geometry, body)
    for _, shape in ipairs(body.shapes) do
        local other = shape.raw:getGeometry()
        if state.aabb:overlap(shape.raw:getAabb()) then
            state.result:clear()
            state.matrix
                :getDetector(geometry:getType(), other:getType())
                :detect(
                    state.result,
                    geometry,
                    other,
                    state.transform,
                    shape.raw:getTransform(),
                    nil
                )
            if state.result.numPoints > 0 and state.result:getMaxDepth() >= 0 then
                return true
            end
        end
    end
    return false
end

local function overlap(self, geometry, center, filter, out)
    assert(not self._querying, 'Physics queries are not reentrant')
    assert(not self.released, 'Cannot query a released Physics world')
    local state, u = overlapState(self), self.units
    local result = out or {}
    for i = #result, 1, -1 do
        result[i] = nil
    end
    state.vector:init(center[1] / u, center[2] / u, center[3] / u)
    state.transform:setPosition(state.vector)
    geometry:_computeAabb(state.aabb, state.transform)
    self._querying = true
    local ok, err = pcall(self.world.aabbTest, self.world, state.aabb, state.callback)
    self._querying = false
    if ok then
        -- The narrow phase and the filters run after the tree walk: a filter may change the world.
        ok, err = pcall(function()
            for _, body in ipairs(state.candidates) do
                if
                    QueryPolicy.accepts(self, body)
                    and body._inWorld ~= false
                    and touches(state, geometry, body)
                    and (not filter or filter(body))
                    and not body.destroyed
                then
                    result[#result + 1] = body.node
                end
            end
        end)
    end
    for key in pairs(state.seen) do
        state.seen[key] = nil
    end
    for i = #state.candidates, 1, -1 do
        state.candidates[i] = nil
    end
    if not self._stepping and not self._flushing then
        self:flushBodyChanges()
    end
    if not ok then
        error(err, 0)
    end
    return result
end

function Queries.install(Physics, Body3D)
    function Physics:raycast(a, b, filter, out)
        assert(not self._querying, 'Physics queries are not reentrant')
        assert(not self.released, 'Cannot query a released Physics world')
        self.ray:clear()
        self.rayFilter = filter
        local u = self.units
        self.rayBegin:init(a[1] / u, a[2] / u, a[3] / u)
        self.rayEnd:init(b[1] / u, b[2] / u, b[3] / u)
        self._querying = true
        local ok, err = pcall(self.world.rayCast, self.world, self.rayBegin, self.rayEnd, self.ray)
        self._querying = false
        self.rayFilter = nil
        if not self._stepping and not self._flushing then
            self:flushBodyChanges()
        end
        if not ok then
            error(err, 0)
        end
        if not self.ray.hit then
            return
        end
        out = out or {}
        out.position = out.position or {}
        out.normal = out.normal or {}
        local body = self.ray.shape.userData
        out.node, out.fraction = body and body.node, self.ray.fraction
        out.position[1], out.position[2], out.position[3] =
            self.ray.position.x * u, self.ray.position.y * u, self.ray.position.z * u
        out.normal[1], out.normal[2], out.normal[3] =
            self.ray.normal.x, self.ray.normal.y, self.ray.normal.z
        return out
    end

    -- Every body the segment crosses, nearest first: a list of hits like raycast's, one per body.
    function Physics:raycastAll(a, b, filter)
        local hits, crossed = {}, {}
        local function accept(body)
            return not crossed[body] and (not filter or filter(body))
        end
        for _ = 1, #self.bodies + 1 do
            local hit = self:raycast(a, b, accept)
            if not hit then
                break
            end
            crossed[hit.node.physics or hit.node] = true
            hits[#hits + 1] = hit
        end
        return hits
    end

    -- The nodes of the bodies whose colliders contain a world point { x, y, z }.
    function Physics:overlapPoint(point, filter, out)
        self._pointGeometry = self._pointGeometry or O.SphereGeometry.new(1e-4)
        return overlap(self, self._pointGeometry, point, filter, out)
    end

    -- The nodes of the bodies whose colliders touch a sphere.
    function Physics:overlapSphere(center, radius, filter, out)
        if not (type(radius) == 'number' and radius > 0) then
            error('overlapSphere needs a positive radius, got ' .. Describe.value(radius))
        end
        return overlap(self, O.SphereGeometry.new(radius / self.units), center, filter, out)
    end

    -- The nodes of the bodies whose colliders touch a box of `size` { x, y, z } along the world
    -- axes.
    function Physics:overlapBox(center, size, filter, out)
        local u = self.units
        local half = O.Vec3.new(size[1] / 2 / u, size[2] / 2 / u, size[3] / 2 / u)
        return overlap(self, O.BoxGeometry.new(half), center, filter, out)
    end
end

return Queries
