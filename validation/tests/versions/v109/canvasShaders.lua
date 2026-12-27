-- canvas_item shaders (Shader2D): the screen and node coordinates, the picture under the effect
-- (the 3D render included) and textures of their own given as uniforms.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')
local UI = require('source.engine.ui')

local Module = {}

local WIDTH, HEIGHT = 120, 60
local fixtures = 'validation/tests/fixtures/shaders/'

local function near(a, b, tolerance)
    return math.abs(a - b) <= (tolerance or 0.05)
end

-- A world with a red wall filling the view, and a screen UI over it.
-- `density` is the pixels per unit of the screen (a phone's UI scale); 1 by default.
local function scene(density)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.sky.enabled, settings.fog.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 5, 0 }, drawDistance = 800 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    world:create(
        'Mesh3D',
        { name = 'Wall', position = { 0, 5, 40 }, size = { 400, 200, 2 }, color = { 1, 0, 0 } }
    )
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = WIDTH, HEIGHT
    local ui = UI.new(WIDTH, HEIGHT, resources):bindWorld(world)
    ui.parent = world._node
    ui.layoutMode = 'Fit'
    local canvas = katsa.graphics.newCanvas(WIDTH, HEIGHT, { dpiscale = density or 1 })
    local frame = 0
    local function shot()
        frame = frame + 1
        -- As the scene presents a frame: the 3D render first, the interface over it.
        local picture = renderer:draw(world, camera, frame, true)
        ui.backgroundRenderer, ui.backgroundCanvas = renderer, renderer.canvas
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        ui:draw()
        katsa.graphics.setCanvas()
        return canvas:newImageData()
    end
    return { world = world, ui = ui, shot = shot, resources = resources }
end

-- A Shader2D on `parent` (the World2D by default: the whole screen).
local function effect(s, file, properties, parent)
    properties = properties or {}
    properties.name = properties.name or file
    properties.shaderPath = fixtures .. file
    return s.ui:create('Shader2D', properties, parent or s.ui)
end

local function frame(s, properties, parent)
    properties.position = properties.position or { 0, 0, 0, 0 }
    properties.size = properties.size or { 1, 0, 1, 0 }
    return s.ui:create('Frame', properties, parent or s.ui.content)
end

local function screenUV(self)
    local s = scene()
    frame(s, { backgroundColor = { 1, 1, 1 } })
    local node = effect(s, 'screenUV2D.glsl')
    s.shot()
    local image = s.shot()
    local r, g = image:getPixel(WIDTH * 0.25, HEIGHT * 0.75)
    self:check(
        near(r, 0.25) and near(g, 0.75),
        ('SCREEN_UV runs 0..1 over the screen from the top-left (%.2f, %.2f at 25%%, 75%%)'):format(
            r,
            g
        )
    )
    -- On a parent covering the right half, UV runs 0..1 inside the parent and SCREEN_UV over the
    -- screen.
    node:destroy()
    local half = frame(s, {
        position = { 0.5, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 1, 1, 1 },
    })
    effect(s, 'nodeUV2D.glsl', nil, half)
    s.shot()
    image = s.shot()
    r, g = image:getPixel(WIDTH * 0.75, HEIGHT * 0.5)
    local b = select(3, image:getPixel(WIDTH * 0.75, HEIGHT * 0.5))
    self:check(
        near(r, 0.5) and near(g, 0.5) and near(b, 0.75),
        ('UV runs 0..1 inside the parent, SCREEN_UV over the screen (%.2f, %.2f, %.2f)'):format(
            r,
            g,
            b
        )
    )
    s.world:release()
end

