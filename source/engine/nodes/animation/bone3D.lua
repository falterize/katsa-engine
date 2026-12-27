local Describe = require('../../core.util.describe')
-- Bone3D: a skeleton bone of an instantiated model, as a node.
--
--   bone.transform = CFrame.angles(0, math.rad(30), 0)   -- turn the bone 30 degrees (Roblox style)
--   bone.transformPosition = { 0, 2, 0 }                 -- the same offset as inspector fields
--   bone.transform = CFrame.new(0, 0, 0)                 -- back to the animation
--
-- `transform` is an offset on top of the animated pose in the bone's own frame: it bends the skin
-- and moves what is parented to the bone. Bones without an offset cost nothing (see boneOffsets).
-- `position`, `rotation` and `scale` of this node, in contrast, only move the node and its
-- children; the skin follows the skeleton, not the node.
local Node = require('../core.baseNode')
local Affine = require('../../math.affine')
local CFrame = require('../../math.cframe')
local Math = require('../../math.math3d')
local BoneOffsets = require('../../animation.skeleton.boneOffsets')
local Animator = require('./animator')
local Properties = require('source.engine.nodes.core.properties')

local Bone = Node.define('Bone3D', 'Node3D')

local IDENTITY, UNIT = Math.identity(), { 1, 1, 1 }

-- The offset matrix and its position / rotation (degrees) parts.
local function parts(bone)
    return Affine.decompose(rawget(bone, '_offset') or IDENTITY)
end

local function assign(bone, matrix)
    local animator = Animator.of(bone)
    if not animator then
        assert(
            BoneOffsets.isIdentity(matrix),
            'Bone3D.transform needs the Animator of a skinned model'
        )
        rawset(bone, '_offset', nil)
        return
    end
    BoneOffsets.of(animator):set(bone, matrix)
end

local function getTransform(bone)
    return CFrame.fromAffine(rawget(bone, '_offset') or IDENTITY)
end

local function setTransform(bone, frame)
    if not (getmetatable(frame) == CFrame) then
        error('Bone3D.transform must be a CFrame, got ' .. Describe.value(frame))
    end
    assign(bone, frame:toMatrix())
end

local function getPosition(bone)
    return (parts(bone))
end

local function setPosition(bone, value)
    local _, rotation = parts(bone)
    assign(bone, Math.compose(value, rotation, UNIT))
end

local function getRotation(bone)
    local _, rotation = parts(bone)
    return rotation
end

local function setRotation(bone, value)
    assign(bone, Math.compose(getPosition(bone), value, UNIT))
end

Bone.computed = {
    transform = { get = getTransform, set = setTransform },
    transformPosition = { get = getPosition, set = setPosition },
    transformRotation = { get = getRotation, set = setRotation },
}

Properties.define(Bone, {
    { 'transformPosition', type = 'vector3', get = getPosition },
    { 'transformRotation', type = 'vector3', get = getRotation },
    { 'restPosition', type = 'vector3', readOnly = true },
    { 'restRotation', type = 'table', readOnly = true, labels = { 'X', 'Y', 'Z', 'W' } },
    { 'restScale', type = 'vector3', readOnly = true },
})

return Bone
