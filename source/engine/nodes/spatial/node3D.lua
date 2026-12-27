local readValue = require('../../math.managedValue').read
local Node = require('../core.baseNode')
local Math = require('../../math.math3d')
local Affine = require('../../math.affine')
local Validate = require('../../core.util.validate')
local bodyOf = require('../../physics.bodyOf')
local Describe = require('../../core.util.describe')
local GroupOptions = require('source.engine.nodes.core.groupOptions')
local Properties = require('source.engine.nodes.core.properties')

local Node3D = Node.define('Node3D', 'Node')
Properties.define(Node3D, {
    { 'transparency', type = 'number', min = 0, max = 1 },
    { 'position', type = 'vector3' },
    { 'rotation', type = 'vector3' },
    { 'scale', type = 'vector3', min = 1e-06 },
    { 'inheritScale', type = 'boolean' },
    { 'layerGroup', type = 'string', options = GroupOptions.layer },
    { 'poseMatrix', type = 'table', hidden = true },
})

local UNIT, ZERO = { 1, 1, 1 }, { 0, 0, 0 }

function Node3D.initialize(self)
    local omitted = require('source.engine.nodes.core.classPolicy').omitted(self._class)
    if not omitted.transparency then
        self.transparency = self.transparency or 0
    end
    if not omitted.shadowGroup then
        self.shadowGroup = self.shadowGroup or 'Default'
    end
    if not omitted.position then
        self.position = self.position or { 0, 0, 0 }
    end
    if not omitted.rotation then
        self.rotation = self.rotation or { 0, 0, 0 }
    end
    self.size = self.size or { 1, 1, 1 }
    if self:isA('BillboardUI') or self:isA('Decal3D') then
        if self.scale then
            assert(
                self.scale[1] == 1 and self.scale[2] == 1 and self.scale[3] == 1,
                'World3D UI uses Size; independent scale is unsupported'
            )
        end
        self.scale = nil
        self._spatialScale = { 1, 1, 1 }
    elseif not omitted.scale then
        self.scale = self.scale or { 1, 1, 1 }
    end
end

-- Returns the opacity of the node (1 opaque, 0 invisible) after multiplying the transparency of it
-- and of its Node3D ancestors.
function Node3D:getEffectiveOpacity()
    local node, alpha = self, 1
    while node do
        if node:isA('Node3D') then
            local t = node.transparency or 0
            assert(
                type(t) == 'number' and t >= 0 and t <= 1,
                'Node3D.Transparency must be within 0..1'
            )
            alpha = alpha * (1 - t)
        end
        node = node.parent
    end
    return alpha
end
-- Rendering needs both results; collect them in one ancestor traversal.
function Node3D:getVisibilityState()
    local node, alpha, visible = self, 1, true
    while node do
        visible = visible and node.visible ~= false
        if node:isA('Node3D') then
            local t = node.transparency or 0
            assert(
                type(t) == 'number' and t >= 0 and t <= 1,
                'Node3D.Transparency must be within 0..1'
            )
            alpha = alpha * (1 - t)
        end
        node = node.parent
    end
    return visible, alpha
end

-- Returns true when the node and all its ancestors are visible.
function Node3D:isVisible()
    local node = self
    while node do
        if node.visible == false then
            return false
        end
        node = node.parent
    end
    return true
end

