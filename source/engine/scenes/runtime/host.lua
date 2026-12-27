local Loader = require('../package.loader')
local Systems = require('./systems')
local RootNode = require('./rootNode')
local Cleanup = require('../../core.util.cleanup')
local SceneTime = require('../../core.loop.sceneTime')
local World = require('../../world.world')
local Renderer = require('../../graphics.pipeline.renderer')
local UI = require('../../ui')
local Input = require('../../input.input')
local TextFocus = require('../../ui.widgets.textFocus')
local ToolKey = require('../../debug.toolKey')
local Modules = require('./modules')
local Describe = require('../../core.util.describe')
local Breadcrumbs = require('source.katsa.host.breadcrumbs')
local Runtime = require('../../core.loop.runtime')

-- The scene host: it owns the engine resources of a scene (world, renderer, UI, input, audio, clock)
-- and routes frames and events to the scene's lifecycle and to the installed modules. Scene scripts
-- own content, systems and gameplay; everything optional (tools, pause menu, touch controls) is a
-- module installed from a module list (see modules.lua).
--
-- A scene's state (what `create` returns) may implement `pointerpressed`, `pointermoved`,
-- `pointerreleased` and `wheelmoved`; they run before the input system sees the event.
local Host = {}
require('./sceneCamera').install(Host)
require('./frame').install(Host)
require('./capture').install(Host)

-- A scene field that is built the first time something reads it (`scene:lazyField(key, build)`):
-- the cost of an optional service is paid by the scenes that use it, not by every load.
local readField = Host.__index

function Host.__index(self, key)
    local lazy = rawget(self, 'lazyFields')
    local build = lazy and lazy[key]
    if build then
        lazy[key] = nil
        local value = build(self)
        rawset(self, key, value)
        return value
    end
    return readField(self, key)
end

function Host:lazyField(key, build)
    local lazy = rawget(self, 'lazyFields')
    if not lazy then
        lazy = {}
        rawset(self, 'lazyFields', lazy)
    end
    lazy[key] = build
end

-- The modules a scene gets when neither the runtime nor its conf names a list: the enabled
-- plugins' modules (devTools) and the Stats/Console overlay. A conf lists `modules = { ... }` to
-- replace it.
local DEFAULT_MODULES = { '@plugins', 'source.engine.debug.console.overlay' }

local BACKENDS = { jolt = true, oimo = true, auto = true }

function Host.new(manager, package, options)
    options = options or {}
    assert(
        options.physicsBackend == nil or BACKENDS[options.physicsBackend],
        'Scene physicsBackend must be jolt, oimo or auto'
    )
    return setmetatable({
        manager = manager,
        data = manager.data,
        package = package,
        time = SceneTime.new(),
        showStats = false,
        focused = true,
        options = options,
        statsHelp = 'F3: toggle Stats',
    }, Host)
end

