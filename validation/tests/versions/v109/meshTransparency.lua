-- `transparency = 1` hides a Mesh3D the same way `visible = false` does, also for a mesh reused
-- from a pool (shown, faded out, shown again) and for one with a blended SurfaceAppearance3D.
-- KATSA_TRANSPARENCYSHOT=<dir> saves the frames for a visual check.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')

local Module = {}

local WIDTH, HEIGHT = 160, 90

local function render(world, camera, renderer, tag)
    local clock = (renderer._probeClock or 0) + 1
    renderer._probeClock = clock
    world:updateNodes(1 / 60)
    local image = renderer:draw(world, camera, clock, true):newImageData()
    local dir = os.getenv('KATSA_TRANSPARENCYSHOT')
    if dir then
        image:encode('png', dir .. '/' .. tag .. '.png')
    end
    return image
end

local function red(image)
    local r, g, b = image:getPixel(WIDTH / 2, HEIGHT / 2)
    return r > 0.4 and r > g * 2 and r > b * 2
end

function Module.run(self)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.sky.enabled, settings.fog.enabled, settings.shadows.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    local camera = world:create('Camera3D', { position = { 0, 0, -4 }, drawDistance = 100 })
    world:setCamera(camera)
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT

    for _, case in ipairs({
        { label = 'plain mesh' },
        { label = 'blended surface', surface = true },
        { label = 'one of many equal meshes', copies = 12 },
        { label = 'one of many blended meshes', copies = 12, surface = true },
    }) do
        -- Equal meshes around the tested one, so the renderer may draw them as one batch.
        local copies = {}
        for i = 1, case.copies or 0 do
            local copy = world:create('Mesh3D', {
                name = 'Copy',
                -- Columns at x = +-2.2 and +-4.4, rows at y = -2.2, 0 and 2.2: the centre stays free.
                position = {
                    ((i - 1) % 4 < 2 and -1 or 1) * (2.2 + ((i - 1) % 2) * 2.2),
                    (math.floor((i - 1) / 4) - 1) * 2.2,
                    0,
                },
                size = { 2, 2, 0.1 },
                color = { 1, 0, 0 },
                castShadow = false,
            })
            if case.surface then
                world:create(
                    'SurfaceAppearance3D',
                    { color = { 1, 0, 0 }, alphaMode = 'Blend' },
                    copy
                )
            end
            copies[i] = copy
        end
        local mesh = world:create('Mesh3D', {
            name = 'Pooled',
            size = { 2, 2, 0.1 },
            color = { 1, 0, 0 },
            castShadow = false,
            visible = false,
        })
        if case.surface then
            world:create('SurfaceAppearance3D', { color = { 1, 0, 0 }, alphaMode = 'Blend' }, mesh)
        end
        local hidden = render(world, camera, renderer, case.label .. '-pooled')
        mesh.visible, mesh.transparency = true, 0
        local shown = render(world, camera, renderer, case.label .. '-shown')
        mesh.transparency = 0.5
        render(world, camera, renderer, case.label .. '-half')
        mesh.transparency = 1
        local faded = render(world, camera, renderer, case.label .. '-faded')
        mesh.transparency = 0
        local again = render(world, camera, renderer, case.label .. '-again')
        self:check(
            not red(hidden) and red(shown) and not red(faded) and red(again),
            ('%s: transparency 1 hides a pooled mesh and 0 shows it again (%s %s %s %s)'):format(
                case.label,
                tostring(red(hidden)),
                tostring(red(shown)),
                tostring(red(faded)),
                tostring(red(again))
            )
        )
        mesh:destroy()
        for _, copy in ipairs(copies) do
            copy:destroy()
        end
    end
    world:release()
end

return Module
