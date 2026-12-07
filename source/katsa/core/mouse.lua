-- katsa.mouse: pointer state.
local Mouse = {}
local platform
-- Buttons held down by press() rather than by the user; isDown reads them too.
local synthetic = {}

function Mouse.setPlatform(p)
    platform = p
end

function Mouse.getPosition()
    return platform:getMousePosition()
end

function Mouse.getX()
    return (platform:getMousePosition())
end

function Mouse.getY()
    local _, y = platform:getMousePosition()
    return y
end

-- The pointer as the operating system has it, on the desktop in raw pixels.
function Mouse.getScreenPosition()
    return platform:getScreenMousePosition()
end

-- The same pointer in window units, measured from this window's corner: it can be negative or
-- beyond the window size while the pointer is outside. getPosition only knows what the window saw.
function Mouse.getRealPosition()
    local sx, sy = platform:getScreenMousePosition()
    local wx, wy = platform:getPosition()
    local scale = platform:getUIScale(platform:getShortSide())
    return (sx - wx) / scale, (sy - wy) / scale
end

function Mouse.isDown(...)
    for i = 1, select('#', ...) do
        local button = select(i, ...)
        if synthetic[button] or platform:isMouseDown(button) then
            return true
        end
    end
    return false
end

-- Programmatic input, like katsa.keyboard.press: the same events and isDown state as the real
-- thing. Positions are window units, as in getPosition. The pointer really moves there (so the
-- cursor is seen at the point), and the event carries that point, wherever the user's pointer is.
function Mouse.move(x, y)
    local ox, oy = Mouse.getRealPosition()
    Mouse.setPosition(x, y)
    katsa.event.push('mousemoved', x, y, x - ox, y - oy, false)
    Mouse.checkLanding(x, y)
end

-- The pointer is moved by the operating system, which can place it elsewhere than asked (display
-- scaling, window frames). Say so once, with the numbers, instead of letting a scripted pointer
-- silently point at the wrong place.
local landingReported = false

function Mouse.checkLanding(x, y)
    if landingReported then
        return
    end
    local rx, ry = Mouse.getRealPosition()
    if math.abs(rx - x) > 2 or math.abs(ry - y) > 2 then
        landingReported = true
        katsa.log.warn(
            ('The pointer was moved to %.0f, %.0f but the system placed it at %.0f, %.0f'):format(
                x,
                y,
                rx,
                ry
            ),
            'mouse'
        )
    end
end

-- Presses `button` (1 left, 2 right, 3 middle) at x, y (default: where the pointer is).
function Mouse.press(button, x, y)
    if x then
        Mouse.move(x, y)
    else
        x, y = Mouse.getPosition()
    end
    button = button or 1
    synthetic[button] = true
    katsa.event.push('mousepressed', x, y, button, false, 1)
end

function Mouse.release(button, x, y)
    button = button or 1
    if not x then
        x, y = Mouse.getPosition()
    end
    synthetic[button] = nil
    katsa.event.push('mousereleased', x, y, button, false, 1)
end

-- A full click: moves to x, y, presses now and releases at the start of the next frame.
function Mouse.click(x, y, button)
    Mouse.press(button, x, y)
    katsa.event.defer(function()
        Mouse.release(button, x, y)
    end)
end

function Mouse.setRelativeMode(enabled)
    platform:setRelativeMouse(enabled)
end

function Mouse.getRelativeMode()
    return platform ~= nil and platform:getRelativeMouse()
end

function Mouse.setVisible(visible)
    platform:setCursorVisible(visible)
end

function Mouse.isVisible()
    return platform:isCursorVisible()
end

-- Moves the pointer (window units, like getPosition).
function Mouse.setPosition(x, y)
    platform:setMousePosition(x, y)
end

function Mouse.setX(x)
    platform:setMousePosition(x, select(2, platform:getMousePosition()))
end

function Mouse.setY(y)
    platform:setMousePosition((platform:getMousePosition()), y)
end

-- Confines the pointer to the window.
function Mouse.setGrabbed(grabbed)
    platform:setMouseGrab(grabbed)
end

function Mouse.isGrabbed()
    return platform:getMouseGrab()
end

-- System cursors by name: arrow, ibeam, wait, crosshair, waitarrow, sizenwse, sizenesw, sizewe,
-- sizens, sizeall, no, hand. Returns nil for an unknown name.
function Mouse.getSystemCursor(name)
    return platform:getSystemCursor(name)
end

function Mouse.setCursor(cursor)
    platform:setCursor(cursor or platform:getSystemCursor('arrow'))
end

function Mouse.getCursor()
    return platform.activeCursor
end

function Mouse.isCursorSupported()
    return true
end

return Mouse
