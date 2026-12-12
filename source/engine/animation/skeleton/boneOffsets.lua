-- Bone offsets: the skeleton modifier behind `Bone3D.transform`. An offset is a rigid pose applied
-- on top of the animated pose in the bone's own frame (the Roblox Bone.Transform), so it bends the
-- skin and moves everything parented to the bone.
--
-- Cost model: only bones with a non-identity offset are listed. The modifier is attached to the
-- Animator while the list is not empty and detached when it empties, so a skeleton without offsets
-- pays nothing. It runs once per pose evaluation, right after sampling, and edits the freshly
-- sampled translation/rotation (sampling rewrites them every evaluation, so offsets never
-- accumulate). Scale is untouched, so an offset never creates shear.
local M = require('../../math.math3d')
local CFrame = require('../../math.cframe')
local Pose = require('./pose')

local BoneOffsets = {}
BoneOffsets.__index = BoneOffsets

-- Lower than the default 0 of other modifiers (IK), so they see the offset pose.
BoneOffsets.PRIORITY = -1000

local ZERO, UNIT = { 0, 0, 0 }, { 1, 1, 1 }
local rotation, combined = {}, {}

function BoneOffsets.isIdentity(matrix)
    for i = 1, 16 do
        local expected = (i == 1 or i == 6 or i == 11 or i == 16) and 1 or 0
        if math.abs(matrix[i] - expected) > 1e-9 then
            return false
        end
    end
    return true
end

-- Applies `offset` (a rigid 4x4 matrix) to a skeleton node's sampled translation and rotation.
-- The offset translation is expressed in the bone's frame and scaled by the bone's own scale, like
-- a child node placed in it.
function BoneOffsets.apply(node, offset)
    M.trs(ZERO, node.rotation, UNIT, rotation)
    local scale, translation = node.scale, node.translation
    local x, y, z = M.transform(
        rotation,
        scale[1] * offset[4],
        scale[2] * offset[8],
        scale[3] * offset[12],
        0
    )
    translation[1], translation[2], translation[3] =
        translation[1] + x, translation[2] + y, translation[3] + z
    M.multiply(rotation, offset, combined)
    local q = Pose.normalize(CFrame.matrixToQuaternion(combined))
    local target = node.rotation
    target[1], target[2], target[3], target[4] = q[1], q[2], q[3], q[4]
end

-- The offsets of one Animator (created on first use, see `BoneOffsets.of`).
function BoneOffsets.of(animator)
    local offsets = rawget(animator, '_boneOffsets')
    if not offsets then
        offsets = setmetatable(
            { host = animator, bones = {}, listed = {}, priority = BoneOffsets.PRIORITY },
            BoneOffsets
        )
        rawset(animator, '_boneOffsets', offsets)
    end
    return offsets
end

-- Sets (or, for nil / identity, clears) the offset of a Bone3D. Takes effect at the next pose
-- evaluation of the Animator.
function BoneOffsets:set(bone, matrix)
    if matrix and not BoneOffsets.isIdentity(matrix) then
        rawset(bone, '_offset', matrix)
        if not self.listed[bone] then
            self.listed[bone] = true
            self.bones[#self.bones + 1] = bone
        end
        if not self.animator then
            self.host:addModifier(self)
        end
        return
    end
    rawset(bone, '_offset', nil)
    if self.listed[bone] then
        self.listed[bone] = nil
        for i, listed in ipairs(self.bones) do
            if listed == bone then
                table.remove(self.bones, i)
                break
            end
        end
    end
    if #self.bones == 0 and self.animator then
        self.host:removeModifier(self)
    end
end

-- Modifier entry point (see Animator:addModifier). Destroyed bones leave the list here.
function BoneOffsets:process()
    local bones, listed = self.bones, self.listed
    local write = 1
    for i = 1, #bones do
        local bone = bones[i]
        local offset = not bone.destroyed and rawget(bone, '_offset')
        if offset then
            BoneOffsets.apply(rawget(bone, '_skeletonNode'), offset)
            bones[write] = bone
            write = write + 1
        else
            listed[bone] = nil
        end
    end
    for i = #bones, write, -1 do
        bones[i] = nil
    end
end

return BoneOffsets
