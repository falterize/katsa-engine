-- katsa.keyboard: key state and text input.
local Keys = require('source.katsa.platform.sdl2.keys')

local Keyboard = {}
local platform
local keyRepeat = false
-- Keys held down by press() rather than by the user; isDown reads them too.
local synthetic = {}

-- Connects the window layer that reads the real keyboard. Called once by the host at start; games
-- do not call it.
function Keyboard.setPlatform(p)
    platform = p
end

-- Turns key repeat on or off. Off by default; text fields turn it on while they have focus.
function Keyboard.setKeyRepeat(enabled)
    keyRepeat = enabled == true
end

-- Returns true when key repeat is on, that is when a held key keeps sending keypressed events.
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

-- Returns true when any of the given scancodes is held, a real one or one pressed through
-- katsa.keyboard.press.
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

-- Programmatic input: releases a key that press held and pushes the keyreleased event. Does nothing
-- for a key that is not held.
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

-- Returns the scancode of a key name. Keys and scancodes share names here, so the value comes back
-- unchanged.
function Keyboard.getScancodeFromKey(key)
    return key
end

-- Returns true when `name` is a key name that key events can report ('space', 'lctrl', 'a', 'f1').
function Keyboard.isKeyName(name)
    return Keys.isName(name)
end

-- Returns the key name for a scancode. This layer names keys and scancodes the same way, so the
-- value comes back unchanged.
function Keyboard.getKeyFromScancode(scancode)
    return scancode
end

-- Turns text input on or off. On shows the on-screen keyboard on phones and delivers textinput
-- events with typed characters.
function Keyboard.setTextInput(enabled)
    if platform then
        platform:setTextInput(enabled)
    end
end

-- Returns true while the on-screen or IME text input is active (see setTextInput).
function Keyboard.hasTextInput()
    return platform ~= nil and platform.textInput == true
end

Keyboard.scancodeNames = Keys.scancodeNames

return Keyboard
