-- appShowcase: the timeline plays its steps in order; the scene shrinks the window, changes the
-- title and icon, jumps, fades, leads the pointer to the close button and asks to quit once.
local Module = {}

local function timeline(self)
    local Timeline = require('game.scenes.appShowcase.scripts.animation.timeline')
    local log = {}
    local line = Timeline.new({
        {
            name = 'a',
            duration = 1,
            enter = function()
                log[#log + 1] = 'enter a'
            end,
            update = function(progress)
                log.last = progress
            end,
            leave = function()
                log[#log + 1] = 'leave a'
            end,
        },
        {
            name = 'b',
            duration = 0.5,
            enter = function()
                log[#log + 1] = 'enter b'
            end,
        },
    })
    line:start()
    self:check(line:current() == 'a' and line:isRunning(), 'The timeline starts at its first step')
    line:update(0.5)
    self:check(line.steps[1] and log.last == 0.5, 'A step receives its progress')
    line:update(0.6)
    self:check(
        line:current() == 'b' and log[2] == 'leave a',
        'A finished step is left before the next one'
    )
    line:update(1)
    self:check(not line:isRunning(), 'The timeline stops after its last step')
    self:check(Timeline.smooth(0) == 0 and Timeline.smooth(1) == 1, 'smooth() keeps its end points')
end

function Module.run(self)
    timeline(self)
    local scene, err = self.manager:switch(require('game.runtime.application').new, 'appShowcase')
    assert(scene, err)
    local state = scene.state or scene.package.instance
    local quits = 0
    state.onQuit = function()
        quits = quits + 1
    end
    local desktopWidth = katsa.window.getDesktopSize()
    local x, y = katsa.window.getPosition()
    local width, height = katsa.window.getSize()
    katsa.window.setBounds(x, y, width, height)
    self:check(katsa.window.getSize() == width, 'setBounds keeps a window that is already there')
    local mode = katsa.window.getFullscreen()
    self:check(
        katsa.window.isBorderless() and not mode,
        'The scene opens as a borderless window over the display'
    )
    local heard
    local off = scene:onResize(function(w, h)
        heard = { w, h }
    end)
    scene:emit('resize', 7, 9)
    self:check(
        heard and heard[1] == 7 and heard[2] == 9,
        'scene:onResize runs its callback on a resize'
    )
    heard = nil
    off()
    scene:emit('resize', 7, 9)
    self:check(heard == nil, 'The function onResize returns takes the callback out')
    state:start()
    self:check(
        katsa.window.getFullscreen() == mode and katsa.window.isBorderless(),
        'Start changes no window mode'
    )
    local titles, lowest = {}, 1
    local widthAtStart = katsa.window.getSize()
    -- A frame as the loop runs it: events (including the synthetic click) reach the handlers.
    local warnings, onButton = 0, false
    local warn = katsa.log.warn
    katsa.log.warn = function(text, ...)
        warnings = warnings + (tostring(text):find('close button', 1, true) and 1 or 0)
        warnings = warnings + (tostring(text):find('system placed', 1, true) and 1 or 0)
        return warn(text, ...)
    end
    for _ = 1, 260 do -- the show lasts about 23 seconds
        katsa.event.pump()
        for name, a, b, c, d, e in katsa.event.poll() do
            katsa.handlers[name](a, b, c, d, e)
        end
        scene:update(0.1, 0.1)
        if state.timeline and state.timeline:current() == 'press' then
            local x, y, width, height =
                require('game.scenes.appShowcase.scripts.ui.interface').rectOf(state.widgets.close)
            local px, py = katsa.mouse.getRealPosition()
            onButton = onButton or (px >= x and px <= x + width and py >= y and py <= y + height)
        end
        titles[katsa.window.getTitle()] = true
        lowest = math.min(lowest, katsa.window.getOpacity())
    end
    self:check(widthAtStart == desktopWidth, 'The show starts from the full desktop width')
    self:check(katsa.window.getSize() == 520, 'The window shrinks to its small size')
    local count = 0
    for _ in pairs(titles) do
        count = count + 1
    end
    self:check(count >= 4, 'The title changes repeatedly')
    self:check(lowest < 0.75, 'The opacity drops while the window fades')
    local bounce, inside = state.bounce, true
    for _, item in ipairs(bounce.items) do
        local x, y = item.position[1], -item.position[2]
        inside = inside and x > 0 and x < bounce.width and y > 0 and y < bounce.height
    end
    self:check(
        #bounce.items > 0 and inside,
        'The bouncing bodies stay inside the screen after it was resized'
    )
    self:check(
        bounce.width == state.ui.width and bounce.height == state.ui.height,
        'The 2D world follows the size of the screen'
    )
    katsa.log.warn = warn
    self:check(onButton, 'The real pointer stands on the close button when it is clicked')
    self:check(quits == 1 and warnings == 0, 'The click reaches the close button, which quits once')
    self.manager:switch(require('game.runtime.menu').new)
    self:check(katsa.window.getOpacity() == 1, 'Leaving the scene restores the opacity')
    self:check(
        katsa.window.getSize() == 520,
        'Closing the application does not put the old window size back'
    )
end

return Module
