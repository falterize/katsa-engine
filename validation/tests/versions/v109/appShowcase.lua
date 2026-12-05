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
    self:check(line:current() == 'b' and log[2] == 'leave a', 'A finished step is left before the next one')
    line:update(1)
    self:check(not line:isRunning(), 'The timeline stops after its last step')
    self:check(Timeline.smooth(0) == 0 and Timeline.smooth(1) == 1, 'smooth() keeps its end points')
end

function Module.run(self)
    timeline(self)
    local scene, err = self.manager:switch(require('source.runtime.game').new, 'appShowcase')
    assert(scene, err)
    local state = scene.state or scene.package.instance
    local quits = 0
    state.onQuit = function()
        quits = quits + 1
    end
    local desktopWidth = katsa.window.getDesktopSize()
    self:check(katsa.window.isBorderless(), 'The scene opens borderless')
    state:start()
    local titles, lowest = {}, 1
    local widthAtStart = katsa.window.getSize()
    for _ = 1, 180 do
        scene:update(0.1, 0.1)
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
    self:check(quits == 1, 'The show ends by asking to quit exactly once')
    self.manager:switch(require('source.runtime.menu').new)
    self:check(katsa.window.getOpacity() == 1, 'Leaving the scene restores the opacity')
end

return Module
