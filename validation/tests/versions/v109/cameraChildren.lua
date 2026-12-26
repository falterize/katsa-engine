-- Nodes parented to a Camera3D are drawn where the camera carries them: a gun or a flashlight can
-- hang on the camera itself, with no extra node that copies its pose every frame.
-- KATSA_CAMERASHOT=<dir> saves the frames for a visual check.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')

local Module = {}

local WIDTH, HEIGHT = 160, 90

local function render(world, camera, renderer, tag)
    local clock = (renderer._probeClock or 0) + 1
    renderer._probeClock = clock
    local image = renderer:draw(world, camera, clock, true):newImageData()
    local dir = os.getenv('KATSA_CAMERASHOT')
    if dir then
        image:encode('png', dir .. '/' .. tag .. '.png')
    end
    return image
end

local function red(image, x, y)
    local r, g, b = image:getPixel(x, y)
    return r > 0.5 and g < 0.3 and b < 0.3
end

function Module.run(self)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.sky.enabled, settings.fog.enabled, settings.shadows.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    local camera = world:create('Camera3D', {
        position = { 0, 2, 0 },
        rotation = { 10, 40, 0 },
        drawDistance = 100,
    })
    world:setCamera(camera)
    local held = world:create('Mesh3D', {
        name = 'Held',
        position = { 0, 0, 3 },
        size = { 0.6, 0.6, 0.6 },
        color = { 1, 0, 0 },
    }, camera)
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT
    local image = render(world, camera, renderer, 'held')
    self:check(
        red(image, WIDTH / 2, HEIGHT / 2),
        'A mesh parented to the camera is drawn in front of it (centre of the frame)'
    )
    -- Turning the camera carries the child: it stays in the middle of the view.
    camera.rotation = { -15, -70, 0 }
    image = render(world, camera, renderer, 'turned')
    self:check(red(image, WIDTH / 2, HEIGHT / 2), 'The child follows the camera when it turns')
    held.position = { 1.2, 0, 3 }
    image = render(world, camera, renderer, 'right')
    camera:update(WIDTH, HEIGHT)
    local x, y = camera:project(held:getWorldPosition())
    self:check(
        x > WIDTH / 2 + 10
            and red(image, math.floor(x), math.floor(y))
            and not red(image, WIDTH / 2, HEIGHT / 2),
        'A child offset along the camera +X is drawn right of the centre'
    )
    world:release()
end

return Module
