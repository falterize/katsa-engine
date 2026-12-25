-- Focus model: scenes are always updated, `scene.focused` tells them whether to run fully.
local Manager = require('source.engine.core.loop.sceneManager')
local Systems = require('source.engine.scenes.runtime.systems')
local Layout = require('source.engine.scenes.package.layout')
local SceneTime = require('source.engine.core.loop.sceneTime')
local Module = {}

function Module.run(self)
    local manager = Manager.new({})
    local updates, focusCalls = 0, {}
    local scene = {
        update = function()
            updates = updates + 1
        end,
        draw = function() end,
        lifecycle = {
            focus = function(_, focused)
                focusCalls[#focusCalls + 1] = focused
            end,
        },
        state = {},
    }
    manager:push(function()
        return scene
    end)
    self:check(scene.focused == true, 'a pushed scene starts focused')
    manager:focus(false)
    self:check(
        scene.focused == false and focusCalls[1] == false,
        'Manager:focus clears scene.focused and calls the focus hook'
    )
    manager:update(0.01)
    self:check(updates == 1, 'an unfocused scene is still updated')
    manager:focus(true)
    self:check(scene.focused == true and focusCalls[2] == true, 'focus returns to the scene')
    local order = {}
    local systems = Systems.new({})
    systems:add('a', {
        update = function(_, dt)
            order.a = dt
        end,
    })
    systems:add('b', {
        update = function(_, dt)
            order.b = dt
        end,
    })
    systems:update('b', 0.5)
    self:check(order.a == nil and order.b == 0.5, 'systems:update(name, dt) runs one system')
    local phaseRuns = 0
    local owner = { focused = false }
    local plain = Systems.new(owner)
    plain:add('walker', {
        update3D = function()
            phaseRuns = phaseRuns + 1
        end,
    })
    plain:update3D(0.1)
    self:check(phaseRuns == 1, 'Systems never skip a phase; main.lua decides by scene.focused')
    local time = SceneTime.new()
    time:begin(0.5, 0.1)
    time:advance()
    time:begin(0.5, 0.1)
    self:check(
        time.delta == 0.5
            and time.unscaledDelta == 0.1
            and time.elapsed == 0.5
            and math.abs(time.unscaledElapsed - 0.2) < 1e-9,
        'scene.time keeps application and wall deltas apart'
    )
    self:check(
        math.abs(time:scaled({ timeScale = 4 }) - 2) < 1e-9 and time:scaled({ timeScale = 0 }) == 0,
        "scene.time:scaled(world) applies that world's TimeScale to the delta"
    )
    local UI = require('source.engine.ui')
    local emitted, followed, treeDt, treePlane
    local fake = setmetatable({
        particles = {
            update = function(_, dt)
                emitted = dt
            end,
        },
        _tree = {
            update = function(_, dt, plane)
                treeDt, treePlane = dt, plane
            end,
        },
        currentCamera = {
            updateFollow = function()
                followed = true
            end,
        },
    }, { __index = UI })
    fake:updateNodes(0.5)
    self:check(
        emitted == 0.5 and treeDt == 0.5 and treePlane == fake and not followed,
        'World2D:updateNodes runs its own nodes and particles with the scene delta'
    )
    fake:updateCameras()
    self:check(
        followed and UI.updatePhysics == nil and UI.stepPhysics == nil,
        'World2D:updateCameras follows after the scene stepped; there is no automatic physics step'
    )
    local Frame = require('source.engine.scenes.runtime.frame')
    local class = {}
    Frame.install(class)
    local scene = setmetatable({
        time = SceneTime.new(),
        world = { billboards = {} },
        _ui = { update = function() end },
        focused = false,
    }, { __index = class })
    local wallDt, focused = scene:beginFrame(0.2, 0.5)
    self:check(
        wallDt == 0.5
            and focused == false
            and scene.world.frameRealDelta == 0.5
            and scene.time.delta == 0.2,
        'Host and Game share one frame start: frame times and the focus gate'
    )
    local order = {}
    local system = require('source.engine.scenes.runtime.stateSystem').create({
        world = {
            updateNodes = function(_, dt)
                order[#order + 1] = '3D' .. dt
            end,
        },
        world2D = {
            updateNodes = function(_, dt)
                order[#order + 1] = '2D' .. dt
            end,
        },
        update = function(_, dt)
            order[#order + 1] = 'state' .. dt
        end,
    })
    system:update3D(1)
    system:update2D(2)
    self:check(
        table.concat(order, ',') == '3D1,state2,2D2',
        'The shared state system steps both worlds and the state with their own deltas'
    )
    local Runtime = require('source.engine.scenes.package.packed.runtime')
    local seen = {}
    Runtime.update({
        lifecycle = { update = function() end },
        state = {},
        scope = {
            current2D = function()
                return { timeScale = 3 }
            end,
        },
        scene = {
            host = { time = { delta = 0.2 } },
            systems = {
                update = function() end,
                update3D = function(_, dt)
                    seen.d3 = dt
                end,
                update2D = function(_, dt)
                    seen.d2 = dt
                end,
            },
        },
    }, 0.1)
    self:check(
        seen.d3 == 0.1 and math.abs(seen.d2 - 0.6) < 1e-9,
        'A prefab copy gets the 3D delta in update3D and the World2D-scaled delta in update2D'
    )
    self:check(
        Layout.hooks[#Layout.hooks] == 'destroy' and #Layout.hooks == 3,
        'A scene lifecycle has create, update and destroy; focus and draw are optional'
    )
    local ok, message = pcall(Layout.validate, 'x', { runInBackground = true })
    self:check(
        not ok and tostring(message):find('focus', 1, true) ~= nil,
        'runInBackground is rejected with a pointer to scene.focused'
    )
end

return Module
