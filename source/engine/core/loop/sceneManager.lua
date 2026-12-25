local unpack = require('../../math.array').unpack
local ipairs = require('../../math.array').ipairs
local Time = require('./time')
local Audio = require('../../audio')
local Data = require('../../persistence.data')
local Traceback = require('../util.traceback')
local Resources = require('../resources')

local Manager = {}
Manager.__index = Manager

function Manager.new(options)
    options = options or {}
    local clock = Time.new()
    local resources = require('source.engine.core.resources').new(options.manifest)
    local journal = require('source.engine.debug.log.journal').new()
    resources.store.journal = journal
    local self = setmetatable({
        stack = {},
        frozen = {}, -- key -> { scenes } put aside by `freeze`, alive but not updated or drawn
        focused = true,
        frameDelta = 0,
        frameTime = 0,
        time = clock,
        journal = journal,
        -- The null object until the `profiler` plugin installs the real one (plugins/init.lua).
        profiler = require('source.engine.debug.profile.nullProfiler'),
        resources = resources,
        data = Data.new(),
        audio = Audio.new({ clock = clock, resources = resources:scope() }),
        -- Project-wide named actions (see input/inputMap/); scenes read and extend it.
        inputMap = require('source.engine.input.inputMap').new(),
    }, Manager)
    self.services = require('source.engine.scenes.runtime.services').new(self)
    require('source.engine.plugins').installServices(self)
    -- Development aid (see debug/hotReload.lua); `options.hotReload` carries its settings.
    if options.hotReload then
        self.hotReload = require('source.engine.debug.hotReload').new(self, options.hotReload)
    end
    return self
end

local function dispose(scene)
    require('source.engine.core.util.cleanup').run({
        function()
            if scene.input then
                scene.input:reset()
                scene.input:close()
            end
        end,
        function()
            if scene.exit then
                scene:exit()
            end
        end,
        function()
            if scene.release then
                scene:release()
            end
        end,
    })
end

function Manager:prepare(factory, ...)
    assert(not self._transitioning, 'Scene transitions are not reentrant')
    self._transitioning = true
    local arguments = { ... }
    local argumentCount = select('#', ...)
    local scene
    Resources.hold()
    local ok, err = xpcall(function()
        scene = factory(self, unpack(arguments, 1, argumentCount))
        if scene.load then
            scene:load()
        end
        if scene.enter then
            scene:enter()
        end
    end, Traceback.handler)
    self._transitioning = false
    if not ok then
        if scene and scene.release then
            pcall(scene.release, scene)
        end
        Resources.settle()
        self.lastSceneError = tostring(err)
        error('Scene load failed: ' .. tostring(err), 0)
    end
    Resources.settle()
    return scene
end

-- Frozen scenes ------------------------------------------------------------------------------
-- `switch` throws the old scenes away. `freeze` puts them aside under a key instead, with
-- everything they own (world, physics, resources, state), and `thaw` brings them back: a mini-game
-- or a menu can run on top of a game that continues where it was left. Like music: switch
-- = stop and play, freeze/thaw = pause and resume, drop = stop.

-- Puts a scene to rest. A scene may define suspend(); its input and audio are always silenced.
local function suspendScene(scene)
    if scene.input then
        scene.input:reset()
    end
    if scene.audio and scene.audio.pause then
        scene.audio:pause()
    end
    if scene.suspend then
        scene:suspend()
    end
    scene.suspended = true
end

local function resumeScene(scene, manager)
    scene.suspended = nil
    if scene.world and scene.world.invalidateRender then
        scene.world:invalidateRender()
    end
    if scene.audio and scene.audio.resume and manager.focused then
        scene.audio:resume()
    end
    if scene.resume then
        scene:resume()
    end
end

-- Runs `action` now, or right after the current update or event when a scene is running: a scene
-- may ask for a transition from its own callbacks.
function Manager:deferTransition(action)
    if self._busy then
        self.pendingCall = action
        return nil
    end
    return action()
end

-- Creates the scene `factory(manager, ...)` and shows it alone; the scenes shown until now are
-- frozen under `key` instead of being released. Returns the new scene. A key that is already in
-- use is an error (thaw or drop it first). When the new scene cannot be created, nothing changes.
function Manager:freeze(key, factory, ...)
    assert(key ~= nil, 'freeze needs a key')
    local arguments, count = { ... }, select('#', ...)
    return self:deferTransition(function()
        if self.frozen[key] then
            self:reportError("A frozen scene named '" .. tostring(key) .. "' already exists")
            return nil
        end
        local ok, scene = pcall(self.prepare, self, factory, unpack(arguments, 1, count))
        if not ok then
            self:reportError(scene)
            return nil, scene
        end
        local old = self.stack
        self.stack = { scene }
        for i = #old, 1, -1 do
            suspendScene(old[i])
        end
        self.frozen[key] = old
        return scene
    end)
end