local function screenTexture(self)
    local s = scene()
    -- A layer of its own interacts with every layer, Default3D included.
    s.world.shaderLayers:add('Screen', 10)
    local node = effect(s, 'screenOver3D2D.glsl', { shaderLayer = 'Screen' })
    s.shot()
    local r, g, b = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        b > 0.4 and r < 0.1,
        ('hint_screen_texture reads the 3D render under a Shader2D on the World2D whose layer reaches it (%.2f, %.2f, %.2f)'):format(
            r,
            g,
            b
        )
    )
    -- Default2D does not interact with Default3D: there is nothing under the World2D for the effect,
    -- and its opaque result does not cover the 3D render.
    node.shaderLayer = 'Default2D'
    s.shot()
    r, g, b = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        r > 0.4 and b < 0.1,
        ('A Shader2D whose layer does not reach 3D leaves the 3D render untouched (%.2f, %.2f, %.2f)'):format(
            r,
            g,
            b
        )
    )
    -- On an empty panel the effect reads the interface under the panel, only inside it.
    node:destroy()
    frame(s, { backgroundColor = { 1, 0, 0 } })
    local panel = frame(s, {
        position = { 0.5, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundTransparency = 1,
    })
    effect(s, 'screenOver3D2D.glsl', nil, panel)
    s.shot()
    local image = s.shot()
    r, g, b = image:getPixel(WIDTH * 0.75, HEIGHT / 2)
    local lr, _, lb = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    self:check(
        b > 0.9 and r < 0.1 and lr > 0.9 and lb < 0.1,
        ('...and on a panel it reads the interface under the panel, inside the panel only (%.2f %.2f, %.2f %.2f)'):format(
            r,
            b,
            lr,
            lb
        )
    )
    s.world:release()
end

local function ownTexture(self)
    local s = scene()
    local green = katsa.graphics.newCanvas(4, 4)
    katsa.graphics.setCanvas(green)
    katsa.graphics.clear(0, 1, 0, 1)
    katsa.graphics.setCanvas()
    frame(s, { backgroundColor = { 0, 0, 1 } })
    local node = effect(s, 'sampler2D.glsl', { uniforms = { pattern = green } })
    s.shot()
    local image = s.shot()
    local r, g = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    local r2, g2 = image:getPixel(WIDTH * 0.75, HEIGHT / 2)
    self:check(
        g > 0.9 and r < 0.1 and r2 < 0.1 and g2 < 0.1,
        ('A sampler2D uniform shows its own texture (left %.2f %.2f, right %.2f %.2f)'):format(
            r,
            g,
            r2,
            g2
        )
    )
    node.uniforms = { pattern = 'white' }
    s.shot()
    image = s.shot()
    r, g = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    local _, _, blue = image:getPixel(WIDTH * 0.25, HEIGHT / 2)
    self:check(
        r > 0.9 and g > 0.9 and blue > 0.9,
        'A sampler2D uniform also takes a texture path or manifest name'
    )
    s.world:release()
end

-- A Shader2D acts on its parent: the parent's own picture, not its neighbours.
local function parentScope(self)
    local s = scene()
    local panel = frame(s, {
        name = 'Panel',
        position = { 0, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 1, 1, 0 },
    })
    -- A sibling drawn after the panel overlaps its right part.
    frame(s, {
        name = 'Cover',
        position = { 0.25, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 0, 1, 0 },
        zIndex = 2,
    })
    local node = effect(s, 'invert.glsl', nil, panel)
    self:check(
        node.position == nil and node.size == nil and node.layerGroup == 'Default',
        'A Shader2D has no position or size of its own; its layer group says which nodes it skips'
    )
    s.shot()
    local image = s.shot()
    local r, g, b = image:getPixel(WIDTH * 0.1, HEIGHT / 2)
    local cr, cg, cb = image:getPixel(WIDTH * 0.4, HEIGHT / 2)
    local wr = image:getPixel(WIDTH * 0.9, HEIGHT / 2)
    self:check(
        r < 0.1 and g < 0.1 and b > 0.9,
        ('The effect processes its parent (yellow inverted to blue: %.2f %.2f %.2f)'):format(
            r,
            g,
            b
        )
    )
    self:check(
        cr < 0.1 and cg > 0.9 and cb < 0.1 and wr > 0.4,
        ('A sibling drawn later and the 3D render beside the parent stay as they are (%.2f %.2f %.2f, %.2f)'):format(
            cr,
            cg,
            cb,
            wr
        )
    )
    -- transparency: 1 leaves the picture, 0.5 mixes half and half.
    node.transparency = 0.5
    s.shot()
    r, g, b = s.shot():getPixel(WIDTH * 0.1, HEIGHT / 2)
    self:check(
        near(r, 0.5) and near(g, 0.5) and near(b, 0.5),
        ('transparency 0.5 mixes the result with the unprocessed picture (%.2f %.2f %.2f)'):format(
            r,
            g,
            b
        )
    )
    node.transparency = 1
    s.shot()
    r, g, b = s.shot():getPixel(WIDTH * 0.1, HEIGHT / 2)
    self:check(r > 0.9 and g > 0.9 and b < 0.1, 'transparency 1 leaves the picture unchanged')
    node.transparency = 0
    s.ui.content:find('Cover'):destroy()
    -- Nested hosts: an inner effect on a child, then the parent's effect over the whole parent.
    local inner = frame(s, {
        name = 'Inner',
        position = { 0, 0, 0, 0 },
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 1, 1, 0 },
    }, panel)
    effect(s, 'invert.glsl', nil, inner)
    s.shot()
    image = s.shot()
    r, g, b = image:getPixel(WIDTH * 0.1, HEIGHT / 2)
    local or_, og, ob = image:getPixel(WIDTH * 0.35, HEIGHT / 2)
    self:check(
        r > 0.9 and g > 0.9 and b < 0.1 and or_ < 0.1 and ob > 0.9,
        ('Effects on a child and on its parent both apply (inverted twice: %.2f %.2f %.2f; once: %.2f %.2f %.2f)'):format(
            r,
            g,
            b,
            or_,
            og,
            ob
        )
    )
    s.world:release()
