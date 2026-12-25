-- The screen: a line that lists the controls, and on a phone or tablet the touch controls.
local Interface = { className = 'Interface' }
Interface.__index = Interface

local CONTROLS = 'WASD / left stick: move    Mouse / right stick: look    Space / A: jump    '
    .. 'Shift / L3: run    Wheel / d-pad: zoom    Esc: free the mouse'

function Interface.new(state)
    local ui = state.world2D
    local self = setmetatable({}, Interface)
    if state.controls.touch then
        self.touch = TouchControls.new(state.scene, state.camera)
    else
        self.help = ui:create('Label', {
            name = 'Controls',
            position = { 0, 16, 1, -40 },
            size = { 1, -32, 0, 28 },
            text = CONTROLS,
            fontSize = 16,
            textColor = { 1, 1, 1 },
            backgroundTransparency = 1,
        }, ui.content)
    end
    return self
end

return Interface
