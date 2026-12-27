-- Shaders choose their nodes by layer group, as a camera does: a Shader2D or Shader3D acts on the
-- nodes whose layer group interacts with its own `layerGroup`. In 3D a skipped object is drawn with
-- its own material (a group on a model covers its parts); in 2D a skipped interface node is left out
-- of the effect's picture and painted over its result.
local Resources = require('source.engine.core.resources')
local World3D = require('source.engine.world.world')
local Renderer = require('source.engine.graphics.pipeline.renderer')
local Canvas = require('validation.tests.versions.v109.canvasShaders')

local Module = {}

local SIZE = 64
local fixtures = 'validation/tests/fixtures/shaders/'

local function near(a, b, tolerance)
    return math.abs(a - b) <= (tolerance or 0.08)
end

local function rgb(image, fx, fy)
    local w, h = image:getDimensions()
    local r, g, b = image:getPixel(math.floor(w * fx), math.floor(h * fy))
    return { r, g, b }
end

local function text(c)
    return ('%.2f %.2f %.2f'):format(c[1], c[2], c[3])
end

local function is(c, r, g, b)
    return near(c[1], r) and near(c[2], g) and near(c[3], b)
end

-- The red material, lit (its brightness depends on the light): red without green or blue.
local function reddish(c)
    return c[1] > 0.3 and c[2] < 0.05 and c[3] < 0.05
end

-- The same for the green material.
local function greenish(c)
    return c[2] > 0.3 and c[1] < 0.05 and c[3] < 0.05
end