-- Shows the scenes frozen under `key` again. The scenes shown now are released, or frozen under
-- `options.freeze` (a key) when given: two scenes can take turns without ever being reloaded. A
-- `freeze` key that is already in use is an error, like in freeze, and nothing changes.
function Manager:thaw(key, options)
    return self:deferTransition(function()
        local back = self.frozen[key]
        if not back then
            self:reportError("No frozen scene named '" .. tostring(key) .. "'")
            return nil
        end
        local keep = options and options.freeze
        if keep ~= nil and keep ~= key and self.frozen[keep] then
            self:reportError("A frozen scene named '" .. tostring(keep) .. "' already exists")
            return nil
        end
        self.frozen[key] = nil
        local current = self.stack
        self.stack = back
        if keep ~= nil then
            for i = #current, 1, -1 do
                suspendScene(current[i])
            end
            self.frozen[keep] = current
        else
            local actions = {}
            for i = #current, 1, -1 do
                local scene = current[i]
                actions[#actions + 1] = function()
                    dispose(scene)
                end
            end
            local released, err = pcall(require('source.engine.core.util.cleanup').run, actions)
            if not released then
                self:reportError(err)
            end
            if #current > 0 and jit then
                jit.flush()
            end
        end
        for i = 1, #back do
            resumeScene(back[i], self)
        end
        return back[#back]
    end)
end

-- Releases the scenes frozen under `key` for good.
function Manager:drop(key)
    local scenes = self.frozen[key]
    if not scenes then
        return false
    end
    self.frozen[key] = nil
    local actions = {}
    for i = #scenes, 1, -1 do
        local scene = scenes[i]
        actions[#actions + 1] = function()
            dispose(scene)
        end
    end
    local ok, err = pcall(require('source.engine.core.util.cleanup').run, actions)
    if not ok then
        self:reportError(err)
    end
    return true
end

function Manager:isFrozen(key)
    return self.frozen[key] ~= nil
end

-- The top scene of a frozen group, or nil.
function Manager:getFrozen(key)
    local scenes = self.frozen[key]
    return scenes and scenes[#scenes] or nil
end

function Manager:push(factory, ...)
    if self._busy then
        self.pendingPush = { factory = factory, args = { ... }, count = select('#', ...) }
        return
    end
    local ok, scene = pcall(self.prepare, self, factory, ...)
    if not ok then
        self:reportError(scene)
        return nil, scene
    end
    local old = self.stack[#self.stack]
    if old and old.pause then
        old:pause()
    end
    if old and old.input then
        old.input:reset()
    end
    scene.focused = self.focused
    self.stack[#self.stack + 1] = scene
    return scene
end

function Manager:pop()
    if self._busy then
        self.pendingPop = true
        return
    end
    local scene = table.remove(self.stack)
    if scene then
        local ok, err = pcall(dispose, scene)
        if not ok then
            self:reportError(err)
        end
        if jit then
            jit.flush()
        end
    end
    local old = self.stack[#self.stack]
    if old and old.resume then
        old:resume()
    end
end

function Manager:switch(factory, ...)
    if self._busy then
        self:requestSwitch(factory, ...)
        return nil
    end
    local ok, scene = pcall(self.prepare, self, factory, ...)
    if not ok then
        self:reportError(scene)
        return nil, scene
    end
    self.pendingSwitch = nil
    local old = self.stack
    self.stack = { scene }
    local actions = {}
    for i = #old, 1, -1 do
        local previous = old[i]
        actions[#actions + 1] = function()
            dispose(previous)
        end
    end
    local released, err = pcall(require('source.engine.core.util.cleanup').run, actions)
    if not released then
        self:reportError(err)
    end
    -- Traces can embed constants from scene-owned closures even when their
    -- roots belong to shared engine functions. Retire that code generation
    -- after replacing a scene; ordinary frames never clear the JIT cache.
    if #old > 0 and jit then
        jit.flush()
    end
    return scene
end

function Manager:preload(items)
    return self.resources:preload(items)
end
-- Contact callbacks may request a transition, but never destroy a world while its solver is
-- running.
function Manager:requestSwitch(factory, ...)
    self.pendingSwitch = { factory = factory, arguments = { ... }, count = select('#', ...) }
end

function Manager:update(dt, realDt)
    if self.hotReload and not self._busy then
        self.hotReload:update(realDt or dt)
    end
    if self.drawFinishedAt then
        self.frameGapMilliseconds = (katsa.timer.getTime() - self.drawFinishedAt) * 1000
    end
    -- Diagnostics retain full wall delta even when the caller clamps simulation dt.
    local frameDelta = realDt or dt
    assert(
        type(frameDelta) == 'number' and frameDelta >= 0 and frameDelta < math.huge,
        'Frame delta must be finite and non-negative'
    )
    self.frameDelta = frameDelta
    self.frameTime = self.frameTime + frameDelta
    -- Axes and edges of the named actions are published once per frame, before any scene reads them.
    self.inputMap:pollGamepads(katsa.gamepad)
    self.inputMap:update()
    self.services:update(frameDelta)
    local scene = self.stack[#self.stack]
    -- The scene is always updated: an unfocused or minimised window does not freeze it. The scene's
    -- own code decides what to skip (`scene.focused`, see docs/manual/core-concepts/01-scenes.md), so a
    -- hosted server can keep answering while the gameplay waits.
    if scene and scene.update then
        self._busy = true
        local ok, err = xpcall(function()
            scene:update(self.time:update(dt, scene.simulation == false), dt)
        end, Traceback.handler)
        self._busy = false
        if not ok then
            self.journal:record('Scene update', err, nil, 'scene.update')
            error(err, 0)
        end
    end
    self:flushTransitions()
end

function Manager:draw()
    for _, scene in ipairs(self.stack) do
        if scene.draw then
            scene:draw()
        end
    end
    self.drawFinishedAt = katsa.timer.getTime()
end

function Manager:dispatch(event, ...)
    local scene = self.stack[#self.stack]
    if scene and scene[event] then
        self._busy = true
        local arguments, count = { ... }, select('#', ...)
        local ok, result = xpcall(function()
            return scene[event](scene, unpack(arguments, 1, count))
        end, Traceback.handler)
        self._busy = false
        if not ok then
            error(result, 0)
        end
        self:flushTransitions()
        return result
    end
end

function Manager:flushTransitions()
    local call = self.pendingCall
    if call then
        self.pendingCall = nil
        call()
        return
    end
    local pending = self.pendingSwitch
    if pending then
        self.pendingSwitch, self.pendingPop, self.pendingPush = nil, nil, nil
        self:switch(pending.factory, unpack(pending.arguments, 1, pending.count))
    elseif self.pendingPop then
        self.pendingPop = nil
        self:pop()
    elseif self.pendingPush then
        local push = self.pendingPush
        self.pendingPush = nil
        self:push(push.factory, unpack(push.args, 1, push.count))
    end
end

-- Tells a scene that the window gained or lost focus: its `focus(state, focused)` hook, if the
-- scene's main.lua has one. Returns whether the scene handled it.
local function notifyFocus(manager, scene, focused)
    local lifecycle = scene.lifecycle
    local hook = lifecycle and lifecycle.focus
    if type(hook) ~= 'function' then
        return false
    end
    local ok, err = pcall(hook, scene.state, focused)
    if not ok then
        manager.journal:record('Scene focus', err, nil, 'scene.focus')
    end
    return true
end

function Manager:focus(focused)
    self.focused = focused
    local handled
    for index, scene in ipairs(self.stack) do
        scene.focused = focused
        if focused and scene.world then
            scene.world:invalidateRender()
            for _, node in ipairs(scene.world._node:getDescendants()) do
                if node._worldBoundary and node._world and node._world.invalidateRender then
                    node._world:invalidateRender()
                end
            end
        end
        if scene.input then
            scene.input:reset()
        end
        local result = notifyFocus(self, scene, focused)
        if index == #self.stack then
            handled = result
        end
    end
    -- A top scene without a focus hook gets the default: its audio follows the window.
    local top = self.stack[#self.stack]
    if top and top.audio and not handled then
        if focused then
            top.audio:resume()
        else
            top.audio:pause()
        end
    end
end

function Manager:reportError(message)
    self.journal:record('Scene', message, nil, 'sceneManager')
    self.lastSceneError = tostring(message)
    self.errors = self.errors or {}
    self.errors[#self.errors + 1] = { system = 'Scene', message = self.lastSceneError }
    if #self.errors > 20 then
        table.remove(self.errors, 1)
    end
    local scene = self.stack[#self.stack]
    if
        scene
        and scene.root
        and scene.root:find('World3D/World2D')
        and not scene.root:find('World3D/World2D').released
        and scene.root:find('World3D/World2D').overlays
        and not scene.root:find('World3D/World2D').overlays.destroyed
    then
        scene.sceneErrorLabel = scene.sceneErrorLabel
            or scene.root:find('World3D/World2D'):create('Label', {
                position = { 0, 12, 0, 58 },
                size = { 1, -24, 0, 42 },
                textScaled = true,
                maxTextSize = 13,
                backgroundColor = { 0.3, 0.04, 0.04 },
                textColor = { 1, 0.8, 0.7 },
                zIndex = 500,
            }, scene.root:find('World3D/World2D').overlays)
        scene.sceneErrorLabel.text = self.lastSceneError
    end
end

function Manager:release()
    local stack = self.stack
    self.stack = {}
    local actions = {}
    for _, scenes in pairs(self.frozen) do
        for i = #scenes, 1, -1 do
            local scene = scenes[i]
            actions[#actions + 1] = function()
                dispose(scene)
            end
        end
    end
    self.frozen = {}
    for i = #stack, 1, -1 do
        local scene = stack[i]
        actions[#actions + 1] = function()
            dispose(scene)
        end
    end
    -- Scenes close for good: services are not paused or recreated on the way, only destroyed.
    self.services.closing = true
    actions[#actions + 1] = function()
        self.services:release()
    end
    actions[#actions + 1] = function()
        self.audio:release()
    end
    actions[#actions + 1] = function()
        self.resources:release()
    end
    require('source.engine.core.util.cleanup').run(actions)
end

return Manager
