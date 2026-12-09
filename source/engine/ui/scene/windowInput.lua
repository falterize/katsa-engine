-- Pointer, wheel and keyboard routing for a UI that is not a scene's: the UI of a Window node
-- (see nodes/core/windowNode.lua). A scene's UI gets these from the scene input (input/pointers);
-- this is the same press / move / release gesture without the scene's world picking, joystick or
-- camera: a pressed node captures the pointer until release, scroll frames take over drags, and
-- hover enters and leaves nodes. Coordinates are window units; the UI draws at scale 1.
local pairs = require('../../math.array').pairs
local Capture = require('source.engine.input.pointers.uiCapture')
local TextFocus = require('../widgets.textFocus')

local WindowInput = {}
WindowInput.__index = WindowInput

function WindowInput.new(ui)
    return setmetatable({ ui = ui, captures = {} }, WindowInput)
end

function WindowInput:press(id, x, y)
    local node = self.ui:hit(x, y)
    local focused = TextFocus.current
    if focused and focused ~= node then
        focused:blur()
    end
    if not node then
        return
    end
    for _, capture in pairs(self.captures) do
        if capture.node == node then
            return
        end
    end
    local capture = Capture.new(node, x, y)
    self.captures[id] = capture
    Capture.press(capture, x, y, id)
end

function WindowInput:hover(x, y)
    local node = self.ui:hit(x, y)
    if self.hovered ~= node then
        if self.hovered and not self.hovered.destroyed then
            self.hovered.ui:pointer(self.hovered, 'leave', x, y, 'mouse')
        end
        self.hovered = node
        if node then
            node.ui:pointer(node, 'enter', x, y, 'mouse')
        end
    end
    if node then
        node.ui:pointer(node, 'hover', x, y, 'mouse')
    end
end

function WindowInput:move(id, x, y)
    local capture = self.captures[id]
    if capture then
        capture.lastX, capture.lastY = x, y
        Capture.move(capture, x, y, id)
    elseif id == 'mouse' then
        self:hover(x, y)
    end
    self.x, self.y = x, y
end

function WindowInput:release(id, x, y)
    local capture = self.captures[id]
    if capture then
        self.captures[id] = nil
        Capture.release(capture, x, y, id)
    end
end

function WindowInput:wheel(dx, dy)
    if self.x then
        self.ui:wheel(self.x, self.y, dy, dx)
    end
end

-- Keys and text go to the focused TextBox of this UI; returns whether one took them.
function WindowInput:keypressed(key)
    local focused = TextFocus.current
    if focused and focused.ui == self.ui then
        return focused:sendKey(key)
    end
    return false
end

function WindowInput:textinput(text)
    local focused = TextFocus.current
    if focused and focused.ui == self.ui then
        focused:insertText(text)
        return true
    end
    return false
end

-- Cancels what the pointers hold (the window lost its UI or was frozen).
function WindowInput:reset()
    for id, capture in pairs(self.captures) do
        if not capture.node.destroyed then
            capture.node.ui:pointer(capture.node, 'cancel', 0, 0, id)
        end
    end
    self.captures = {}
    if self.hovered and not self.hovered.destroyed then
        self.hovered.ui:pointer(self.hovered, 'leave', 0, 0, 'mouse')
    end
    self.hovered = nil
end

return WindowInput
