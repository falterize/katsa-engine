-- A broken user shader does not stop the game: the error goes to the error journal once, naming the
-- file, and the object, the interface or the sky is drawn without it.
local Resources = require('source.engine.core.resources')
local Journal = require('source.engine.debug.log.journal')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')
local UI = require('source.engine.ui')

local Module = {}

local WIDTH, HEIGHT = 80, 40
local fixtures = 'validation/tests/fixtures/shaders/'

-- A world with a red wall filling the view and a screen UI with a white frame.
local function scene()
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    resources.store.journal = Journal.new()
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.fog.enabled = false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 5, 0 }, drawDistance = 800 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    local wall = world:create(
        'Mesh3D',
        { name = 'Wall', position = { 0, 5, 40 }, size = { 40, 20, 2 }, color = { 1, 0, 0 } }
    )
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT
    local ui = UI.new(WIDTH, HEIGHT, resources):bindWorld(world)
    ui.parent = world._node
    ui.layoutMode = 'Fit'
    local canvas = katsa.graphics.newCanvas(WIDTH, HEIGHT)
    local frame = 0
    local function shot()
        frame = frame + 1
        local picture = renderer:draw(world, camera, frame, true)
        ui.backgroundRenderer, ui.backgroundCanvas = renderer, renderer.canvas
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        ui:draw()
        katsa.graphics.setCanvas()
        return canvas:newImageData()
    end
    return {
        world = world,
        ui = ui,
        wall = wall,
        shot = shot,
        journal = resources.store.journal,
    }
end

-- Draws twice (a cached failure must not be reported again) and returns the last picture, whether
-- drawing raised, and the journal entries.
local function drawTwice(s)
    local ok, image = pcall(function()
        s.shot()
        return s.shot()
    end)
    return ok, image, s.journal.entries
end

-- Entries of the Shaders system that point at `file` and its line 5 (where every fixture breaks).
local function names(entries, file)
    local count = 0
    for _, entry in ipairs(entries) do
        if entry.system == 'Shaders' and entry.message:find(file .. ':5', 1, true) then
            count = count + 1
        end
    end
    return count
end

local function spatial(self)
    local s = scene()
    s.world:create(
        'Shader3D',
        { name = 'Broken', shaderPath = fixtures .. 'broken/spatial.glsl' },
        s.wall
    )
    local ok, image, entries = drawTwice(s)
    self:check(ok, 'A Shader3D that does not compile does not stop the frame')
    local r, g, b = 0, 0, 0
    if ok then
        r, g, b = image:getPixel(WIDTH / 2, HEIGHT / 2)
    end
    self:check(
        r > 0.3 and b < 0.1,
        ('...the mesh is drawn without it (%.2f, %.2f, %.2f)'):format(r, g, b)
    )
    self:check(
        names(entries, 'broken/spatial.glsl') == 1 and #entries == 1,
        ('...and the error is journaled once, naming the file and line (%d entries)'):format(#entries)
    )
    s.world:release()
end

local function canvasItem(self)
    local s = scene()
    s.ui:create(
        'Frame',
        { position = { 0, 0, 0, 0 }, size = { 1, 0, 1, 0 }, backgroundColor = { 1, 1, 1 } },
        s.ui.content
    )
    s.ui:create('Shader2D', {
        name = 'Broken',
        shaderPath = fixtures .. 'broken/canvas.glsl',
        position = { 0, 0, 0, 0 },
        size = { 1, 0, 1, 0 },
    }, s.ui.content)
    local ok, image, entries = drawTwice(s)
    self:check(ok, 'A Shader2D that does not compile does not stop the frame')
    local r, g, b = 0, 0, 0
    if ok then
        r, g, b = image:getPixel(WIDTH / 2, HEIGHT / 2)
    end
    self:check(
        r > 0.9 and g > 0.9 and b > 0.9,
        ('...the interface is drawn without it (%.2f, %.2f, %.2f)'):format(r, g, b)
    )
    self:check(
        names(entries, 'broken/canvas.glsl') == 1 and #entries == 1,
        ('...and the error is journaled once, naming the file and line (%d entries)'):format(#entries)
    )
    s.world:release()
end

local function sky(self)
    local s = scene()
    s.wall:destroy()
    s.world:create('Shader3D', { name = 'BrokenSky', shaderPath = fixtures .. 'broken/sky.glsl' })
    local ok, _, entries = drawTwice(s)
    self:check(ok, 'A sky shader that does not compile does not stop the frame')
    self:check(
        names(entries, 'broken/sky.glsl') == 1 and #entries == 1,
        ('...and the error is journaled once, naming the file and line (%d entries)'):format(#entries)
    )
    s.world:release()
end

function Module.run(self)
    spatial(self)
    canvasItem(self)
    sky(self)
end

return Module
