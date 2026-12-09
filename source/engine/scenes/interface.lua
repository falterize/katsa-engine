local Package = require('./package')
local Cleanup = require('../core.cleanup')
local SceneTime = require('../core.sceneTime')
local Clock = require('../world.clock')

local Interface = {}
Interface.__index = function(self, key)
    local method = Interface[key]
    if method then
        return method
    end
    local state = rawget(self, 'state')
    return state and state[key]
end

local events = {
    'resize',
    'pointerpressed',
    'pointermoved',
    'pointerreleased',
    'pointercancelled',
    'wheelmoved',
    'mousebutton',
    'keypressed',
    'keyreleased',
    'textinput',
    'gamepadadded',
    'gamepadremoved',
    'gamepadpressed',
    'gamepadreleased',
    'gamepadaxis',
    'pause',
    'resume',
    'exit',
}

function Interface.new(manager, source)
    local package = type(source) == 'table' and source or Package.open(source)
    return setmetatable(
        { manager = manager, data = manager.data, package = package, simulation = false, focused = true, time = SceneTime.new() },
        Interface
    )
end

function Interface:load()
    self.lifecycle = require('source.engine.scenes.layout').lifecycle(self.package)
    self.state = self.lifecycle.create(self, self.package)
    for _, name in ipairs(events) do
        local method = self.state[name]
        if method then
            self[name] = function(_, ...)
                return method(self.state, ...)
            end
        end
    end
end

function Interface:update(dt, realDt)
    local state = self.state
    local wallDt = realDt or dt
    self.time:begin(dt, wallDt)
    self.time:advance()
    -- An interface scene has no simulation (dt is 0), but its UI keeps moving in wall time.
    if self.focused then
        local world2D = state.root:find('World3D/World2D')
        local worldDt = Clock.delta(world2D, wallDt)
        world2D:update(wallDt, wallDt)
        if world2D.physics2D then
            world2D.physics2D:update(worldDt)
        end
        world2D:updateNodes(worldDt)
    end
    self.lifecycle.update(state, dt)
end

function Interface:draw()
    local state = self.state
    if self.lifecycle.draw then
        self.lifecycle.draw(state)
    elseif state.draw then
        state:draw()
    else
        state.root:find('World3D/World2D'):draw()
    end
end

function Interface:canReuseWindowFrame()
    local state = self.state
    return state.canReuseWindowFrame and state:canReuseWindowFrame() or false
end

function Interface:release()
    local state = self.state or self.package.instance
    Cleanup.run({
        function()
            if state then
                self.lifecycle.destroy(state)
            end
        end,
        function()
            self.package:release()
        end,
    })
end

return Interface
