-- katsa.keyboard: key state and text input.
local Keys = require('source.katsa.platform.sdl2.keys')

local Keyboard = {}
local platform
local keyRepeat = false
-- Keys held down by press() rather than by the user; isDown reads them too.
local synthetic = {}

function Keyboard.setPlatform(p)
    platform = p
end

function Keyboard.setKeyRepeat(enabled)
    keyRepeat = enabled == true
end

function Keyboard.hasKeyRepeat()
    return keyRepeat
end

-- True when repeated key presses should be delivered (used by the event translator).
function Keyboard.acceptsRepeat()
    return keyRepeat
end

-- Keys and scancodes share names for the characters this layer maps, so one lookup serves both.
function Keyboard.isDown(...)
    for i = 1, select('#', ...) do
        local key = select(i, ...)
        if
            synthetic[key]
            or platform and platform:isScancodeDown(Keyboard.getScancodeFromKey(key))
        then
            return true
        end
    end
    return false
end

function Keyboard.isScancodeDown(...)
    for i = 1, select('#', ...) do
        local scancode = select(i, ...)
        if synthetic[scancode] or platform and platform:isScancodeDown(scancode) then
            return true
        end
    end
    return false
end

-- Programmatic input: the same events and the same isDown state as a real key, so the game cannot
-- tell the difference. `key` is a key name such as 'space', 'return' or 'a'.
function Keyboard.press(key)
    if synthetic[key] then
        return
    end
    synthetic[key] = true
    katsa.event.push('keypressed', key, Keyboard.getScancodeFromKey(key), false)
end

function Keyboard.release(key)
    if not synthetic[key] then
        return
    end
    synthetic[key] = nil
    katsa.event.push('keyreleased', key, Keyboard.getScancodeFromKey(key))
end

-- Presses the key now and releases it at the start of the next frame.
function Keyboard.tap(key)
    Keyboard.press(key)
    katsa.event.defer(function()
        Keyboard.release(key)
    end)
end

function Keyboard.getScancodeFromKey(key)
    return key
end

function Keyboard.getKeyFromScancode(scancode)
    return scancode
end

function Keyboard.setTextInput(enabled)
    if platform then
        platform:setTextInput(enabled)
    end
end

function Keyboard.hasTextInput()
    return platform ~= nil and platform.textInput == true
end

Keyboard.scancodeNames = Keys.scancodeNames

return Keyboard
