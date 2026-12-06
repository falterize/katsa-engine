-- What a window shows after its scene threw an error: the report instead of a silently closed
-- window. The main window has the program's error screen (debug/errorScreen.lua); this is the same
-- for the other windows, which keep running next to it. Closing the window dismisses it.
local WindowFailure = {}

local font

-- Text the default font can draw: tabs and control bytes would print as "?".
local function printable(text)
    return (
        tostring(text)
            :gsub('\r\n?', '\n')
            :gsub('\t', '    ')
            :gsub('[%z\1-\8\11\12\14-\31]', ' ')
    )
end

-- Draws the report into the bound window. Wheel scrolling is `host.failureScroll`.
function WindowFailure.draw(host)
    local g = katsa.graphics
    g.setCanvas()
    g.setShader()
    g.origin()
    g.setScissor()
    font = font or g.newFont(16)
    g.setFont(font)
    g.clear(0.07, 0.025, 0.035, 1)
    g.setColor(1, 0.8, 0.8, 1)
    g.printf(
        'This window\'s scene stopped after an error. Close the window to dismiss it.\n'
            .. 'Ctrl+C or click: copy | Wheel: scroll\n\n'
            .. printable(host.failure),
        16,
        16 - (host.failureScroll or 0),
        math.max(1, g.getWidth() - 32)
    )
end

-- Events of a window in this state; returns true when the host should close the window.
function WindowFailure.handle(host, name, ...)
    if name == 'wheelmoved' then
        local _, y = ...
        host.failureScroll = math.max(0, (host.failureScroll or 0) - (y or 0) * 48)
    elseif name == 'mousepressed' or name == 'touchpressed' then
        katsa.system.setClipboardText(host.failure)
    elseif name == 'keypressed' then
        local key = ...
        if key == 'c' and katsa.keyboard.isDown('lctrl', 'rctrl', 'lgui', 'rgui') then
            katsa.system.setClipboardText(host.failure)
        end
    elseif name == 'close' then
        return true
    end
    host.dirty = true
    return false
end

return WindowFailure