-- A PSX snap on the whole world that a monster skips: a Shader3D on the World3D in the group
-- 'Psx', the monster model (a Node3D in the group 'Monster' holding a plain Mesh3D) out of reach.
local function world3D(self)
    local resources = Resources.new(require('validation.tests.fixtures.manifest'))
    local settings = require('source.engine.graphics.lighting.defaults').create()
    settings.shadows.enabled, settings.sky.enabled, settings.fog.enabled = false, false, false
    settings.ambient = { 255, 255, 255 }
    local world = World3D.new(resources, settings)
    local camera = world:addCamera({ position = { 0, 0, -8 }, drawDistance = 100 })
    world:setCamera(camera)
    world.environment.render.msaa, world.environment.render.renderDensity = 0, 1
    local groups = world.layerGroups
    groups:add('Psx')
    groups:add('Monster')
    groups:set('Psx', 'Monster', false)
    local wall = world:create('Mesh3D', {
        name = 'Wall',
        position = { -2, 0, 0 },
        size = { 3, 3, 3 },
        color = { 1, 0, 0 },
    })
    local monster = world:create('Node3D', {
        name = 'Monster',
        position = { 2, 0, 0 },
        layerGroup = 'Monster',
    })
    local body =
        world:create('Mesh3D', { name = 'Body', size = { 3, 3, 3 }, color = { 1, 0, 0 } }, monster)
    local snap = world:create('Shader3D', {
        name = 'Snap',
        shaderPath = fixtures .. 'green.glsl',
        layerGroup = 'Psx',
    })
    local renderer = Renderer.new(resources)
    renderer.targetWidth, renderer.targetHeight = SIZE, SIZE
    local frame = 0
    local function shot()
        frame = frame + 1
        renderer:draw(world, camera, frame, true)
        frame = frame + 1
        local picture = renderer:draw(world, camera, frame, true)
        local canvas = katsa.graphics.newCanvas(SIZE, SIZE)
        katsa.graphics.setCanvas(canvas)
        katsa.graphics.clear(0, 0, 0, 1)
        katsa.graphics.draw(picture)
        katsa.graphics.setCanvas()
        local data = canvas:newImageData()
        canvas:release()
        local a, b = rgb(data, 0.25, 0.5), rgb(data, 0.75, 0.5)
        return a, b
    end
    local a, b = shot()
    -- Which side the monster is on depends on the camera's handedness: one green, one red.
    local green = is(a, 0, 1, 0) and a or is(b, 0, 1, 0) and b
    local red = reddish(a) and a or reddish(b) and b
    self:check(
        green and red and snap.parent == world._node,
        ('A Shader3D on the World3D skips a model whose layer group it does not reach (%s | %s)'):format(
            text(a),
            text(b)
        )
    )
    self:check(
        #(wall._activeShaders or {}) == 1 and #(body._activeShaders or {}) == 0,
        'The group of the model covers its parts: the mesh inside it has no shader'
    )
    groups:set('Psx', 'Monster', true)
    a, b = shot()
    self:check(
        is(a, 0, 1, 0) and is(b, 0, 1, 0),
        ('Once the groups interact the shader acts on the monster too (%s | %s)'):format(
            text(a),
            text(b)
        )
    )
    groups:set('Psx', 'Monster', false)
    snap.layerGroup = 'Default'
    a, b = shot()
    self:check(
        is(a, 0, 1, 0) and is(b, 0, 1, 0),
        ('A shader in the Default group acts on every group (%s | %s)'):format(text(a), text(b))
    )
    -- A group on the mesh itself, and a shader on the model (its own scope) that the group stops.
    snap.layerGroup = 'Psx'
    monster.layerGroup = 'Default'
    body.layerGroup = 'Monster'
    local local3D = world:create('Shader3D', {
        name = 'OnModel',
        shaderPath = fixtures .. 'green.glsl',
        layerGroup = 'Psx',
    }, monster)
    a, b = shot()
    self:check(
        (reddish(a) or reddish(b)) and #(body._activeShaders or {}) == 0,
        ('A mesh in a skipped group is skipped by the shader on the world and on its model (%s | %s)'):format(
            text(a),
            text(b)
        )
    )
    groups:rename('Psx', 'Retro')
    self:check(
        snap.layerGroup == 'Retro' and local3D.layerGroup == 'Retro',
        'Renaming a layer group renames it on the shaders'
    )
    -- A node may name a group before the scene adds it: changing the matrix keeps the name, and
    -- removing a group moves only its own nodes to Default.
    local early = world:create('Node3D', { name = 'Early', layerGroup = 'Later' })
    groups:add('Other')
    groups:add('Later')
    self:check(
        early.layerGroup == 'Later',
        'A group named before it is added survives other changes of the matrix: '
            .. tostring(early.layerGroup)
    )
    groups:remove('Later')
    self:check(
        early.layerGroup == 'Default'
            and monster.layerGroup == 'Default'
            and body.layerGroup == 'Monster',
        'Removing a group moves only its nodes to Default'
    )
    early:destroy()
    local ok, message = pcall(groups.set, groups, 'Nope', 'Default', true)
    self:check(
        not ok and tostring(message):find('Unknown layer group', 1, true),
        'An unknown layer group is reported as a layer group: ' .. tostring(message)
    )
    world:release()
end

