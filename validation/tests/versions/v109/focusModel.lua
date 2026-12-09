-- Focus model: scenes are always updated, `scene.focused` tells them whether to run fully.
local Manager = require('source.engine.core.sceneManager')
local Systems = require('source.engine.scenes.systems')
local Layout = require('source.engine.scenes.layout')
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
    local ran = {}
    local systems = Systems.new({})
    systems:add('a', {
        update = function(_, dt)
            ran.a = dt
        end,
    })
    systems:add('b', {
        update = function(_, dt)
            ran.b = dt
        end,
    })
    systems:update('b', 0.5)
    self:check(ran.a == nil and ran.b == 0.5, 'systems:update(name, dt) runs one system')
    local ok, message = pcall(Layout.validate, 'x', { runInBackground = true })
    self:check(
        not ok and tostring(message):find('focus', 1, true) ~= nil,
        'runInBackground is rejected with a pointer to scene.focused'
    )
end

return Module