-- Returns the world transform as a 4x4 row-major matrix, with the translation in elements 4, 8 and
-- 12.
function Node3D:getWorldMatrix()
    local body = bodyOf(self)
    if body and self._independentBody then
        body:sync()
    end
    local p, r, s =
        readValue(self.spatialPosition or self.position or ZERO),
        readValue(self.rotation or ZERO),
        readValue(self.scale or self._spatialScale or UNIT)
    if self._spatialScale then
        if not (self.scale == nil) then
            error(Describe.node(self) .. ': ' .. 'World3D UI uses Size rather than scale')
        end
    end
    local validated = self._validatedTransform
    if
        not validated
        or validated[1] ~= p[1]
        or validated[2] ~= p[2]
        or validated[3] ~= p[3]
        or validated[4] ~= r[1]
        or validated[5] ~= r[2]
        or validated[6] ~= r[3]
        or validated[7] ~= s[1]
        or validated[8] ~= s[2]
        or validated[9] ~= s[3]
    then
        Validate.vector(p, 'Node3D.position', 3)
        Validate.vector(r, 'Node3D.rotation', 3)
        Validate.vector(s, 'Node3D.scale', 3)
        validated = validated or {}
        self._validatedTransform = validated
        validated[1], validated[2], validated[3] = p[1], p[2], p[3]
        validated[4], validated[5], validated[6] = r[1], r[2], r[3]
        validated[7], validated[8], validated[9] = s[1], s[2], s[3]
    end
    for i = 1, 3 do
        if not (s[i] > 1e-6) then
            error(
                ('%s: scale must be positive and nonzero, got %s'):format(
                    Describe.node(self),
                    Describe.value(s)
                )
            )
        end
        if body then
            assert(
                math.abs(s[i] - body.initialScale) < 1e-6,
                'Body3D scale changes require rebuilding the body'
            )
            assert(
                self.size[i] == body.initialSize[i],
                'Body3D size changes require rebuilding the body'
            )
        end
    end
    self._transform = self._transform or Math.identity()
    self._localTransform = self._localTransform or Math.identity()
    self._transformValues = self._transformValues or {}
    local changed = self._transformRevision == nil
    for i = 1, 3 do
        if
            self._transformValues[i] ~= p[i]
            or self._transformValues[i + 3] ~= r[i]
            or self._transformValues[i + 6] ~= s[i]
        then
            changed = true
        end
        self._transformValues[i], self._transformValues[i + 3], self._transformValues[i + 6] =
            p[i], r[i], s[i]
    end
    local parentMatrix, parentRevision
    local spatialParent = self.parent
    while spatialParent and not spatialParent.getWorldMatrix do
        spatialParent = spatialParent.parent
    end
    if spatialParent then
        parentMatrix = spatialParent:getWorldMatrix()
        parentRevision = spatialParent._transformRevision
        if self.inheritScale == false then
            self._parentFrame = self._parentFrame or Math.identity()
            Affine.rotation(parentMatrix, self._parentFrame)
            parentMatrix = self._parentFrame
        end
    end
    if
        self._parentRevision ~= parentRevision
        or self._spatialParent ~= spatialParent
        or self._inheritScale ~= self.inheritScale
    then
        changed = true
    end
    if self.poseMatrix then
        self._poseValues = self._poseValues or {}
        for i = 1, 16 do
            if self._poseValues[i] ~= self.poseMatrix[i] then
                changed = true
            end
            self._poseValues[i] = self.poseMatrix[i]
        end
    end
    if self.physicsMatrix then
        self._physicsValues = self._physicsValues or {}
        for i = 1, 16 do
            if self._physicsValues[i] ~= self.physicsMatrix[i] then
                changed = true
            end
            self._physicsValues[i] = self.physicsMatrix[i]
        end
    elseif self._physicsValues then
        self._physicsValues = nil
        changed = true
    end
    if changed then
        Math.compose(p, r, s, self._localTransform)
        local localMatrix = self.physicsMatrix or self._localTransform
        if self.poseMatrix and not self.physicsMatrix then
            self._posedLocal =
                Math.multiply(self.poseMatrix, self._localTransform, self._posedLocal)
            localMatrix = self._posedLocal
        end
        if parentMatrix and (not self.physicsMatrix or self._independentBody) then
            Math.multiply(parentMatrix, localMatrix, self._transform)
        else
            for i = 1, 16 do
                self._transform[i] = localMatrix[i]
            end
        end
        self._spatialParent, self._inheritScale = spatialParent, self.inheritScale
        self._parentRevision = parentRevision
        self._transformRevision = (self._transformRevision or 0) + 1
    end
    return self._transform