-- The screen: an effect on the World2D in the group 'Fx' that does not reach 'HUD'.
local function world2D(self)
    local s = Canvas.scene()
    local groups = s.world.layerGroups
    groups:add('HUD')
    groups:add('Fx')
    groups:set('Fx', 'HUD', false)
    s.world.shaderLayers:add('Screen', 10)
    local hud = Canvas.frame(s, {
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 1, 0, 0 },
        layerGroup = 'HUD',
    })
    local fx = Canvas.effect(s, 'opaque2D.glsl', { shaderLayer = 'Screen', layerGroup = 'Fx' })
    s.shot()
    local image = s.shot()
    local left, right = rgb(image, 0.25, 0.5), rgb(image, 0.75, 0.5)
    self:check(
        is(left, 1, 0, 0) and is(right, 0, 0, 1),
        ('An effect on the World2D leaves the HUD group out and paints it over its result (%s | %s)'):format(
            text(left),
            text(right)
        )
    )
    -- Text and images of the skipped group look as without the effect (they are painted after it
    -- the way the interface is always painted, with straight alpha).
    local function whites(picture)
        local count = 0
        for x = 0, picture:getWidth() - 1 do
            for y = 0, picture:getHeight() - 1 do
                local _, g, b = picture:getPixel(x, y)
                if g > 0.9 and b > 0.9 then
                    count = count + 1
                end
            end
        end
        return count
    end
    local label = s.ui:create('Label', {
        text = 'WWWWWWWW',
        size = { 1, 0, 1, 0 },
        fontSize = 40,
        textColor = { 1, 1, 1 },
        backgroundTransparency = 1,
    }, hud)
    fx.enabled = false
    s.shot()
    local plain = whites(s.shot())
    fx.enabled = true
    s.shot()
    local skipped = whites(s.shot())
    self:check(
        plain > 0 and math.abs(plain - skipped) <= plain * 0.05,
        ('Text of a skipped group is drawn as without the effect (%d white pixels, %d without it)'):format(
            skipped,
            plain
        )
    )
    label:destroy()
    fx.layerGroup = 'Default'
    s.shot()
    image = s.shot()
    left = rgb(image, 0.25, 0.5)
    self:check(
        is(left, 0, 0, 1),
        'In the Default group the effect covers the HUD too: ' .. text(left)
    )
    fx:destroy()
    hud:destroy()

    -- On a panel: the children of the skipped group keep their colours, with the panel's corners.
    local panel = Canvas.frame(s, { backgroundColor = { 1, 1, 1 } })
    s.ui:create('UICorner', { radius = { 0, 6 } }, panel)
    local badge = Canvas.frame(s, {
        size = { 0.5, 0, 1, 0 },
        backgroundColor = { 0, 1, 0 },
        layerGroup = 'HUD',
    }, panel)
    local invert = Canvas.effect(s, 'invert.glsl', { layerGroup = 'Fx' }, panel)
    s.shot()
    image = s.shot()
    left, right = rgb(image, 0.25, 0.5), rgb(image, 0.75, 0.5)
    self:check(
        is(left, 0, 1, 0) and is(right, 0, 0, 0),
        ('A panel effect skips a child of a group it does not reach (%s | %s)'):format(
            text(left),
            text(right)
        )
    )
    -- Two effects: the child skipped by the first goes over its result, and the second still
    -- processes it.
    invert:destroy()
    local first = Canvas.effect(s, 'opaque2D.glsl', { layerGroup = 'Fx', zIndex = 0 }, panel)
    Canvas.effect(s, 'redUp2D.glsl', { zIndex = 1 }, panel)
    s.shot()
    image = s.shot()
    left, right = rgb(image, 0.25, 0.5), rgb(image, 0.75, 0.5)
    self:check(
        is(left, 1, 1, 0) and is(right, 1, 0, 1),
        ('A node skipped by the first of two effects is processed by the second (%s | %s)'):format(
            text(left),
            text(right)
        )
    )
    self:check(badge.layerGroup == 'HUD', 'The interface node keeps its group')
    groups:rename('Fx', 'Effects')
    self:check(first.layerGroup == 'Effects', 'Renaming a layer group renames it on a Shader2D')
    s.world:release()
end