-- options.prefab: the scene is loaded only to be packed (source/engine/scenes/package/packed): nothing is
-- drawn, so it gets no renderer or overlays, and `baseline` remembers what the host itself put into
-- the world before the scene's create script ran.
function Host:load()
    local prefab = self.options.prefab
    local profiler = self.manager.profiler
    local function mark(stage)
        if not prefab then
            profiler:markLoad(stage)
        end
    end
    if not prefab then
        profiler:beginLoad(self.package.id)
    end
    self.settings = self.package.settings
    self.zone = self.package.id
    self.resources = self.manager.resources:scope({}, self.package.paths)
    self.audio = self.manager.audio:scope(self.resources:scope())
    mark('Resources and audio')
    self.world = World.new(self.resources)
    self.world.prefabs:setScene(self)
    self.root = RootNode.create(self.world)
    self.world.audio = self.audio
    self.audio.worldRoot = self.world._node
    self.renderer = not prefab and Renderer.new(self.resources) or nil
    self._ui = UI.new(1280, 720, self.resources):bindWorld(self.world)
    self._ui.parent = self.world._node
    self._ui.layoutMode = 'Viewport'
    self.input = Input.new(self)
    self.systems = Systems.new(self)
    Modules.install(
        self,
        not prefab and (self.options.modules or self.settings.modules or DEFAULT_MODULES) or nil
    )
    mark('World, renderer and UI')
    self.package:registerNodes(self.world, self.settings.nodes or {})
    require('source.engine.plugins').activateFor(self.world, self.settings.plugins)
    mark('Node types and plugins')
    if not prefab then
        self.manager.services:enter(self)
        self.servicesEntered = true
    end
    -- A prefab runs the scene's own `main`, never the dedicated-server entry.
    self.lifecycle = require('source.engine.scenes.package.layout').lifecycle(
        self.package,
        prefab and 'main' or nil
    )
    if prefab then
        self.baseline = {}
        for _, node in ipairs(self.world._node:getDescendants()) do
            self.baseline[node] = true
        end
    end
    if prefab and self.lifecycle.build then
        -- A prefab scene with scripts keeps `create` for every copy and builds its content in `build`.
        self.state = self.lifecycle.build(self, self.package) or {}
    else
        self.state = assert(
            self.lifecycle.create(self, self.package),
            'Scene create must return state, got ' .. Describe.value(self.package)
        )
    end
    mark('Scene create script')
    self:emit('created')
    if not prefab then
        self:emit('ready')
        self:preparePresentation()
    end
    self:resize(katsa.graphics.getDimensions())
    mark('Overlays and layout')
    if not prefab then
        profiler:finishLoad()
    end
end

Modules.extend(Host)

-- Announces that the scene's content is built so modules can attach their UI ('presentation').
-- The host does it after `create`; a scene whose private UI must come first calls it from `create`
-- itself. Only the first call counts.
function Host:preparePresentation()
    if not self.presented then
        self.presented = true
        self:emit('presentation')
    end
end

function Host:createPhysics2D(options, ui)
    return require('source.engine.scenes.runtime.physics2D').create(self, options, ui)
end

function Host:createPhysics3D(options)
    assert(not self.physics3D, 'Scene physics is already configured')
    local merged = Loader.configure(options or {}, self.options.physics)
    merged.backend = self.options.physicsBackend or merged.backend
    if merged.backend == 'auto' then
        merged.backend = nil
    end
    self.physics3D = self.world:createPhysics(merged)
    return self.physics3D
end

-- The scene's lifecycle: the first frames of every scene go through the same stages, timed by the
-- profiler (`Input`, `Node/gameplay/physics update`, `Audio`, `Scene update`).
function Host:update(dt, realDt)
    ToolKey.poll(self)
    local profiler = self.manager.profiler
    local updateStamp = profiler:begin() or (self.showStats and katsa.timer.getTime())
    local wallDt, focused = self:beginFrame(dt, realDt)
    if not focused then
        self.lifecycle.update(self.state, dt)
        return
    end
    -- The engine's own per-world clocks: the 3D world scales input and cameras itself.
    local worldDt = self.time:scaled(self.world._node)
    self:updateWallTime(wallDt, dt)
    self:emit('update', realDt or worldDt)
    local inputStamp = profiler:begin()
    self.input:update(self:consume('blocksInput') and 0 or worldDt)
    profiler:finish('Input', inputStamp)
    self:emit('beforeUpdate', dt)
    local nodesStamp = profiler:begin()
    self.lifecycle.update(self.state, dt)
    profiler:finish('Node/gameplay/physics update', nodesStamp)
    self._ui:updateCameras()
    self.world:updateCameras(worldDt)
    self:emit('afterUpdate', dt)
    if self.camera then
        self.camera:update(katsa.graphics.getDimensions())
    end
    local audioStamp = profiler:begin()
    self.audio:update(self.camera)
    profiler:finish('Audio', audioStamp)
    if updateStamp then
        self.updateMilliseconds = (katsa.timer.getTime() - updateStamp) * 1000
    end
    profiler:finish('Scene update', updateStamp)
end

