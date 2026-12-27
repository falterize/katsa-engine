-- A Shader3D on a layer that does not interact with Default3D switches the engine lighting off on
-- its objects; a shader that defines light() then lights them itself (toon ramps), with no ambient.
-- Without light() the object is drawn flat, as before.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')

local Module = {}

local SIZE = 64

local function scene(shaderPath)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.sky.enabled, settings.fog.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 0, -6 }, drawDistance = 100 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    -- The sun shines from the side: one half of the sphere faces it, the other half does not.
    world:create('DirectionalLight3D', { name = 'Sun', rotation = { 0, 90, 0 }, brightness = 1 })
    local ball = world:create(
        'Mesh3D',
        { name = 'Ball', shape = 'Sphere', size = { 5, 5, 5 }, color = { 1, 1, 1 } }
    )
    world.shaderLayers:add('Toon', 20)
    world.shaderLayers:setInteracts('Toon', 'Default3D', false)
    world:create('Shader3D', { shaderPath = shaderPath, shaderLayer = 'Toon' }, ball)
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = SIZE, SIZE
    local frame = 0
    return function()
        frame = frame + 1
        local picture = renderer:draw(world, camera, frame, true)
        local canvas = katsa.graphics.newCanvas(SIZE, SIZE)
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        katsa.graphics.setCanvas()
        local data = canvas:newImageData()
        local left = select(2, data:getPixel(SIZE * 0.3, SIZE * 0.5))
        local right = select(2, data:getPixel(SIZE * 0.7, SIZE * 0.5))
        canvas:release()
        return left, right
    end
end

function Module.run(self)
    local shot = scene('validation/tests/fixtures/shaders/toon.glsl')
    shot()
    local a, b = shot()
    local lit, dark = math.max(a, b), math.min(a, b)
    self:check(
        lit > 0.3 and dark < 0.05,
        ('light() lights an object whose engine lighting a shader layer switched off, without ambient (%.2f lit, %.2f dark)'):format(
            lit,
            dark
        )
    )
    shot = scene('validation/tests/fixtures/shaders/green.glsl')
    shot()
    a, b = shot()
    self:check(
        a > 0.5 and math.abs(a - b) < 0.02,
        ('Without light() such an object is drawn flat (%.2f, %.2f)'):format(a, b)
    )
end

return Module