-- A screen effect over the 3D render that leaves the monsters out: the wall behind them is
-- processed, a monster keeps its colours, a pillar in front of it hides it, and the interface over
-- it is processed with the rest.
local function screen3D(self)
    local s = Canvas.scene()
    local world = s.world
    local groups = world.layerGroups
    groups:add('Fx')
    groups:add('Monster')
    groups:set('Fx', 'Monster', false)
    world.shaderLayers:add('Screen', 10)
    local monster = world:create('Node3D', { name = 'Monster', layerGroup = 'Monster' })
    world:create('Mesh3D', {
        name = 'Body',
        position = { 0, 5, 20 },
        size = { 400, 6, 2 },
        color = { 0, 1, 0 },
    }, monster)
    local pillar = world:create('Mesh3D', {
        name = 'Pillar',
        position = { 0, 5, 10 },
        size = { 2, 100, 2 },
        color = { 1, 1, 1 },
    })
    local hud = Canvas.frame(s, {
        position = { 0, 0, 0.3, 0 },
        size = { 0.15, 0, 0.4, 0 },
        backgroundColor = { 1, 1, 0 },
    })
    local drawn = 0
    local Prepass = require('source.engine.graphics.pipeline.depthPrepass')
    local drawVisible = Prepass.drawVisible
    Prepass.drawVisible = function(...)
        drawn = drawn + 1
        return drawVisible(...)
    end
    local fx = Canvas.effect(s, 'opaque2D.glsl', { shaderLayer = 'Screen', layerGroup = 'Fx' })
    s.shot()
    local image = s.shot()
    local body = rgb(image, 0.25, 0.5)
    local column = rgb(image, 0.5, 0.5)
    local corner = rgb(image, 0.05, 0.5)
    local wall = rgb(image, 0.25, 0.95)
    self:check(
        greenish(body) and is(wall, 0, 0, 1),
        ('A screen effect over the 3D render leaves a monster out and processes the rest (monster %s, wall %s)'):format(
            text(body),
            text(wall)
        )
    )
    local w = image:getWidth()
    local holes = 0
    for x = math.floor(w * 0.2), math.floor(w * 0.45) do
        if not greenish(rgb(image, x / w, 0.5)) then
            holes = holes + 1
        end
    end
    self:check(holes == 0, 'The mask has no holes inside the monster: ' .. holes .. ' pixels')
    self:check(
        is(column, 0, 0, 1),
        'An object in front of the monster hides it from the mask: ' .. text(column)
    )
    self:check(
        is(corner, 0, 0, 1),
        'The interface over the monster is processed with the rest: ' .. text(corner)
    )
    groups:set('Fx', 'Monster', true)
    drawn = 0
    s.shot()
    image = s.shot()
    self:check(
        is(rgb(image, 0.25, 0.5), 0, 0, 1) and drawn == 0,
        'Once the groups interact the effect processes the monster and draws no mask'
    )
    groups:set('Fx', 'Monster', false)
    monster.visible = false
    drawn = 0
    s.shot()
    image = s.shot()
    self:check(
        drawn == 0 and is(rgb(image, 0.25, 0.5), 0, 0, 1),
        'With no skipped object on screen no mask is drawn'
    )
    monster.visible = true
    -- With MSAA the mask shares the frame's multisampled depth.
    world.environment.render.msaa = 4
    s.shot()
    image = s.shot()
    body, wall = rgb(image, 0.25, 0.5), rgb(image, 0.25, 0.95)
    self:check(
        greenish(body) and is(wall, 0, 0, 1),
        ('With MSAA the monster is left out too (monster %s, wall %s)'):format(
            text(body),
            text(wall)
        )
    )
    world.environment.render.msaa = 0
    -- Two effects: the first skips the monster, the second (Default) processes it.
    fx.zIndex = 0
    Canvas.effect(s, 'redUp2D.glsl', { shaderLayer = 'Screen', zIndex = 1 })
    s.shot()
    image = s.shot()
    body, wall = rgb(image, 0.25, 0.5), rgb(image, 0.25, 0.95)
    self:check(
        body[1] > 0.95 and body[2] > 0.3 and body[3] < 0.05 and is(wall, 1, 0, 1),
        ('A monster skipped by the first of two screen effects is processed by the second (monster %s, wall %s)'):format(
            text(body),
            text(wall)
        )
    )
    Prepass.drawVisible = drawVisible
    hud:destroy()
    pillar:destroy()
    world:release()
end

function Module.run(self)
    world3D(self)
    world2D(self)
    screen3D(self)
end

return Module