end

-- The parent's picture keeps its shape and transparency.
-- A layer that reaches the 3D render (new layers interact with every layer).
local function world2DLayer(s)
    if not s.world.shaderLayers.priorities.Screen then
        s.world.shaderLayers:add('Screen', 10)
    end
end

local function parentShape(self)
    local s = scene()
    local grey = 'invert.glsl'
    local panel = frame(s, {
        name = 'Rounded',
        position = { 0, 0, 0, 0 },
        size = { 1, 0, 1, 0 },
        backgroundColor = { 1, 1, 1 },
    })
    s.ui:create('UICorner', { radius = { 0, 24 } }, panel)
    effect(s, 'opaque2D.glsl', nil, panel)
    s.shot()
    local image = s.shot()
    local r, g, b = image:getPixel(1, 1)
    local cr, cg, cb = image:getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        r > 0.4 and g < 0.1 and b < 0.1 and cr < 0.1 and cg < 0.1 and cb > 0.9,
        ('An opaque effect on a rounded parent stays inside its corners (corner %.2f %.2f %.2f, centre %.2f %.2f %.2f)'):format(
            r,
            g,
            b,
            cr,
            cg,
            cb
        )
    )
    panel.backgroundTransparency = 0.5
    s.shot()
    cr, cg, cb = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        near(cr, 0.25, 0.06) and near(cb, 0.5, 0.06),
        ('An opaque effect on a half transparent parent covers no more than the parent: half blue over the red wall (%.2f %.2f %.2f)'):format(
            cr,
            cg,
            cb
        )
    )
    -- An empty rounded panel with an effect that reads the picture under it (frosted glass): the
    -- result covers the panel's shape, its corners stay clear.
    panel:destroy()
    world2DLayer(s)
    local glass = frame(s, {
        name = 'Glass',
        size = { 1, 0, 1, 0 },
        backgroundTransparency = 1,
    })
    s.ui:create('UICorner', { radius = { 0, 24 } }, glass)
    effect(s, 'underOpaque2D.glsl', { shaderLayer = 'Screen' }, glass)
    s.shot()
    image = s.shot()
    r, g, b = image:getPixel(1, 1)
    cr, cg, cb = image:getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        r > 0.4 and b < 0.1 and cr < 0.1 and cb > 0.9,
        ('Frosted glass on an empty rounded panel keeps its corners (corner %.2f %.2f %.2f, centre %.2f %.2f %.2f)'):format(
            r,
            g,
            b,
            cr,
            cg,
            cb
        )
    )
    glass:destroy()
    -- A faded CanvasGroup: the effect runs on the group's picture, then the group fades.
    local group = s.ui:create('CanvasGroup', {
        name = 'Faded',
        size = { 1, 0, 1, 0 },
        transparency = 0.5,
    }, s.ui.content)
    frame(s, { backgroundColor = { 1, 1, 0 } }, group)
    effect(s, grey, nil, group)
    s.shot()
    r, g, b = s.shot():getPixel(WIDTH / 2, HEIGHT / 2)
    self:check(
        near(r, 0.25, 0.06) and near(g, 0, 0.06) and near(b, 0.5, 0.06),
        ('An effect on a faded CanvasGroup fades with the group (blue at half over the red wall: %.2f %.2f %.2f)'):format(
            r,
            g,
            b
        )
    )
    s.world:release()
