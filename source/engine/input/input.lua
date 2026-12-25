local pairs = require('../math.array').pairs
local MODIFIERS = require('./inputMap.events').MODIFIERS

-- Pointer routing, hover, the shared InputMap and text focus. How a scene turns pointers and keys
-- into walking and looking is not the engine's business: a project installs a `controller` (any
-- table with some of `claimPress`, `pressWorld`, `move`, `release`, `cancel`, `reset`, `typing`,
-- `blocked`, `update`, `draw`, `keypressed`, `keyreleased`, `gamepadpressed`, `gamepadreleased`,
-- `trigger`; each is called as `controller:name(input, ...)`).
local Input = {}
Input.__index = Input

-- Calls the controller's hook when it has one; returns what the hook returns.
function Input:control(name, ...)
    local controller = self.controller
    local hook = controller and controller[name]
    if hook then
        return hook(controller, self, ...)
    end
end

function Input.new(scene)
    -- The map belongs to the scene manager, so bindings survive scene changes; a standalone
    -- Input (tests, tools) gets its own.
    local manager = scene.manager
    local map = manager and manager.inputMap or require('source.engine.input.inputMap').new()
    return setmetatable({
        scene = scene,
        map = map,
        -- Actions of the scene's `settings.input`; `close` lets go of them (InputMap counts the
        -- scenes that declare each one, so a scene switch keeps the actions both scenes use).
        sceneActions = map:useSceneActions(scene.settings and scene.settings.input),
        captures = {},
    }, Input)
end

-- Called when the scene ends: its own actions leave the shared map, project actions stay.
function Input:close()
    self.map:releaseSceneActions(self.sceneActions)
    self.sceneActions = {}
end

function Input:reset()
    self:control('reset')
    self.map:reset()
    for id, c in pairs(self.captures) do
        if c.node then
            c.node.ui:pointer(c.node, 'cancel', 0, 0, id)
        end
        if c.pendingClick then
            require('source.engine.world.simulation.picking').each(
                c.pendingClick.detectors,
                'pointerCancel',
                id
            )
        end
    end
    if self.hovered and not self.hovered.destroyed then
        self.hovered.ui:pointer(self.hovered, 'leave', 0, 0, 'mouse')
    end
    self.hovered = nil
    self.hoverX, self.hoverY = nil, nil
    self.captures = {}
    katsa.mouse.setRelativeMode(false)
end
require('./pointers.pointers').install(Input)
require('./pointers.update').install(Input)

-- A side key also feeds its either-side name (`key:ctrl` for lctrl and rctrl), held while one
-- of the two is.
local function feedKey(map, key, strength)
    map:setEventStrength('key:' .. key, strength)
    local either = MODIFIERS[key]
    if either then
        local other = (key:sub(1, 1) == 'l' and 'r' or 'l') .. either
        local state = map.atoms['key:' .. other]
        map:setEventStrength('key:' .. either, math.max(strength, state and state.any or 0))
    end
end

function Input:keypressed(key)
    local focused = require('source.engine.ui.widgets.textFocus').current
    if focused then
        return focused:sendKey(key)
    end
    feedKey(self.map, key, 1)
    self:control('keypressed', key)
    return false
end

function Input:textinput(text)
    local focused = require('source.engine.ui.widgets.textFocus').current
    if focused then
        focused:insertText(text)
        return true
    end
    return false
end

function Input:keyreleased(key)
    feedKey(self.map, key, 0)
    self:control('keyreleased', key)
end

-- Mouse buttons and the wheel reach the map from the scene runtime (any button, not only the
-- pointer's primary one). A wheel notch is a momentary event.
function Input:mapMouseButton(button, down)
    self.map:setEventStrength('mouse:' .. button, down and 1 or 0)
end

function Input:mapWheel(_, y)
    if y ~= 0 then
        self.map:tapEvent(y > 0 and 'wheel:up' or 'wheel:down')
    end
end

-- Presses a named action from code: an InputMap action when the map has it, else the controller's
-- own (the example runtime's Jump and Interact).
function Input:trigger(action)
    if self.map:hasAction(action) then
        self.map:triggerAction(action)
        return
    end
    self:control('trigger', action)
end

function Input:gamepadpressed(pad, button)
    self.map:setEventStrength('pad:' .. button, 1, pad:getIndex())
    self:control('gamepadpressed', button)
end

function Input:gamepadreleased(pad, button)
    self.map:setEventStrength('pad:' .. button, 0, pad:getIndex())
    self:control('gamepadreleased', button)
end

function Input:cancel(id)
    local capture = self.captures[id]
    if not capture then
        return
    end
    if capture.node then
        capture.node.ui:pointer(capture.node, 'cancel', 0, 0, id)
    end
    self:control('cancel', id)
    self.captures[id] = nil
end

function Input:draw()
    self:control('draw')
end

return Input
