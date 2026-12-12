-- Bone3D.transform: an offset on top of the animated pose that bends the skin, costs nothing when
-- unused and returns to the animation when cleared.
local CFrame = require('source.engine.math.cframe')
local Module = {}

local function distance(a, b)
    return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
end

local function skinSum(objects)
    local sum = 0
    for _, object in ipairs(objects) do
        for _, matrix in ipairs(object.skin and object.skin.matrices or {}) do
            for i = 1, 16 do
                sum = sum + matrix[i] * i
            end
        end
    end
    return sum
end

function Module.run(self)
    local Resources = require('source.engine.core.resources')
    local World3D = require('source.engine.world.world')
    local Models = require('source.engine.import.models')
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local world =
        World3D.new(resources, require('source.engine.graphics.lighting.defaults').create())
    local asset = Models.load('assets/models/characters/player.glb', resources)
    local _, root = Models.instantiate(world, asset, { name = 'Hero' })
    local animator = asset.animator

    local bone, child
    for _, n in ipairs(asset.nodes) do
        local first = n.isBone and n.children[1] and asset.nodes[n.children[1] + 1]
        if first and first.isBone then
            bone, child = n.instance, first.instance
            break
        end
    end
    local function settle()
        for _ = 1, 3 do
            animator:update(1 / 30)
        end
    end
    settle()
    local modifiers = #animator.modifiers
    local before = child:getWorldPosition()
    local skinBefore = skinSum(asset.objects)

    bone.transform = CFrame.angles(math.rad(40), 0, math.rad(40))
    settle()
    self:check(
        distance(child:getWorldPosition(), before) > 1e-3,
        'A bone offset moves the bones below it'
    )
    self:check(skinSum(asset.objects) ~= skinBefore, 'A bone offset changes the skin matrices')
    self:check(#animator.modifiers == modifiers + 1, 'The offset modifier is attached while used')

    local moved = child:getWorldPosition()
    settle()
    self:check(
        distance(child:getWorldPosition(), moved) < 1e-5,
        'The offset does not accumulate over pose evaluations'
    )

    bone.transform = CFrame.new(0, 0, 0)
    settle()
    self:check(
        distance(child:getWorldPosition(), before) < 1e-4 and skinSum(asset.objects) == skinBefore,
        'Clearing the offset returns to the animated pose'
    )
    self:check(#animator.modifiers == modifiers, 'No offset left: the modifier is detached')

    bone.transformPosition = { 1, 2, 3 }
    bone.transformRotation = { 0, 30, 0 }
    local p, r = bone.transform:position(), bone.transformRotation
    self:check(
        math.abs(p[1] - 1) < 1e-5 and math.abs(p[3] - 3) < 1e-5 and math.abs(r[2] - 30) < 1e-3,
        'transformPosition and transformRotation are the parts of transform'
    )
    bone.transformPosition, bone.transformRotation = { 0, 0, 0 }, { 0, 0, 0 }
    self:check(#animator.modifiers == modifiers, 'Zeroing both parts clears the offset')
    self:check(not pcall(function()
        bone.transform = 5
    end), 'transform only accepts a CFrame')
    root:destroy()
end

return Module
