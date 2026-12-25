-- Event text: the kinds, buttons and axes a binding can name, the `InputMap.event` constructors and
-- the parser that turns `key:ctrl+key:s` or `pad:a@2` into a canonical binding.
local ipairs = require('source.engine.math.array').ipairs
local pairs = require('source.engine.math.array').pairs
local InputMap = require('./class')

local DEFAULT_DEADZONE = 0.2 -- same radial zone as katsa.gamepad sticks in Input
-- Side keys -> the name that stands for either side: `key:ctrl` is down while lctrl or rctrl is
-- (Input feeds both names), so `key:ctrl+key:s` works with either Ctrl key.
local MODIFIERS = {
    lctrl = 'ctrl',
    rctrl = 'ctrl',
    lshift = 'shift',
    rshift = 'shift',
    lalt = 'alt',
    ralt = 'alt',
    lgui = 'gui',
    rgui = 'gui',
}
local EITHER_SIDE = {}
for _, name in pairs(MODIFIERS) do
    EITHER_SIDE[name] = true
end
local KINDS = { key = true, mouse = true, wheel = true, pad = true, axis = true }
local BUTTONS = {
    a = true,
    b = true,
    x = true,
    y = true,
    back = true,
    guide = true,
    start = true,
    leftstick = true,
    rightstick = true,
    leftshoulder = true,
    rightshoulder = true,
    dpup = true,
    dpdown = true,
    dpleft = true,
    dpright = true,
    misc1 = true,
    paddle1 = true,
    paddle2 = true,
    paddle3 = true,
    paddle4 = true,
    touchpad = true,
}
-- axis -> { negative direction, positive direction }; false = a trigger (0..1, one direction)
local AXES = {
    leftx = { 'left', 'right' },
    lefty = { 'up', 'down' },
    rightx = { 'left', 'right' },
    righty = { 'up', 'down' },
    triggerleft = false,
    triggerright = false,
}

-- Event constructors, `InputMap.event.key('space')`: the same strings the tables accept, checked
-- while you type them.
InputMap.event = {}

function InputMap.event.key(name)
    return InputMap.normalize('key:' .. name)
end

function InputMap.event.mouse(button)
    return InputMap.normalize('mouse:' .. button)
end

function InputMap.event.wheel(direction)
    return InputMap.normalize('wheel:' .. direction)
end

function InputMap.event.pad(button, pad)
    return InputMap.normalize('pad:' .. button .. (pad and '@' .. pad or ''))
end

-- `axis('leftx', 'left')`, `axis('triggerright')`.
function InputMap.event.axis(axis, direction, pad)
    return InputMap.normalize(
        'axis:' .. axis .. (direction and '.' .. direction or '') .. (pad and '@' .. pad or '')
    )
end

-- Splits a chord at the `+` that starts another prefixed event (`key:ctrl+key:s`); a `+` inside
-- a key name (`key:kp+`) stays.
local function splitChord(text)
    local parts, start = {}, 1
    for position = 1, #text do
        if text:sub(position, position) == '+' then
            local kind = text:match('^(%a+):', position + 1)
            if kind and KINDS[kind:lower()] then
                parts[#parts + 1] = text:sub(start, position - 1)
                start = position + 1
            end
        end
    end
    parts[#parts + 1] = text:sub(start)
    return parts
end

-- One event: returns its canonical atom (`axis:leftx.left`) and the pad number or nil.
local function parseAtom(text)
    assert(type(text) == 'string' and text ~= '', 'Input event must be a non-empty string')
    local body, pad = text, nil
    local base, number = text:match('^(.-)@(%d+)$')
    if base then
        body, pad = base, tonumber(number)
        assert(pad >= 1, 'Gamepad numbers start at 1: ' .. text)
    end
    local kind, value = body:match('^(%a+):(.+)$')
    if not kind then
        kind, value = 'key', body
    end
    kind, value = kind:lower(), value:lower()
    assert(KINDS[kind], 'Unknown input event kind in "' .. text .. '"')
    assert(
        pad == nil or kind == 'pad' or kind == 'axis',
        'Only gamepad events take @<number>: ' .. text
    )
    if kind == 'key' then
        assert(
            #value == 1 or not value:find('+', 1, true) or value:match('^kp%+$'),
            'A chord needs a prefix on every part (key:ctrl+key:s): ' .. text
        )
        assert(
            EITHER_SIDE[value] or katsa.keyboard.isKeyName(value),
            'Unknown key name in "' .. text .. '" (key names are lower case: space, lctrl, a, f1)'
        )
    elseif kind == 'mouse' then
        assert(tonumber(value), 'mouse event needs a button number: ' .. text)
        value = tostring(tonumber(value))
    elseif kind == 'wheel' then
        assert(value == 'up' or value == 'down', 'wheel event is wheel:up or wheel:down')
    elseif kind == 'pad' then
        assert(BUTTONS[value], 'Unknown gamepad button in "' .. text .. '"')
    else
        local signed = value:match('^(%a+)[%+%-]$')
        if signed then
            error(
                'Axis directions are words now: axis:'
                    .. signed
                    .. '.left / .right / .up / .down (got "'
                    .. text
                    .. '")'
            )
        end
        local axis, direction = value:match('^(%a+)%.?(%a*)$')
        local directions = axis and AXES[axis]
        assert(
            AXES[axis] ~= nil,
            'Unknown gamepad axis in "'
                .. text
                .. '" (leftx, lefty, rightx, righty, triggerleft, triggerright)'
        )
        if directions then
            assert(
                direction == directions[1] or direction == directions[2],
                'Write the direction of '
                    .. axis
                    .. ': axis:'
                    .. axis
                    .. '.'
                    .. directions[1]
                    .. ' or .'
                    .. directions[2]
                    .. ' (got "'
                    .. text
                    .. '")'
            )
            value = axis .. '.' .. direction
        else
            assert(direction == '', 'A trigger has no direction: axis:' .. axis)
            value = axis
        end
    end
    return kind .. ':' .. value, pad
end

local function atomText(atom, pad)
    return pad and atom .. '@' .. pad or atom
end

-- A binding: one event or a chord, optionally with its own deadzone. The text is canonical
-- (`key:ctrl+key:s`), so the same binding always compares equal.
local function parseBinding(entry)
    local text, deadzone = entry, nil
    if type(entry) == 'table' then
        text, deadzone = entry[1], entry.deadzone
    end
    assert(type(text) == 'string' and text ~= '', 'Input binding must be a non-empty string')
    assert(
        deadzone == nil or type(deadzone) == 'number' and deadzone >= 0 and deadzone < 1,
        'deadzone must be in 0..1'
    )
    local binding, names = { parts = {}, deadzone = deadzone }, {}
    for i, piece in ipairs(splitChord(text)) do
        local atom, pad = parseAtom(piece)
        binding.parts[i] = { atom = atom, pad = pad }
        names[i] = atomText(atom, pad)
    end
    binding.text = table.concat(names, '+')
    return binding
end

-- Returns the canonical text of a binding string or raises an error naming the bad part.
function InputMap.normalize(event)
    return parseBinding(event).text
end

return {
    DEFAULT_DEADZONE = DEFAULT_DEADZONE,
    AXES = AXES,
    MODIFIERS = MODIFIERS,
    parseBinding = parseBinding,
}