-- Adds the time since `stamp` to this frame's `key` in Runtime.timings (the perf log splits the
-- draw phase into the 3D render and the interface with them).
local function addTiming(key, stamp)
    local timings = Runtime.timings
    if timings then
        timings[key] = (timings[key] or 0) + (katsa.timer.getTime() - stamp) * 1000
    end
end

-- The renderer's own phase timings (milliseconds) that the perf log lists under the 3D render.
local RENDER_PHASES = {
    cache = 'cacheCheckMilliseconds',
    culling = 'cullingMilliseconds',
    lights = 'lightSelectionMilliseconds',
    shadowScan = 'shadowScanMilliseconds',
    shadowBuild = 'shadowBuildMilliseconds',
    prepass = 'depthPrepassMilliseconds',
    main = 'mainSubmissionMilliseconds',
    post = 'postMilliseconds',
}

local function addRenderPhases(stats)
    local timings = Runtime.timings
    local phases = timings and timings.render3DPhases
    if not phases then
        return
    end
    for key, field in pairs(RENDER_PHASES) do
        phases[key] = (phases[key] or 0) + (tonumber(stats[field]) or 0)
    end
end

function Host:draw()
    local rendered = self.world.activeCamera ~= nil
    if rendered then
        local renderStamp = katsa.timer.getTime()
        self.renderer:draw(self.world, self.camera, self.time.elapsed)
        addTiming('render3D', renderStamp)
        addRenderPhases(self.renderer.stats)
        self._ui.backgroundCanvas = self.renderer.canvas
        -- Shader2D scene hints (depth, velocity, layer passes) read the renderer that drew the 3D.
        self._ui.backgroundRenderer = self.renderer
        self:emit('afterRender')
    else
        -- A scene can set `clearColor` (alpha 0 shows the desktop through a transparent window).
        local clear = self.clearColor or { 0.03, 0.04, 0.06, 1 }
        katsa.graphics.clear(clear[1], clear[2], clear[3], clear[4])
        self._ui.backgroundCanvas = nil
        self._ui.backgroundRenderer = nil
    end
    if self.lifecycle.draw then
        self.lifecycle.draw(self.state)
    end
    self:emit('beforeUI')
    if rendered then
        self.input:draw()
    end
    local profiler = self.manager.profiler
    local uiStamp = profiler:begin() or (self.showStats and katsa.timer.getTime())
    local interfaceStamp = katsa.timer.getTime()
    Breadcrumbs.phase('draw interface')
    self._ui:draw()
    addTiming('interface', interfaceStamp)
    self._paintRevision = self._ui.revision
    require('source.engine.graphics.debug.orientation').draw(self)
    self:emit('afterUI')
    if uiStamp then
        self.uiMilliseconds = (katsa.timer.getTime() - uiStamp) * 1000
    end
    profiler:finish('Screen UI', uiStamp)
    if self._captures or self._recording then
        self:drawCaptures()
    end
end

-- A scene whose state has `canReuseWindowFrame()` (a static menu) lets the loop present the last
-- image again while nothing changed; `_paintRevision` is the UI revision that image was drawn at.
-- The Stats overlay animates by itself, so it always repaints.
function Host:canReuseWindowFrame()
    local state = self.state
    return not self.showStats
        and state ~= nil
        and state.canReuseWindowFrame ~= nil
        and state:canReuseWindowFrame()
end

function Host:enter()
    if self.camera then
        self.camera:update(katsa.graphics.getDimensions())
    end
end

function Host:resize(width, height)
    self._ui:fit(width, height)
    if self.camera then
        self.camera:update(width, height)
    end
    self:emit('resize', width, height)
end

-- The scene state's own handler for an event, when it has one.
local function stateHook(self, name, ...)
    local state = self.state
    local hook = state and state[name]
    if hook then
        return hook(state, ...)
    end
end

function Host:pointerpressed(id, x, y)
    if self:consume('pointerpressed', id, x, y) then
        return
    end
    stateHook(self, 'pointerpressed', id, x, y)
    self.input:press(id, x, y)