end

local function placement(self)
    local s = scene()
    local ok = pcall(effect, s, 'invert.glsl', nil, s.ui)
    self:check(ok, 'A Shader2D may sit right under the World2D')
    local corner = s.ui:create('UICorner', {}, frame(s, {}))
    local okModifier, message = pcall(effect, s, 'invert.glsl', nil, corner)
    self:check(
        not okModifier and tostring(message):find('modifier', 1, true) ~= nil,
        'A Shader2D under another modifier is an error that says why: ' .. tostring(message)
    )
    s.world:release()
end

-- On a screen with more pixels than units (a phone's UI scale of 2) the effect still covers the
-- whole screen: it used to be drawn at half size into the top-left corner.
local function dpiScaled(self)
    local s = scene(2)
    s.world.shaderLayers:add('Screen', 10)
    effect(s, 'screenOver3D2D.glsl', { shaderLayer = 'Screen' })
    s.shot()
    local image = s.shot()
    local pw, ph = image:getDimensions()
    local corner = { image:getPixel(math.floor(pw * 0.9), math.floor(ph * 0.9)) }
    local center = { image:getPixel(math.floor(pw * 0.5), math.floor(ph * 0.5)) }
    self:check(
        pw == WIDTH * 2
            and corner[3] > 0.4
            and corner[1] < 0.1
            and center[3] > 0.4
            and center[1] < 0.1,
        ('A Shader2D on the World2D covers the whole screen at UI scale 2 (%dx%d px, corner %.2f %.2f, center %.2f %.2f)'):format(
            pw,
            ph,
            corner[1],
            corner[3],
            center[1],
            center[3]
        )
    )
    s.world:release()
end

-- A quad is in the texture's units (getDimensions), whatever the texture's density: the left half of
-- a canvas with 2 pixels per unit, drawn through a quad, covers the left half of the target.
local function quadUnits(self)
    local g = katsa.graphics
    local source = g.newCanvas(WIDTH, HEIGHT, { dpiscale = 2 })
    g.setCanvas(source)
    g.clear(0, 0, 1, 1)
    g.setCanvas()
    local target = g.newCanvas(WIDTH, HEIGHT, { dpiscale = 1 })
    local quad = g.newQuad(0, 0, WIDTH / 2, HEIGHT, source)
    g.setCanvas(target)
    g.clear(1, 0, 0, 1)
    g.draw(source, quad, 0, 0)
    g.setCanvas()
    local image = target:newImageData()
    local inside = { image:getPixel(WIDTH * 0.45, HEIGHT * 0.9) }
    local outside = { image:getPixel(WIDTH * 0.55, HEIGHT * 0.5) }
    local qw, qh = select(3, quad:getViewport())
    self:check(
        qw == WIDTH / 2
            and qh == HEIGHT
            and select(1, quad:getTextureDimensions()) == WIDTH
            and inside[3] > 0.9
            and inside[1] < 0.1
            and outside[1] > 0.9,
        ('A quad of a 2x canvas is in its units and drawn at its own size (inside %.2f %.2f, outside %.2f)'):format(
            inside[1],
            inside[3],
            outside[1]
        )
    )
    source:release()
    target:release()
end

function Module.run(self)
    screenUV(self)
    quadUnits(self)
    dpiScaled(self)
    screenTexture(self)
    ownTexture(self)
    parentScope(self)
    parentShape(self)
    placement(self)
end

-- The scene of these checks (a red wall under a screen UI), shared with shaderGroups.lua.
Module.scene = scene
Module.effect = effect
Module.frame = frame

return Module
