-- katsa.process.openScene and the window command line options (--window-size ...).
local Module = {}

local function waitFor(child, seconds)
    local deadline = katsa.timer.getTime() + seconds
    while child:isRunning() and katsa.timer.getTime() < deadline do
        katsa.timer.sleep(0.2)
    end
    return not child:isRunning()
end

function Module.run(self)
    local Arguments = require('source.katsa.host.windowArguments')
    local built = Arguments.build({
        width = 480,
        height = 270,
        x = 40,
        y = 50,
        title = 'Child',
        borderless = true,
    })
    self:check(
        table.concat(built, ' ')
            == '--window-size 480x270 --window-position 40,50 --window-title Child --window-borderless',
        'The window options are written as arguments'
    )
    self:check(#Arguments.build({ width = 480 }) == 0, 'A size without a height is not written')

    local window = {}
    local problems = Arguments.apply(window, built)
    self:check(
        window.width == 480
            and window.height == 270
            and window.x == 40
            and window.y == 50
            and window.title == 'Child'
            and window.borderless == true
            and #problems == 0,
        'The same arguments are read back into the window settings'
    )
    local bad = Arguments.apply({}, { '--window-size', 'wide' })
    self:check(bad[1] == '--window-size', 'An unreadable option is reported')

    if not katsa.process.isSupported() or not katsa.process.getLaunchCommand({}) then
        return
    end
    local log = katsa.filesystem.getSaveDirectory() .. '/openScene-child.log'
    os.remove(log)
    local child, reason = katsa.process.openScene('menu', {
        width = 480,
        height = 270,
        title = 'Child',
        args = { '--smoke-test' },
        log = log,
    })
    self:check(child ~= nil, 'openScene starts a program on a scene ' .. tostring(reason))
    if not child then
        return
    end
    local finished = waitFor(child, 90)
    if not finished then
        child:kill()
    end
    local file = io.open(log, 'rb')
    local text = file and file:read('*a') or ''
    if file then
        file:close()
    end
    self:check(
        finished and text:find('PASSED SMOKE', 1, true) ~= nil,
        'The started program runs its scene and ends'
    )
    self:check(
        text:find('Window: 480x270', 1, true) ~= nil,
        'The started program opens a window of the requested size'
    )
end

return Module
