-- katsa.keyboard.press/release/tap and katsa.mouse.move/press/release/click: the same events and
-- isDown state as real input.
local Module = {}

local function drain()
    katsa.event.pump()
    local names = {}
    for name, a, b, c in katsa.event.poll() do
        names[#names + 1] = { name, a, b, c }
    end
    return names
end

function Module.run(self)
    drain()
    katsa.keyboard.press('f9')
    local events = drain()
    self:check(katsa.keyboard.isDown('f9'), 'A pressed key reads as down')
    self:check(
        events[1] and events[1][1] == 'keypressed' and events[1][2] == 'f9',
        'press() queues keypressed'
    )
    katsa.keyboard.release('f9')
    events = drain()
    self:check(not katsa.keyboard.isDown('f9'), 'A released key reads as up')
    self:check(events[1] and events[1][1] == 'keyreleased', 'release() queues keyreleased')

    katsa.keyboard.tap('f9')
    self:check(katsa.keyboard.isDown('f9'), 'A tapped key is down for the rest of the frame')
    events = drain()
    self:check(
        not katsa.keyboard.isDown('f9') and events[#events][1] == 'keyreleased',
        'and released at the next pump'
    )

    katsa.mouse.click(100, 80)
    events = drain()
    local names = {}
    for _, event in ipairs(events) do
        names[#names + 1] = event[1]
    end
    self:check(
        -- The real pointer may add a motion event of its own to the same spot afterwards.
        table.concat(names, ','):find('^mousemoved,mousepressed,mousereleased') ~= nil,
        'click() moves, presses and releases: ' .. table.concat(names, ',')
    )
    local pressed = events[2]
    self:check(pressed[2] == 100 and pressed[3] == 80, 'The press carries the given point')
    self:check(not katsa.mouse.isDown(1), 'The button is up after the click')
    katsa.mouse.press(2, 10, 20)
    self:check(katsa.mouse.isDown(2), 'A pressed mouse button reads as down')
    katsa.mouse.release(2, 10, 20)
    drain()
    self:check(not katsa.mouse.isDown(2), 'and up again')
end

return Module