end
-- Explicit visual transform: never changes Position/Rotation or the solver pose.
function Node3D:getRenderWorldMatrix()
    local exact = self:getWorldMatrix() -- validate authored changes and refresh the local transform
    local owner = self
    while
        owner
        and not (
            bodyOf(owner)
            and bodyOf(owner).space.interpolate
            and bodyOf(owner).type ~= 'Static'
        )
    do
        owner = owner.parent
    end
    if not owner then
        if self._renderExactRevision ~= self._transformRevision or self._renderWasInterpolated then
            self._renderRevision = (self._renderRevision or 0) + 1
        end
        self._renderExactRevision = self._transformRevision
        self._renderWasInterpolated = false
        return exact
    end
    local wasInterpolated = self._renderWasInterpolated
    self._renderWasInterpolated = true
    local matrix
    if bodyOf(self) then
        matrix = bodyOf(self):getRenderMatrix()
    elseif self.physicsMatrix then
        matrix = exact
    else
        local parent = self.parent
        while parent and not parent.getWorldMatrix do
            parent = parent.parent
        end
        -- Physics interpolation changes the ancestor pose, not the imported
        -- local pose. Dropping poseMatrix here collapses animated model scales.
        local localMatrix = self.poseMatrix and self._posedLocal or self._localTransform
        if parent then
            local pm = parent:getRenderWorldMatrix()
            if self.inheritScale == false then
                pm = Affine.rotation(pm, self._renderParentFrame)
                self._renderParentFrame = pm
            end
            self._renderTransform = self._renderTransform or Math.identity()
            matrix = Math.multiply(pm, localMatrix, self._renderTransform)
        else
            matrix = self._transform
        end
    end
    self._renderValues = self._renderValues or {}
    local changed = self._renderRevision == nil or not wasInterpolated
    for i = 1, 16 do
        if self._renderValues[i] ~= matrix[i] then
            changed = true
        end
        self._renderValues[i] = matrix[i]
    end
    if changed then
        self._renderRevision = (self._renderRevision or 0) + 1
    end
    return matrix
end

-- Returns the world position the renderer uses this frame (interpolated between physics steps) as {
-- x, y, z }.
function Node3D:getRenderWorldPosition(out)
    out = out or {}
    local m = self:getRenderWorldMatrix()
    out[1], out[2], out[3] = m[4], m[8], m[12]
    return out
end

-- Returns the world position as { x, y, z }; pass out to reuse a table.
function Node3D:getWorldPosition(out)
    out = out or {}
    local m = self:getWorldMatrix()
    out[1], out[2], out[3] = m[4], m[8], m[12]
    return out
end

local function frameOf(matrix)
    return require('source.engine.math.cframe').fromAffine(matrix)
end

-- Returns the world transform as a CFrame.
function Node3D:getWorldCFrame()
    return frameOf(self:getWorldMatrix())
end

-- Returns the world transform the renderer uses this frame as a CFrame: with physics
-- interpolation, a blend of the last two physics steps (smooth to follow with a camera); otherwise
-- the same as getWorldCFrame.
function Node3D:getRenderWorldCFrame()
    return frameOf(self:getRenderWorldMatrix())
end

function Node3D:getCFrame()
    return frameOf(self:getLocalMatrix())
end

-- Sets the local transform from a CFrame.
function Node3D:setCFrame(frame)
    local p, r = Affine.decompose(frame.matrix)
    return self:setLocalTransform({ position = p, rotation = r })
end
require('./transformApi').install(Node3D)

-- Pose properties in the style of Roblox: `node.cframe` is the local rigid pose and
-- `node.worldCFrame` the world one. Writing keeps the scale (setCFrame / setWorldCFrame).
Node3D.computed = {
    cframe = {
        get = Node3D.getCFrame,
        set = Node3D.setCFrame,
    },
    worldCFrame = {
        get = Node3D.getWorldCFrame,
        set = Node3D.setWorldCFrame,
    },
}

return Node3D