end

function Host:pointermoved(id, x, y, dx, dy)
    if self:consume('pointermoved', id, x, y) then
        return
    end
    stateHook(self, 'pointermoved', id, x, y, dx, dy)
    self.input:move(id, x, y, dx, dy)
end

function Host:pointerreleased(id, x, y)
    self:emit('pointerreleased', id, x, y)
    stateHook(self, 'pointerreleased', id, x, y)
    self.input:release(id, x, y)
end

function Host:pointercancelled(id)
    self:emit('pointercancelled', id)
    self.input:cancel(id)
end

function Host:keypressed(key)
    local menuKey = self.input.menuKey
    -- The scene's own menu key goes straight to its input, before any tool or module sees it.
    if menuKey and key == menuKey and not TextFocus.current then
        self.input:keypressed(key)
        return
    end
    -- Module hotkeys (devTools F1/F2/F4, the pause menu) come first, so a game action bound to the
    -- same key never sees it.
    if self:consume('keypressed', key) then
        return
    end
    if self.input:keypressed(key) then
        return
    end
    self:consume('keyUnhandled', key)
end

function Host:textinput(text)
    if not self:consume('textinput', text) then
        self.input:textinput(text)
    end
end

function Host:keyreleased(key)
    self:emit('keyreleased', key)
    self.input:keyreleased(key)
end

function Host:mousebutton(button, down)
    self:emit('mousebutton', button, down)
    self.input:mapMouseButton(button, down)
end

function Host:gamepadpressed(pad, button)
    if not self:consume('gamepadpressed', pad, button) then
        self.input:gamepadpressed(pad, button)
    end
end

function Host:gamepadreleased(pad, button)
    self.input:gamepadreleased(pad, button)
end

function Host:wheelmoved(x, y)
    if self:consume('wheelmoved', x, y) then
        return
    end
    self.input:mapWheel(x, y)
    -- A scene with its own wheel handling (camera zoom) goes first, then the input controller.
    if stateHook(self, 'wheelmoved', x, y) then
        return
    end
    if self.input.wheelmoved and self.input:wheelmoved(x, y) then
        return
    end
    if not self._ui:wheel(katsa.mouse.getX(), katsa.mouse.getY(), y, x) then
        self:consume('wheelUnhandled', x, y)
    end
end

function Host:pause()
    self:emit('pause')
    self.input:reset()
    self.audio:pause()
end

function Host:resume()
    self.audio:resume()
    self.manager.services:resumeScene(self)
end

-- The scene is frozen under a key (manager:freeze): its services pause until it is thawed.
function Host:suspend()
    self.manager.services:suspend(self)
end

-- Leaving the scene: modules close their panels, input and audio stop, application time resets.
function Host:exit()
    self:emit('exit')
    self.input:reset()
    self.audio:stop()
    self.manager.time:setScale(1)
end

function Host:release()
    if self.released then
        return
    end
    self.released = true
    self:emit('release')
    Cleanup.run({
        function()
            self:releaseCaptures()
        end,
        function()
            if self.servicesEntered then
                self.manager.services:leave(self)
            end
        end,
        function()
            if self.input then
                self.input:reset()
            end
        end,
        function()
            local state = self.state or self.package.instance
            local builds = self.options.prefab and self.lifecycle and self.lifecycle.build
            if state and self.lifecycle and not builds then
                self.lifecycle.destroy(state)
            end
        end,
        function()
            if self.systems then
                self.systems:release()
            end
        end,
        function()
            if self.world then
                self.world:release()
            end
        end,
        function()
            RootNode.release(self.root)
        end,
        function()
            if self.audio then
                self.audio:release()
            end
        end,
        function()
            if self._ui then
                self._ui:release()
            end
        end,
        function()
            if self.renderer then
                self.renderer:release()
            end
        end,
        function()
            if self.resources then
                self.resources:release()
            end
        end,
        function()
            self.package:release()
        end,
    })
end

return Host
